#!/bin/sh
#
# Wi-Fi bridge service
#
#

wbridge_2g_en=$(wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat get ApCliEnable)
wbridge_5g_en=$(wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat get ApCliEnable)
lan_ifname="br-lan"
get_site_survey="/tmp/apcli_site_survey"

# $1: ap client ifname
# $2: rootap's ssid
get_rootap_ch()
{
    echo "do $1 site survey ..." > /dev/console
    iwpriv $1 set SiteSurvey=$2
    sleep 7
    iwpriv $1 get_site_survey > $get_site_survey
    ch=$(cat $get_site_survey | grep $2 | awk -F" " '{ print $2 }')
    echo "$1 site survey done(scanned channel:$ch)" > /dev/console
    echo $ch
}

# $1: ap client ifname
#     2G: apcli0 or ra0
#     5G: apclix0 or rax0
# $2: up/down
handle_if()
{
    if [ "$2" = "up" ]; then
        ifconfig $1 up
        brctl addif $lan_ifname $1
    elif  [ "$2" = "down" ]; then
        ifconfig $1 down
        brctl delif $lan_ifname $1
    else
        return
    fi
}

# $1: ap client ifname
# $2: wifi profile name
connect_if()
{
    wificonf use $2
    ssid=`wificonf get ApCliSsid`
    auth_mode=`wificonf get ApCliAuthMode`
    enc_type=`wificonf get ApCliEncrypType`
    key=`wificonf get ApCliWPAPSK`
    ch=$(get_rootap_ch $1 $ssid)

    iwpriv $1 set ApCliEnable=0
    if [ ! -z "$ch" ]; then
       iwpriv $1 set Channel=$ch
    fi
    iwpriv $1 set ApCliAuthMode="$auth_mode"
    iwpriv $1 set ApCliEncrypType="$enc_type"
    if [ "$auth_mode" != "OPEN" ]; then
        iwpriv $1 set ApCliWPAPSK="$key"
    fi
    iwpriv $1 set ApCliSsid="$ssid"
    iwpriv $1 set ApCliEnable=1
}

# $1: ifname
monitor_bridge_if()
{
    [ -z "$( brctl show | grep $1)" ] && {
        echo "force bridge $1" > /dev/console
        brctl addif $lan_ifname $1
    }
}

service_start()
{
    if [ "$wbridge_2g_en" = "0" -a "$wbridge_5g_en" = "0" ]; then
        echo "wireless bridge mode is not enabled" >/dev/console
        return
    fi

    if [ "$wbridge_2g_en" = "1" -a "$wbridge_5g_en" = "1" ]; then
        echo "Error, apcli0 and apclix0 interfaces are enabled" >/dev/console
        return
    fi

    if [ "$wbridge_2g_en" = "1" ]; then
        echo "##### Bring up 2G wifi brigde interface #####" > /dev/console
        #This is a limiation for MTK wifi driver, should start-up all vaps then can use apcli0 interface
        ifconfig ra0 up
        ifconfig ra1 up
        handle_if apcli0 up
        connect_if apcli0 "/etc/wireless/mediatek/mt7915.dbdc.b0.dat"
        ifconfig ra1 down
        ifconfig ra0 down
        monitor_bridge_if apcli0
        echo "##### Bring up 5G wifi AP #####" > /dev/console
        handle_if rax0 up
    fi

    if [ "$wbridge_5g_en" = "1" ]; then
        echo "##### Bring up 5G wifi brigde interface #####" > /dev/console
        #This is a limiation for MTK wifi driver, should bring up ra0 first
        ifconfig ra0 up
        #This is a limiation for MTK wifi driver, should start-up all vaps then can use apclix0 interface
        ifconfig rax0 up
        ifconfig rax1 up
        handle_if apclix0 up
        connect_if apclix0 "/etc/wireless/mediatek/mt7915.dbdc.b1.dat"
        ifconfig rax1 down
        ifconfig rax0 down
        monitor_bridge_if apclix0
        echo "##### Bring up 2G wifi AP #####" > /dev/console
        handle_if ra0 up
    fi

    fw3 flush
    sh /etc/firewall.user
    #send a signal to link manager when apcli interface is ready
    killall -SIGHUP link_mgr
}

service_stop()
{
    iwpriv apcli0 set ApCliEnable=0 1>/dev/null 2>&1
    handle_if apcli0 down 1>/dev/null 2>&1

    iwpriv apclix0 set ApCliEnable=0 1>/dev/null 2>&1
    handle_if apclix0 down 1>/dev/null 2>&1

    fw3 flush
    fw3 -q reload
    /sbin/service_firewall.sh >/dev/null
}


#
# $1 : service option
#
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
        echo "Usage: $0 [ start | stop | restart ]" > /dev/console
        exit
        ;;
esac
