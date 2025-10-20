#!/bin/sh
#
#
# usage: mtkwifi.sh
#

LOCK_FILE="/tmp/service_wifi.lock"
lock $LOCK_FILE

wifi_en_2g=$(wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat get WirelessMode)
wifi_en_5g=$(wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat get WirelessMode)
wan_proto=$(uci get -q network_database.current_protocol.protocol)
guest_on=$(uci -q get wireless.guest.enable)
guest_2g_on=$(uci -q get wireless.guest.enable2g)
guest_5g_on=$(uci -q get wireless.guest.enable5g)
lan_if="br-lan"
guest_if="br-lan2"
wps_pid_file="/var/run/wps_mon.pid"


turn_on_ra0_if()
{
    echo "##### enable 2G wireless interface(ra0) #####" > /dev/console
    if [ "$wifi_en_2g" == "99" ]; then
        echo "##### 2G wireless interface is disabled #####" > /dev/console
        return
    fi

    ifconfig ra0 up
    ubus -t 5 wait_for network.interface.lan
    brctl addif $lan_if ra0
    if [ -f "/proc/sys/net/ipv6/conf/ra0/disable_ipv6" ]; then
        echo 1 > /proc/sys/net/ipv6/conf/ra0/disable_ipv6
    fi

    #2G Thermal Protection
    iwpriv ra0 set tpc_duty=100:070:050:030
    iwpriv ra0 set tpc=1:1:1:120:114:124:0010:1
}

turn_on_rax0_if()
{
    echo "##### enable 5G wireless interface(rax0) #####" > /dev/console
    if [ "$wifi_en_5g" == "99" ]; then
        echo  "##### 5G wireless interface is disabled #####" > /dev/console
        return
    fi

    #This is a limiation for MTK wifi driver, should bring up ra0 first
    [ -z "$(iwconfig rax0)" ] && {
        ifconfig ra0 up
        ifconfig ra0 down
    }
    ifconfig rax0 up
    ubus -t 5 wait_for network.interface.lan
    brctl addif $lan_if rax0
    if [ -f "/proc/sys/net/ipv6/conf/rax0/disable_ipv6" ]; then
        echo 1 > /proc/sys/net/ipv6/conf/rax0/disable_ipv6
    fi

    #5G Thermal Protection
    iwpriv rax0 set thermal_protect_duty_cfg=0:0:100
    iwpriv rax0 set thermal_protect_duty_cfg=0:1:70
    iwpriv rax0 set thermal_protect_duty_cfg=0:2:50
    iwpriv rax0 set thermal_protect_duty_cfg=0:3:30
    iwpriv rax0 set thermal_protect_duty_info=0
    iwpriv rax0 set thermal_protect_enable=0:1:1:120:114:0010
    echo 1 > /sys/devices/virtual/net/rax0/queues/rx-0/rps_cpus
}

turn_off_all_2g_if()
{
    echo "##### disable all of 2G wireless interfaces #####" > /dev/console
    BSSnum_2g=`wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat get BssidNum`
    while [ "$BSSnum_2g" -gt 0 ]
    do
        BSSnum_2g=`expr $BSSnum_2g - 1`
        ifconfig ra$BSSnum_2g down 1>/dev/null 2>&1
    done

    brctl delif $lan_if ra0 1>/dev/null 2>&1
    brctl delif $guest_if ra1 1>/dev/null 2>&1
}

turn_off_all_5g_if()
{
    echo "##### disable all of 5G wireless interfaces #####" > /dev/console
    BSSnum_5g=`wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat get BssidNum`
    while [ "$BSSnum_5g" -gt 0 ]
    do
        BSSnum_5g=`expr $BSSnum_5g - 1`
        ifconfig rax$BSSnum_5g down 1>/dev/null 2>&1
    done

    brctl delif $lan_if rax0 1>/dev/null 2>&1
    brctl delif $guest_if rax1 1>/dev/null 2>&1
}

turn_on_8021xd()
{
    if [ "$wifi_en_2g" != "99" ]; then
        enterprise_2g=`wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat get AuthMode 0`
        if [ "$enterprise_2g" == "WPA2" ] || [  "$enterprise_2g" == "WPA3-192" ]; then
            8021xd -p ra -i ra0 &
        fi
    fi

    if [ "$wifi_en_5g" != "99" ]; then
        enterprise_5g=`wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat get AuthMode 0`
        if [ "$enterprise_5g" == "WPA2" ] || [ "$enterprise_5g" == "WPA3-192" ]; then
            8021xd -p rax -i rax0 &
        fi
    fi
}

turn_off_8021xd()
{
    killall 8021xd
}

monitor_bridge_if()
{
    [ "$wifi_en_2g" != "99" ] && {
        if [ -z "$(brctl show | grep ra0)" ] ; then
            brctl addif $lan_if ra0
        fi
    }

    [ "$wifi_en_5g" != "99" ] && {
        if [ -z "$(brctl show | grep rax0)" ] ; then
            brctl addif $lan_if rax0
        fi
    }

    if [ "$guest_on" = "on" ]; then
        [ "$guest_2g_on" = "on" ] && {
            if [ -z "$(brctl show | grep ra1)" ] ; then
                brctl addif $guest_if ra1
            fi
        }

        [ "$guest_5g_on" = "on" ] && {
            if [ -z "$(brctl show | grep rax1)" ] ; then
                brctl addif $guest_if rax1
            fi
        }
    fi
}

service_stop()
{
    turn_off_all_2g_if
    turn_off_all_5g_if
    turn_off_8021xd
    killall -SIGTERM wps_mon
}

service_start()
{
    if [ "$wan_proto" = "wbridge" ]; then
        echo "[$0]: wireless bridge mode should not run service wifi" > /dev/console
        return
    fi

    turn_on_ra0_if
    turn_on_rax0_if
    turn_on_8021xd
    service_guest_lan.sh restart
    if [ -f "$wps_pid_file" ]; then
       wps_mon_pid=`cat $wps_pid_file`
       kill $wps_mon_pid
       rm -f $wps_pid_file
    fi
    #uci set wireless.wps.triggered=0
    #uci commit
    wps_mon
    monitor_bridge_if
}

#init
echo "##### [$0]:receive event $1 #####" > /dev/console
case "$1" in
    start)
        service_start
        ;;
    stop)
        service_stop
        ;;
    restart)
        service_stop
        service_start
        ;;
    *)
        echo "Usage: $0 [ start | stop | restart ]" >&2
        ;;
esac
lock -u $LOCK_FILE
