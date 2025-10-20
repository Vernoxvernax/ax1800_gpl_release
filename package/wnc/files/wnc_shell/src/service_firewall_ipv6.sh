#!/bin/sh

output_file=/tmp/firewall_out
count=$(uci -q get ipv6_firewall.count)
wan_if=$(uci -q get network_database.current_wan.ifname)
wan_ip=$(ifconfig $wan_if |grep 'inet addr' | cut -d: -f2 | awk '{print $1}')
i=0

if [ -z "$count" ]; then
	count=0
fi

service_start ()
{
	echo "Received request to start $0)" >> $output_file
	if [ -z "$wan_ip" ]; then
		return;
	fi
	while [ $i != $count ]
	do
		addr=$(uci -q get ipv6_firewall.@rule[$i].ipv6_addr)
		pro0=$(uci -q get ipv6_firewall.@rule[$i].ipv6_pro0)
		from0=$(uci -q get ipv6_firewall.@rule[$i].ipv6_from0)
		to0=$(uci -q get ipv6_firewall.@rule[$i].ipv6_to0)
		pro1=$(uci -q get ipv6_firewall.@rule[$i].ipv6_pro1)
		from1=$(uci -q get ipv6_firewall.@rule[$i].ipv6_from1)
		to1=$(uci -q get ipv6_firewall.@rule[$i].ipv6_to1)
		
		forwarding_wan_2_filter_id=$(ip6tables -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to filter"| head -n 1 | awk '{print $1}')
		if [ -z "$forwarding_wan_2_filter_id" ]; then
			ip6tables -t filter -A forwarding_wan_rule -p all -m comment --comment "forwarding wan to filter" -j forwarding_wan_2_filter
		fi
		
		if [ "$pro0" == "tcp" -o "$pro0" == "both" ]; then
			ip6tables -t filter -A forwarding_wan_2_filter -p tcp -s $addr -m multiport --dports $from0:$to0 -j ACCEPT
			ip6tables -t filter -A forwarding_wan_2_filter -p tcp -d $addr -m multiport --dports $from0:$to0 -j ACCEPT
			
			if [ "$pro1" == "tcp" -o "$pro1" == "both" ]; then
				if [ -n "$from1" && -n "$to1" ]; then	
					ip6tables -t filter -A forwarding_wan_2_filter -p tcp -s $addr -m multiport --dports $from1:$to1 -j ACCEPT
					ip6tables -t filter -A forwarding_wan_2_filter -p tcp -d $addr -m multiport --dports $from1:$to1 -j ACCEPT
				fi
			fi
		fi
		if [ "$pro0" == "udp" -o "$pro0" == "both" ]; then
			ip6tables -t filter -A forwarding_wan_2_filter -p udp -s $addr -m multiport --dports $from0:$to0 -j ACCEPT
			ip6tables -t filter -A forwarding_wan_2_filter -p udp -d $addr -m multiport --dports $from0:$to0 -j ACCEPT
			
			if [ "$pro1" == "tcp" -o "$pro1" == "both" ]; then
				if [ -n "$from1" && -n "$to1" ]; then
					ip6tables -t filter -A forwarding_wan_2_filter -p udp -s $addr -m multiport --dports $from1:$to1 -j ACCEPT
					ip6tables -t filter -A forwarding_wan_2_filter -p udp -d $addr -m multiport --dports $from1:$to1 -j ACCEPT
				fi
			fi
		fi
		
		i=`expr $i + 1`
	done
}

service_stop ()
{
	echo "Received request to stop $0" >> $output_file
	#filter WAN to LAN forward
	forwarding_wan_chain=$(ip6tables -t filter -L -nv|grep forwarding_wan_2_filter)
	if [ -n "$forwarding_wan_chain" ]; then
		forwarding_wan_2_filter_id=$(ip6tables -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to filter"| head -n 1 | awk '{print $1}')
		while [ -n "$forwarding_wan_2_filter_id" ]
		do
			ip6tables -t filter -D forwarding_wan_rule $forwarding_wan_2_filter_id
			forwarding_wan_2_filter_id=$(ip6tables -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to filter"| head -n 1 | awk '{print $1}')
		done
		ip6tables -t filter -F forwarding_wan_2_filter		
	else
		ip6tables -t filter -N forwarding_wan_2_filter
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


