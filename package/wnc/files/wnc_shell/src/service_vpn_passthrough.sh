#!/bin/sh

output_file=/tmp/firewall_out
ipsec=$(uci -q get firewall_global.firewall.ipsec_passthrough)
pptp=$(uci -q get firewall_global.firewall.pptp_passthrough)
l2tp=$(uci -q get firewall_global.firewall.l2tp_passthrough)
wan_if=$(uci -q get network_database.current_wan.ifname)
wan_ip=$(ifconfig $wan_if |grep 'inet addr' | cut -d: -f2 | awk '{print $1}')

service_start ()
{
	echo "Received request to start $0)" >> $output_file
	
	forwarding_2_passthrough_id=$(iptables -w -t filter -L forwarding_rule --line-numbers|grep "forwarding to passthrough"| head -n 1 | awk '{print $1}')
	if [ -z "$forwarding_2_passthrough_id" ]; then
		iptables -w -t filter -A forwarding_rule -p all -m comment --comment "forwarding to passthrough" -j forwarding_2_passthrough
	fi
	
	if [ "$ipsec" == "yes" ]; then
		iptables -w -t filter -A forwarding_2_passthrough -p esp -j ACCEPT
		iptables -w -t filter -A forwarding_2_passthrough -p udp -m udp --dport 500 -j ACCEPT
	else
		iptables -w -t filter -A forwarding_2_passthrough -p esp -j reject
		iptables -w -t filter -A forwarding_2_passthrough -p udp -m udp --dport 500 -j reject
	fi
	
	if [ "$pptp" == "yes" ]; then
		iptables -w -t filter -A forwarding_2_passthrough -p tcp -m tcp --dport 1723 -j ACCEPT
		iptables -w -t filter -A forwarding_2_passthrough -p udp -m udp --dport 1723 -j ACCEPT
	else
		iptables -w -t filter -A forwarding_2_passthrough -p tcp -m tcp --dport 1723 -j reject
		iptables -w -t filter -A forwarding_2_passthrough -p udp -m udp --dport 1723 -j reject
	fi
	
	if [ "$l2tp" == "yes" ]; then
		iptables -w -t filter -A forwarding_2_passthrough -p tcp -m tcp --dport 1701 -j ACCEPT
		iptables -w -t filter -A forwarding_2_passthrough -p udp -m udp --dport 1701 -j ACCEPT
	else
		iptables -w -t filter -A forwarding_2_passthrough -p tcp -m tcp --dport 1701 -j reject
		iptables -w -t filter -A forwarding_2_passthrough -p udp -m udp --dport 1701 -j reject
	fi
}

service_stop ()
{
    echo "Received request to stop $0" > $output_file
	forwarding_rule=$(iptables -w -t filter -L -nv|grep forwarding_2_passthrough)
	if [ -n "$forwarding_rule" ]; then
		forwarding_2_passthrough_id=$(iptables -w -t filter -L forwarding_rule --line-numbers|grep "forwarding to passthrough"| head -n 1 | awk '{print $1}')
		while [ -n "$forwarding_2_passthrough_id" ]
		do
			iptables -w -t filter -D forwarding_rule $forwarding_2_passthrough_id
			forwarding_2_passthrough_id=$(iptables -w -t filter -L forwarding_rule --line-numbers|grep "forwarding to passthrough"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F forwarding_2_passthrough
	else
		iptables -w -t filter -N forwarding_2_passthrough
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
