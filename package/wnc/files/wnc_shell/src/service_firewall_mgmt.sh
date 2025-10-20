#!/bin/sh

output_file=/tmp/firewall_out
http_status_access=$(uci -q get firewall_global.MGMT.http_status_access)
https_status_access=$(uci -q get firewall_global.MGMT.https_status_access)
remote_status_access=$(uci -q get firewall_global.MGMT.remote_status_access)
remote_mgt_https=$(uci -q get firewall_global.MGMT.remote_mgt_https)
remote_ip_any=$(uci -q get firewall_global.MGMT.remote_ip_any)
remote_ip_start=$(uci -q get firewall_global.MGMT.remote_ip_start)
remote_ip_end=$(uci -q get firewall_global.MGMT.remote_ip_end)
http_wanport=$(uci -q get firewall_global.MGMT.http_wanport)
wan_if=$(uci -q get network_database.current_wan.ifname)
wan_ip=$(ifconfig $wan_if |grep 'inet addr' | cut -d: -f2 | awk '{print $1}')
lan_ip=$(uci -q get network.lan.ipaddr)

service_start ()
{
    echo "Received request to start $0)" >> $output_file

	# ACCEPT INPUT traffic from LAN
	input_lan_2_mgmt_id=$(iptables -w -t filter -L input_lan_rule --line-numbers|grep "input lan to mgmt"| head -n 1 | awk '{print $1}')
	if [ -z "$input_lan_2_mgmt_id" ]; then
		iptables -w -t filter -A input_lan_rule -p all -m comment --comment "input lan to mgmt" -j input_lan_2_mgmt
	fi
	if [ "$http_status_access" == "yes" ]; then
		iptables -w -t filter -A input_lan_2_mgmt -p tcp --dport 80 -m comment --comment "local http access" -j ACCEPT
	else
		iptables -w -t filter -A input_lan_2_mgmt -p tcp --dport 80 -m comment --comment "local http access" -j DROP
	fi
	
	if [ "$https_status_access" == "yes" ]; then
		iptables -w -t filter -A input_lan_2_mgmt -p tcp --dport 443 -m comment --comment "local https access" -j ACCEPT
	else
		iptables -w -t filter -A input_lan_2_mgmt -p tcp --dport 443 -m comment --comment "local https access" -j DROP
	fi

	if [ -z $wan_ip ]; then
		return;
	fi

	#Do DNAT at PREROUTING chain [NAT]
	if [ "$remote_status_access" == "yes" ]; then
		prerouting_2_mgmt_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to mgmt"| head -n 1 | awk '{print $1}')
		if [ -z "$prerouting_2_mgmt_id" ]; then
			iptables -w -t nat -A prerouting_wan_rule -m comment --comment "prerouting wan to mgmt" -j prerouting_wan_2_mgmt
		fi
		if [ "$remote_ip_any" == "1" ]; then
			if [ "$remote_mgt_https" == "1" ]; then
				iptables -w -t nat -A prerouting_wan_2_mgmt -p tcp --dport $http_wanport -m comment --comment "remote management" -d $wan_ip -j DNAT --to-destination $lan_ip:443
			else
				iptables -w -t nat -A prerouting_wan_2_mgmt -p tcp --dport $http_wanport -m comment --comment "remote management" -d $wan_ip -j DNAT --to-destination $lan_ip:80
			fi
		else
			if [ "$remote_mgt_https" == "1" ]; then
				iptables -w -t nat -A prerouting_wan_2_mgmt -p tcp --dport $http_wanport -m iprange --src-range $remote_ip_start-$remote_ip_end -m comment --comment "remote management" -d $wan_ip -j DNAT --to-destination $lan_ip:443
			else
				iptables -w -t nat -A prerouting_wan_2_mgmt -p tcp --dport $http_wanport -m iprange --src-range $remote_ip_start-$remote_ip_end -m comment --comment "remote management" -d $wan_ip -j DNAT --to-destination $lan_ip:80
			fi
		fi
		iptables -w -t nat -A prerouting_wan_2_mgmt -p icmp -m comment --comment "remote management" -d $wan_ip -j DNAT --to-destination $lan_ip
		
		input_wan_2_mgmt_id=$(iptables -w -t filter -L input_wan_rule --line-numbers|grep "input wan to mgmt"| head -n 1 | awk '{print $1}')
		if [ -z "$input_wan_2_mgmt_id" ]; then
			iptables -w -t filter -A input_wan_rule -p tcp -m comment --comment "input wan to mgmt" -j input_wan_2_mgmt
		fi
		if [ "$remote_mgt_https" == "1" ]; then
			iptables -w -t filter -A input_wan_2_mgmt -p tcp -d $lan_ip --dport 443 -m comment --comment "remote management" -j ACCEPT
		else
			iptables -w -t filter -A input_wan_2_mgmt -p tcp -d $lan_ip --dport 80 -m comment --comment "remote management" -j ACCEPT
		fi
	fi
}

service_stop ()
{
    echo "Received request to stop $0" > $output_file
	input_lan_chain=$(iptables -w -t filter -L -nv|grep input_lan_2_mgmt)
	if [ -n "$input_lan_chain" ]; then
		input_lan_2_mgmt_id=$(iptables -w -t filter -L input_lan_rule --line-numbers|grep "input lan to mgmt"| head -n 1 | awk '{print $1}')
		while [ -n "$input_lan_2_mgmt_id" ]
		do
			iptables -w -t filter -D input_lan_rule $input_lan_2_mgmt_id
			input_lan_2_mgmt_id=$(iptables -w -t filter -L input_lan_rule --line-numbers|grep "input lan to mgmt"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F input_lan_2_mgmt		
	else
		iptables -w -t filter -N input_lan_2_mgmt
	fi
	
	prerouting_wan_chain=$(iptables -w -t nat -L -nv|grep prerouting_wan_2_mgmt)
	if [ -n "$prerouting_wan_chain" ]; then
		prerouting_2_mgmt_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to mgmt"| head -n 1 | awk '{print $1}')
		while [ -n "$prerouting_2_mgmt_id" ]
		do
			iptables -w -t nat -D prerouting_wan_rule $prerouting_2_mgmt_id
			prerouting_2_mgmt_id=$(iptables -w -t nat -L prerouting_wan_rule --line-numbers|grep "prerouting wan to mgmt"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t nat -F prerouting_wan_2_mgmt	
	else
		iptables -w -t nat -N prerouting_wan_2_mgmt
	fi
	
	input_chain=$(iptables -w -t filter -L -nv|grep input_wan_2_mgmt)
	if [ -n "$input_chain" ]; then
		input_wan_2_mgmt_id=$(iptables -w -t filter -L input_wan_rule --line-numbers|grep "input to mgmt"| head -n 1 | awk '{print $1}')
		while [ -n "$input_wan_2_mgmt_id" ]
		do
			iptables -w -t filter -D input_wan_rule $input_wan_2_mgmt_id
			input_wan_2_mgmt_id=$(iptables -w -t filter -L input_wan_rule --line-numbers|grep "input to mgmt"| head -n 1 | awk '{print $1}')
		done	
		iptables -w -t filter -F input_wan_2_mgmt
	else
		iptables -w -t filter -N input_wan_2_mgmt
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
