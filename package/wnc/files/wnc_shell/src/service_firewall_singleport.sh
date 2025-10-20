#!/bin/sh

output_file=/tmp/firewall_out
count=$(uci -q get singleport.global.count)
wan_if=$(uci -q get network_database.current_wan.ifname)
wan_ip=$(ifconfig $wan_if |grep 'inet addr' | cut -d: -f2 | awk '{print $1}')
lan_ip=$(uci -q get network.lan.ipaddr)
netmask=$(uci -q get network.lan.netmask)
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
		from=$(uci get singleport.@rule[$i].from)
		to=$(uci get singleport.@rule[$i].to)
		ip=$(uci get singleport.@rule[$i].ip)
		proto=$(uci get singleport.@rule[$i].proto)
		enable=$(uci get singleport.@rule[$i].enable)
		
		if [ "$enable" == "yes" ]; then
			#filter WAN to LAN forward
			forwarding_wan_2_singleport_id=$(iptables -w -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to singleport"| head -n 1 | awk '{print $1}')
			if [ -z "$forwarding_wan_2_singleport_id" ]; then
				iptables -w -t filter -A forwarding_wan_rule -p all -m comment --comment "forwarding wan to singleport" -j forwarding_wan_2_singleport
			fi
			if [ "$proto" == "tcp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t filter -A forwarding_wan_2_singleport -p tcp -d $ip --dport $to -j ACCEPT
			fi
			if [ "$proto" == "udp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t filter -A forwarding_wan_2_singleport -p udp -d $ip --dport $to -j ACCEPT
			fi
			
			#filter LAN to LAN forward
			forwarding_lan_2_singleport_id=$(iptables -w -t filter -L forwarding_lan_rule --line-numbers|grep "forwarding lan to singleport"| head -n 1 | awk '{print $1}')
			if [ -z "$forwarding_lan_2_singleport_id" ]; then
				iptables -w -t filter -A forwarding_lan_rule -p all -m comment --comment "forwarding lan to singleport" -j forwarding_lan_2_singleport
			fi
			if [ "$proto" == "tcp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t filter -A forwarding_lan_2_singleport -p tcp -d $ip --dport $to -j ACCEPT
			fi
			if [ "$proto" == "udp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t filter -A forwarding_lan_2_singleport -p udp -d $ip --dport $to -j ACCEPT
			fi
			
			#NAT prerouting WAN
			prerouting_wan_2_singleport_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to singleport"| head -n 1 | awk '{print $1}')
			if [ -z "$prerouting_wan_2_singleport_id" ]; then
				iptables -w -t nat -A prerouting_wan_rule -p all -m comment --comment "prerouting wan to singleport" -j prerouting_wan_2_singleport
			fi
			if [ "$proto" == "tcp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t nat -A prerouting_wan_2_singleport -p tcp -d $wan_ip --dport $from -j DNAT --to-destination $ip:$to
			fi
			if [ "$proto" == "udp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t nat -A prerouting_wan_2_singleport -p udp -d $wan_ip --dport $from -j DNAT --to-destination $ip:$to
			fi
			
			#NAT prerouting LAN
			prerouting_lan_2_singleport_id=$(iptables -w -t nat -L prerouting_lan_rule --line-numbers|grep "prerouting lan to singleport"| head -n 1 | awk '{print $1}')
			if [ -z "$prerouting_lan_2_singleport_id" ]; then
				iptables -w -t nat -A prerouting_lan_rule -p all -m comment --comment "prerouting lan to singleport" -j prerouting_lan_2_singleport
			fi
			if [ "$proto" == "tcp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t nat -A prerouting_lan_2_singleport -p tcp -d $lan_ip --dport $from -j DNAT --to-destination $ip:$to
				iptables -w -t nat -A prerouting_lan_2_singleport -p tcp -d $wan_ip --dport $from -j DNAT --to-destination $ip:$to
			fi			
			if [ "$proto" == "udp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t nat -A prerouting_lan_2_singleport -p udp -d $lan_ip --dport $from -j DNAT --to-destination $ip:$to
				iptables -w -t nat -A prerouting_lan_2_singleport -p udp -d $wan_ip --dport $from -j DNAT --to-destination $ip:$to
			fi
			
			#NAT postrouting lan
			postrouting_lan_2_singleport_id=$(iptables -w -t nat -L postrouting_lan_rule --line-numbers|grep "postrouting lan to singleport"| head -n 1 | awk '{print $1}')
			if [ -z "$postrouting_lan_2_singleport_id" ]; then
				iptables -w -t nat -A postrouting_lan_rule -p all -m comment --comment "postrouting lan to singleport" -j postrouting_lan_2_singleport
			fi
			if [ "$proto" == "tcp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t nat -A postrouting_lan_2_singleport -p tcp -s $lan_ip/$netmask -d $ip --dport $to -j SNAT --to-source $lan_ip
			fi
			if [ "$proto" == "udp" -o "$proto" == "tcpudp" ]; then
				iptables -w -t nat -A postrouting_lan_2_singleport -p udp -s $lan_ip/$netmask -d $ip --dport $to -j SNAT --to-source $lan_ip
			fi
		fi
		i=`expr $i + 1`
	done
}

service_stop ()
{
	echo "Received request to stop $0" >> $output_file
	#filter WAN to LAN forward
	forwarding_wan_chain=$(iptables -w -t filter -L -nv|grep forwarding_wan_2_singleport)
	if [ -n "$forwarding_wan_chain" ]; then
		forwarding_wan_2_singleport_id=$(iptables -w -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to singleport"| head -n 1 | awk '{print $1}')
		while [ -n "$forwarding_wan_2_singleport_id" ]
		do
			iptables -w -t filter -D forwarding_wan_rule $forwarding_wan_2_singleport_id
			forwarding_wan_2_singleport_id=$(iptables -w -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to singleport"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F forwarding_wan_2_singleport		
	else
		iptables -w -t filter -N forwarding_wan_2_singleport
	fi

	#filter LAN to LAN forward
	forwarding_lan_chain=$(iptables -w -t filter -L -nv|grep forwarding_lan_2_singleport)
	if [ -n "$forwarding_lan_chain" ]; then
		forwarding_lan_2_singleport_id=$(iptables -w -t filter -L forwarding_lan_rule --line-numbers|grep "forwarding lan to singleport"| head -n 1 | awk '{print $1}')
		while [ -n "$forwarding_lan_2_singleport_id" ]
		do
			iptables -w -t filter -D forwarding_lan_rule $forwarding_lan_2_singleport_id
			forwarding_lan_2_singleport_id=$(iptables -w -t filter -L forwarding_lan_rule --line-numbers|grep "forwarding lan to singleport"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F forwarding_lan_2_singleport
	else
		iptables -w -t filter -N forwarding_lan_2_singleport
	fi
	
	#nat prerouting from WAN
	prerouting_wan_chain=$(iptables -w -t nat -L -nv|grep prerouting_wan_2_singleport)
	if [ -n "$prerouting_wan_chain" ]; then
		prerouting_wan_2_singleport_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to singleport"| head -n 1 | awk '{print $1}')
		while [ -n "$prerouting_wan_2_singleport_id" ]
		do
			iptables -w -t nat -D prerouting_wan_rule $prerouting_wan_2_singleport_id
			prerouting_wan_2_singleport_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to singleport"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t nat -F prerouting_wan_2_singleport	
	else
		iptables -w -t nat -N prerouting_wan_2_singleport
	fi
	
	#nat prerouting for LAN
	prerouting_lan_chain=$(iptables -w -t nat -L -nv|grep prerouting_lan_2_singleport)
	if [ -n "$prerouting_lan_chain" ]; then
		prerouting_lan_2_singleport_id=$(iptables -w -t nat -L prerouting_lan_rule --line-numbers|grep "prerouting lan to singleport"| head -n 1 | awk '{print $1}')
		while [ -n "$prerouting_lan_2_singleport_id" ]
		do
			iptables -w -t nat -D prerouting_lan_rule $prerouting_lan_2_singleport_id
			prerouting_lan_2_singleport_id=$(iptables -w -t nat -L prerouting_lan_rule --line-numbers|grep "prerouting lan to singleport"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t nat -F prerouting_lan_2_singleport		
	else
		iptables -w -t nat -N prerouting_lan_2_singleport
	fi
	
	#nat postrouting to LAN
	postrouting_lan_chain=$(iptables -w -t nat -L -nv|grep postrouting_lan_2_singleport)
	if [ -n "$postrouting_lan_chain" ]; then
		postrouting_lan_2_singleport_id=$(iptables -w -t nat -L postrouting_lan_rule --line-numbers|grep "postrouting lan to singleport"| head -n 1 | awk '{print $1}')
		while [ -n "$postrouting_lan_2_singleport_id" ]
		do
			iptables -w -t nat -D postrouting_lan_rule $postrouting_lan_2_singleport_id
			postrouting_lan_2_singleport_id=$(iptables -w -t nat -L postrouting_lan_rule --line-numbers|grep "postrouting lan to singleport"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t nat -F postrouting_lan_2_singleport
	else
		iptables -w -t nat -N postrouting_lan_2_singleport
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


