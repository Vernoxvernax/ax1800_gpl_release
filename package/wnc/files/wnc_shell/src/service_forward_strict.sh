#!/bin/sh

output_file=/tmp/firewall_out
wan_if=$(uci -q get network_database.current_wan.ifname)
lan_ip=$(uci -q get network.lan.ipaddr)
netmask=$(uci -q get network.lan.netmask)

service_start ()
{
	echo "Received request to start $0)" >> $output_file

	forwarding_2_strict_id=$(iptables -w -t filter -L forwarding_rule --line-numbers|grep "forwarding to strict"| head -n 1 | awk '{print $1}')
	if [ -z "$forwarding_2_strict_id" ]; then
		iptables -w -t filter -A forwarding_rule -p all -i br-lan -o $wan_if -m comment --comment "forwarding to strict" -j forwarding_2_strict
	fi

	iptables -w -t filter -A forwarding_2_strict -p all ! -s $lan_ip/$netmask -j DROP
}

service_stop ()
{
    echo "Received request to stop $0" > $output_file
	forwarding_rule=$(iptables -w -t filter -L -nv|grep forwarding_2_strict)
	if [ -n "$forwarding_rule" ]; then
		forwarding_2_strict_id=$(iptables -w -t filter -L forwarding_rule --line-numbers|grep "forwarding to strict"| head -n 1 | awk '{print $1}')
		while [ -n "$forwarding_2_strict_id" ]
		do
			iptables -w -t filter -D forwarding_rule $forwarding_2_strict_id
			forwarding_2_strict_id=$(iptables -w -t filter -L forwarding_rule --line-numbers|grep "forwarding to strict"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F forwarding_2_strict
	else
		iptables -w -t filter -N forwarding_2_strict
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
      echo "Usage: $0 [ start | stop | restart]" > $output_file
      exit
      ;;
esac
