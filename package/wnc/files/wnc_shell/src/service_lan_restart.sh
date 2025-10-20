#!/bin/sh
#
# reset the phy and restart daemon
#
#

service_stop()
{
    switch phy cl22 w 0 0 0x3900
    switch phy cl22 w 1 0 0x3900
    switch phy cl22 w 2 0 0x3900
    switch phy cl22 w 3 0 0x3900
    ubus call wireless.ext event '{"name":"stop"}'
    /etc/init.d/samba stop
    /etc/init.d/dnsmasq stop
}

service_start()
{
    switch phy cl22 w 0 0 0x1240
    switch phy cl22 w 1 0 0x1240
    switch phy cl22 w 2 0 0x1240
    switch phy cl22 w 3 0 0x1240
    sleep 2
    #mtkwifi.sh start
    ubus call wireless.ext event '{"name":"start"}'
    /etc/init.d/samba start
    /etc/init.d/dnsmasq start
}

service_restart()
{
    switch phy cl22 w 0 0 0x1240
    switch phy cl22 w 1 0 0x1240
    switch phy cl22 w 2 0 0x1240
    switch phy cl22 w 3 0 0x1240
    sleep 2
    #mtkwifi.sh restart
    ubus call wireless.ext event '{"name":"restart"}'
    /etc/init.d/samba restart
    /etc/init.d/dnsmasq restart
}


#init
# $1 : service option
#
echo "\n##### [$0]:receive event $1 #####" > /dev/console
case "$1" in
	start)
		service_start        
		;;
	stop)
		service_stop        
		;;
	restart)
		service_restart
		;;
	*)
		echo "Usage: $0 [ start | stop | restart ]" > /dev/console
		exit
		;;
esac

