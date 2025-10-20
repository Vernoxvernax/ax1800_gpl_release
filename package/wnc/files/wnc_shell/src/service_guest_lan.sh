#!/bin/sh
#
# Wi-Fi guest network service
#

guest_if="br-lan2"
guest_web_srv_conf="/etc/lighttpd/lighttpd_guest.conf"
guest_web_srv_pid="/var/run/lighttpd.guest.pid"
guest_on=$(uci -q get wireless.guest.enable)
guest_2g_on=$(uci -q get wireless.guest.enable2g)
guest_5g_on=$(uci -q get wireless.guest.enable5g)
guest_ip=$(uci -q get network.guest.ipaddr)
guest_mask=$(uci -q get network.guest.netmask)
wan_mode=$(uci -q get network_database.current_protocol.protocol)

enable_guest_if()
{
    ret=$(ifconfig | grep ra0)
    if [ ! -z "$ret" ] && [ "$guest_2g_on" = "on" ]; then
        ifconfig ra1 up 1>/dev/null 2>&1
        ubus -t 5 wait_for network.interface.guest
        brctl addif $guest_if ra1 1>/dev/null 2>&1
        if [ -f "/proc/sys/net/ipv6/conf/ra1/disable_ipv6" ]; then
             echo 1 > /proc/sys/net/ipv6/conf/ra1/disable_ipv6
        fi
    fi

    ret=$(ifconfig | grep rax0)
    if [ ! -z "$ret" ] && [ "$guest_5g_on" = "on" ]; then
        ifconfig rax1 up 1>/dev/null 2>&1
        ubus -t 5 wait_for network.interface.guest
        brctl addif $guest_if rax1 1>/dev/null 2>&1
        if [ -f "/proc/sys/net/ipv6/conf/rax1/disable_ipv6" ]; then
             echo 1 > /proc/sys/net/ipv6/conf/rax1/disable_ipv6
        fi
    fi
}

disable_guest_if()
{
    if [ -f "/proc/sys/net/ipv6/conf/ra1/disable_ipv6" ]; then
        echo 0 > /proc/sys/net/ipv6/conf/ra1/disable_ipv6
    fi
    ifconfig ra1 down 1>/dev/null 2>&1
    brctl delif $guest_if ra1 1>/dev/null 2>&1

    if [ -f "/proc/sys/net/ipv6/conf/rax1/disable_ipv6" ]; then
        echo 0 > /proc/sys/net/ipv6/conf/rax1/disable_ipv6
    fi
    ifconfig rax1 down 1>/dev/null 2>&1
    brctl delif $guest_if rax1 1>/dev/null 2>&1
}

enable_guest_br()
{
    brctl addbr $guest_if 1>/dev/null 2>&1
    ifconfig $guest_if $guest_ip netmask $guest_mask 1>/dev/null 2>&1
}

disable_guest_br()
{
    ifconfig $guest_if down 1>/dev/null 2>&1
    brctl delbr $guest_if 1>/dev/null 2>&1
}

turn_off_guest_web_srv()
{
    if [ -f $guest_web_srv_pid ]; then
       pid=$(cat $guest_web_srv_pid)
       kill $pid
    fi
}

turn_on_guest_web_srv()
{
    /etc/init.d/dnsmasq restart
    old_ip=$(cat $guest_web_srv_conf | grep server.bind | awk -F ' ' '{ print $3 }' | cut -d '"' -f 2)
    [ ! -z "$old_ip" ] && {
        sed -i "s/$old_ip/$guest_ip/" $guest_web_srv_conf
        touch $guest_web_srv_conf
    }
    lighttpd -f $guest_web_srv_conf
}

service_stop()
{
    turn_off_guest_web_srv
    disable_guest_if
    disable_guest_br
    if [ "$wan_mode" = "auto" ]; then
        fw3 flush
    fi
}

service_start()
{
    if [ "$wan_mode" = "wbridge" ]; then
        echo "Wireless bridge mode should not run service guest lan" > /dev/console
        return
    fi

    if [ "$guest_on" = "on" ] && [ "$guest_2g_on" = "on" -o "$guest_5g_on" = "on" ]; then
        enable_guest_br
        enable_guest_if
        turn_on_guest_web_srv
        if [ "$wan_mode" = "auto" ]; then
            sh /etc/firewall.user
        fi
    fi
}

#init
# $1 : service option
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
