#!/bin/sh

output_file=/tmp/firewall_out
dmz_status=$(uci -q get firewall_global.DMZ.status)
dmz_src_any=$(uci -q get firewall_global.DMZ.src_any)
dmz_src_ip_start=$(uci -q get firewall_global.DMZ.src_ip_start)
dmz_src_ip_end=$(uci -q get firewall_global.DMZ.src_ip_end)
dmz_dest_any=$(uci -q get firewall_global.DMZ.dest_any)
dmz_dest_ip=$(uci -q get firewall_global.DMZ.dest_ip)
dmz_mac=$(uci -q get firewall_global.DMZ.mac)
wan_if=$(uci -q get network_database.current_wan.ifname)
wan_ip=$(ifconfig $wan_if |grep 'inet addr' | cut -d: -f2 | awk '{print $1}')
lan_ip=$(uci -q get network.lan.ipaddr)
br_if="br-lan"

service_start ()
{
	echo "Received request to start $0)" >> $output_file
	if [ -z $wan_ip ]; then
		return;
	fi
	
	if [ "$dmz_dest_any" == "0" ]; then
		#target_ip=$(cat /tmp/dhcp.leases | grep -i $dmz_mac | cut -d " " -f 3)
		target_ip=$(cat /proc/net/arp |grep -i $dmz_mac | awk '{print $1}')
		if [ -z "$target_ip" ]; then
			target_ip="0.0.0.0"
			echo "Failed to translate $dmz_mac to ip" >> $output_file
			return
		else
			dmz_dest_ip=$target_ip
		fi
	fi
   		
	if [ "$dmz_status" == "yes" ]; then		
		#1. Do DNAT at PREROUTING chain [NAT]
		prerouting_wan_2_dmz_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to DMZ"| head -n 1 | awk '{print $1}')
		if [ -z "$prerouting_wan_2_dmz_id" ]; then
			iptables -w -t nat -A prerouting_wan_rule -i $wan_if -m comment --comment "prerouting wan to DMZ" -j prerouting_wan_2_DMZ
		fi
		if [ "$dmz_src_any" == "1" ]; then
			#iptables -w -t nat -A prerouting_wan_2_DMZ -d $wan_ip -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p tcp -d $wan_ip -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p udp -d $wan_ip -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p icmp --icmp-type echo-request -d $wan_ip -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p 2 -d $wan_ip -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p all -d $wan_ip -j DNAT --to-destination $dmz_dest_ip
		else
			#iptables -w -t nat -A prerouting_wan_2_DMZ -d $wan_ip -m iprange --src-range $dmz_src_ip_start-$dmz_src_ip_end -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p tcp -d $wan_ip -m iprange --src-range $dmz_src_ip_start-$dmz_src_ip_end -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p udp -d $wan_ip -m iprange --src-range $dmz_src_ip_start-$dmz_src_ip_end -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p icmp --icmp-type echo-request -d $wan_ip -m iprange --src-range $dmz_src_ip_start-$dmz_src_ip_end -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p 2 -d $wan_ip -m iprange --src-range $dmz_src_ip_start-$dmz_src_ip_end -j DNAT --to-destination $dmz_dest_ip
			iptables -w -t nat -A prerouting_wan_2_DMZ -p all -d $wan_ip -m iprange --src-range $dmz_src_ip_start-$dmz_src_ip_end -j DNAT --to-destination $dmz_dest_ip
		fi
		
		#2. Accept WAN to LAN IP which dest is LAN IP [FILTER]
		forwarding_wan_2_dmz_id=$(iptables -w -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to DMZ"| head -n 1 | awk '{print $1}')
		if [ -z "$forwarding_wan_2_dmz_id" ]; then
			iptables -w -t filter -A forwarding_wan_rule -o $br_if -m comment --comment "forwarding wan to DMZ" -j forwarding_wan_2_DMZ
		fi

		iptables -w -t filter -A forwarding_wan_2_DMZ -d $dmz_dest_ip -j ACCEPT
	fi
}

service_stop ()
{
    echo "Received request to stop $0" >> $output_file
	#1. Clean DNAT at PREROUTING chain [NAT]
	prerouting_wan_chain=$(iptables -w -t nat -L -nv|grep prerouting_wan_2_DMZ)
	if [ -n "$prerouting_wan_chain" ]; then
		prerouting_wan_2_dmz_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to DMZ"| head -n 1 | awk '{print $1}')
		while [ -n "$prerouting_wan_2_dmz_id" ]
		do
			iptables -w -t nat -D prerouting_wan_rule $prerouting_wan_2_dmz_id
			prerouting_wan_2_dmz_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to DMZ"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t nat -F prerouting_wan_2_DMZ
	else
		iptables -w -t nat -N prerouting_wan_2_DMZ
	fi

	#2. Clean rule of Accept WAN to LAN IP which dest is LAN IP [FILTER]
	forwarding_wan_chain=$(iptables -w -t filter -L -nv|grep forwarding_wan_2_DMZ)
	if [ -n "$forwarding_wan_chain" ]; then
		forwarding_wan_2_dmz_id=$(iptables -w -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to DMZ"| head -n 1 | awk '{print $1}')
		while [ -n "$forwarding_wan_2_dmz_id" ]
		do
			iptables -w -t filter -D forwarding_wan_rule $forwarding_wan_2_dmz_id
			forwarding_wan_2_dmz_id=$(iptables -w -t filter -L forwarding_wan_rule --line-numbers|grep "forwarding wan to DMZ"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F forwarding_wan_2_DMZ
	else
		iptables -w -t filter -N forwarding_wan_2_DMZ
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
