#!/bin/sh

output_file=/tmp/firewall_out
spi_status=$(uci -q get firewall_global.firewall.spi_protect)
#ipv6_status=$(uci -q get firewall_global.SPI.ipv6_status)
#ipv4_status=$(uci -q get firewall_global.SPI.ipv4_status)
#anonymous_protect=$(uci -q get firewall_global.SPI.anonymous_protect)
#multicast_protect=$(uci -q get firewall_global.SPI.multicast_protect)
#ident_protect=$(uci -q get firewall_global.SPI.ident_protect)

wan_if=$(uci -q get network_database.current_wan.ifname)
wan_ip=$(ifconfig $wan_if |grep 'inet addr' | cut -d: -f2 | awk '{print $1}')
wan6_if=$(uci -q get network_database.current_wan.ifname)
wan_proto=$(uci -q get network.wan.proto)
if [ "$wan_proto" == "dhcp" ]; then
	wan6_proto=$(uci -q get network.wan6.proto)
	#if [ "$wan6_proto" == "6rd" ]; then
	#	wan6_if="6rd-wan_6"
	#fi
fi
pid=$(pidof igmpproxy)

start_ipv4()
{
	if [ -z $wan_ip ]; then
		return;
	fi
	
	input_2_spi_id=$(iptables -w -t filter -L input_rule --line-numbers|grep "input to spi"| head -n 1 | awk '{print $1}')
	if [ -z "$input_2_spi_id" ]; then
		iptables -w -t filter -A input_rule -p all -i $wan_if -m comment --comment "input to spi" -j input_2_spi
	fi

	if [ "$spi_status" == "yes" ]; then
		iptables -w -t filter -A input_2_spi -p icmp --icmp-type 8 -j reject
		if [ -n "$pid" ]; then
			/etc/init.d/igmpproxy stop
		fi
		iptables -w -t filter -A input_2_spi -p tcp --dport 113 -j reject
	else
		iptables -w -t filter -A input_2_spi -p icmp --icmp-type 8 -j ACCEPT
		if [ -z "$pid" ]; then
			/etc/init.d/igmpproxy reload
		fi
		iptables -w -t filter -A input_2_spi -p tcp --dport 113 -j ACCEPT
	fi
	## SPI firewall of IPv4
	:'
	if [ "$ipv4_status" == "yes" ]; then		
		if [ "$anonymous_protect" == "yes" ]; then
			iptables -w -t filter -A input_2_spi -p icmp --icmp-type 8 -j reject
		else
			iptables -w -t filter -A input_2_spi -p icmp --icmp-type 8 -j ACCEPT
		fi
				
		if [ "$multicast_protect" == "yes" ]; then
			if [ -n "$pid" ]; then
				/etc/init.d/igmpproxy stop
			fi
		else
			if [ -z "$pid" ]; then
				/etc/init.d/igmpproxy reload
			fi
		fi
		
		if [ "$ident_protect" == "yes" ]; then
			iptables -w -t filter -A input_2_spi -p tcp --dport 113 -j reject
		else
			iptables -w -t filter -A input_2_spi -p tcp --dport 113 -j ACCEPT
		fi
	else
		iptables -w -t filter -A input_2_spi -p icmp --icmp-type 8 -j ACCEPT
		if [ -z "$pid" ]; then
			/etc/init.d/igmpproxy reload
		fi
		iptables -w -t filter -A input_2_spi -p tcp --dport 113 -j ACCEPT
	fi
	'
}

start_ipv6()
{
	ip6_input_2_spi_id=$(ip6tables -w -t filter -L input_rule --line-numbers|grep "input to spi"| head -n 1 | awk '{print $1}')
	if [ -z "$ip6_input_2_spi_id" ]; then
		ip6tables -w -t filter -I input_rule 1 -p all -i $wan6_if -m comment --comment "input to spi" -j ip6_input_2_spi
	fi
	
	ip6_forward_2_spi_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "forward to spi"| head -n 1 | awk '{print $1}')
	if [ -z "$ip6_forward_2_spi_id" ]; then
		ip6tables -w -t filter -I forwarding_rule 1 -p all -i $wan6_if -m comment --comment "forward to spi" -j ip6_forward_2_spi
	fi
	
	## SPI firewall of IPv6
	if [ "$spi_status" == "yes" ]; then
		ip6tables -w -t filter -A ip6_input_2_spi -p icmpv6 --icmpv6-type echo-request -j reject
		ip6tables -w -t filter -A ip6_forward_2_spi -p icmpv6 --icmpv6-type echo-request -j reject
		ip6tables -w -t filter -A ip6_input_2_spi -p tcp --dport 113 -j reject
	else
		ip6tables -w -t filter -I ip6_input_2_spi 1 -p tcp -j ACCEPT
		ip6tables -w -t filter -I ip6_input_2_spi 1 -p udp -j ACCEPT
		ip6tables -w -t filter -I ip6_forward_2_spi 1 -p tcp -j ACCEPT
		ip6tables -w -t filter -I ip6_forward_2_spi 1 -p udp -j ACCEPT
		ip6tables -w -t filter -A ip6_input_2_spi -p icmp --icmp-type 8 -j ACCEPT
		ip6tables -w -t filter -A ip6_input_2_spi -p 2 -j ACCEPT
		ip6tables -w -t filter -A ip6_input_2_spi -p tcp --dport 113 -j ACCEPT
	fi
	:'
	if [ "$ipv6_status" == "yes" ]; then		
		if [ "$anonymous_protect" == "yes" ]; then
			ip6tables -w -t filter -A ip6_input_2_spi -p icmpv6 --icmpv6-type echo-request -j reject
			ip6tables -w -t filter -A ip6_forward_2_spi -p icmpv6 --icmpv6-type echo-request -j reject
		else
			ip6tables -w -t filter -A ip6_input_2_spi -p icmpv6 --icmpv6-type echo-request -j ACCEPT
			ip6tables -w -t filter -A ip6_forward_2_spi -p icmpv6 --icmpv6-type echo-request -j ACCEPT
		fi
			
		if [ "$ident_protect" == "yes" ]; then
			ip6tables -w -t filter -A ip6_input_2_spi -p tcp --dport 113 -j reject
		else
			ip6tables -w -t filter -A ip6_input_2_spi -p tcp --dport 113 -j ACCEPT
		fi
	else
		ip6tables -w -t filter -I ip6_input_2_spi 1 -p tcp -j ACCEPT
		ip6tables -w -t filter -I ip6_input_2_spi 1 -p udp -j ACCEPT
		ip6tables -w -t filter -I ip6_forward_2_spi 1 -p tcp -j ACCEPT
		ip6tables -w -t filter -I ip6_forward_2_spi 1 -p udp -j ACCEPT
		
		ip6tables -w -t filter -A ip6_input_2_spi -p icmp --icmp-type 8 -j ACCEPT
		ip6tables -w -t filter -A ip6_input_2_spi -p 2 -j ACCEPT
		ip6tables -w -t filter -A ip6_input_2_spi -p tcp --dport 113 -j ACCEPT
	fi
	'
}

service_start ()
{
	echo "Received request to start $0)" >> $output_file
	start_ipv4
	start_ipv6
}

service_stop ()
{
    echo "Received request to stop $0" > $output_file
	input_rule=$(iptables -w -t filter -L -nv|grep input_2_spi)
	if [ -n "$input_rule" ]; then
		input_2_spi_id=$(iptables -w -t filter -L input_rule --line-numbers|grep "input to spi"| head -n 1 | awk '{print $1}')
		while [ -n "$input_2_spi_id" ]
		do
			iptables -w -t filter -D input_rule $input_2_spi_id
			input_2_spi_id=$(iptables -w -t filter -L input_rule --line-numbers|grep "input to spi"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F input_2_spi
	else
		iptables -w -t filter -N input_2_spi
	fi
	
	ip6_input_rule=$(ip6tables -w -t filter -L -nv|grep ip6_input_2_spi)
	if [ -n "$ip6_input_rule" ]; then
		ip6_input_2_spi_id=$(ip6tables -w -t filter -L input_rule --line-numbers|grep "input to spi"| head -n 1 | awk '{print $1}')
		while [ -n "$ip6_input_2_spi_id" ]
		do
			ip6tables -w -t filter -D input_rule $ip6_input_2_spi_id
			ip6_input_2_spi_id=$(ip6tables -w -t filter -L input_rule --line-numbers|grep "input to spi"| head -n 1 | awk '{print $1}')
		done		
		ip6tables -w -t filter -F ip6_input_2_spi
	else
		ip6tables -w -t filter -N ip6_input_2_spi
	fi
	
	ip6_forward_rule=$(ip6tables -w -t filter -L -nv|grep ip6_forward_2_spi)
	if [ -n "$ip6_forward_rule" ]; then
		ip6_forward_2_spi_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "forward to spi"| head -n 1 | awk '{print $1}')
		while [ -n "$ip6_forward_2_spi_id" ]
		do
			ip6tables -w -t filter -D forwarding_rule $ip6_forward_2_spi_id
			ip6_forward_2_spi_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "forward to spi"| head -n 1 | awk '{print $1}')
		done		
		ip6tables -w -t filter -F ip6_forward_2_spi
	else
		ip6tables -w -t filter -N ip6_forward_2_spi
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
