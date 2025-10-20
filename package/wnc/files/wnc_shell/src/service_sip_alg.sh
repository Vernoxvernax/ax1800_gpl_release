#!/bin/sh
sip_status=$(uci -q get firewall_global.firewall.sip_alg)

service_start ()
{
	if [ "$sip_status" == "yes" ]; then
		insmod /lib/modules/4.4.198/nf_conntrack_sip.ko
		insmod /lib/modules/4.4.198/nf_nat_sip.ko
	fi
}

service_stop ()
{
	nat_sip=$(lsmod|grep nf_nat_sip)
	if [ -n "$nat_sip" ]; then
		rmmod nf_nat_sip
	fi
	conn_sip=$(lsmod|grep nf_conntrack_sip)
	if [ -n "$conn_sip" ]; then
		rmmod nf_conntrack_sip
	fi
}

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
      exit
      ;;
esac
