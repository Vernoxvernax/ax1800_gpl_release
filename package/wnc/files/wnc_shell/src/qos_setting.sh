#!/bin/sh

inset_module()
{
	#insert the module for iptables
	insmod xt_multiport >&- 2>&-
	insmod xt_connmark >&- 2>&-
}

reset_iptables_rule()
{
	#clear mac rule for qos
	iptables -w -t mangle -F qos_mac_Default
	iptables -w -t mangle -D FORWARD -j qos_mac_Default
	iptables -w -t mangle -X qos_mac_Default
	iptables -w -t mangle -N qos_mac_Default
	
	ip6tables -w -t mangle -F qos_mac_Default
	ip6tables -w -t mangle -D FORWARD -j qos_mac_Default
	ip6tables -w -t mangle -X qos_mac_Default
	ip6tables -w -t mangle -N qos_mac_Default
	
	#clear port rule for qos
	iptables -w -t mangle -F qos_Default
	iptables -w -t mangle -D FORWARD -j qos_Default
	iptables -w -t mangle -D OUTPUT -j qos_Default
	iptables -w -t mangle -X qos_Default
	iptables -w -t mangle -N qos_Default

	ip6tables -w -t mangle -F qos_Default
	ip6tables -w -t mangle -D FORWARD -j qos_Default
	ip6tables -w -t mangle -D OUTPUT -j qos_Default
	ip6tables -w -t mangle -X qos_Default
	ip6tables -w -t mangle -N qos_Default
}

add_rules_path()
{
	#make packet can mark with our rule
	iptables -w -t mangle -A FORWARD -j qos_mac_Default
	iptables -w -t mangle -A OUTPUT -j qos_Default
	iptables -w -t mangle -A FORWARD -j qos_Default
	
	ip6tables -w -t mangle -A FORWARD -j qos_mac_Default
	ip6tables -w -t mangle -A OUTPUT -j qos_Default
	ip6tables -w -t mangle -A FORWARD -j qos_Default
}

enable_mtk_hwnatqos()
{
	#/etc/init.d/mtkhnat enable
	#/etc/init.d/mtkhnat restart
	/sbin/mtkhnat enable
	/sbin/mtkhnat restart
}

disable_mtk_hwnatqos()
{
	#/etc/init.d/mtkhnat stop
	#/etc/init.d/mtkhnat disable
	/sbin/mtkhnat stop
	/sbin/mtkhnat disable
}

mapping_qos_str()
{
	#mapping qos priorty with MTK hwnat and GUI setting
	#UI Sring | UI Value | MTK index
	#High     |  3       |    3 //use 2 to replace with
	#Medium   |  2       |    0 //discard
	#Normal   |  1       |    2
	#Low      |  0       |    1

	if [ $1 -eq 2 ];then
		re_prior_index=3
	:'
	elif [ $1 -eq 2 ];then
		re_prior_index=0
	'
	elif [ $1 -eq 1 ];then
		re_prior_index=2
	elif [ $1 -eq 0 ];then
		re_prior_index=1
	else
		re_prior_index=4
	fi
	return $re_prior_index
}

add_qos_mac_rule()
{
	i_mac=0
	count_mac=$(uci -q get qos_database.summary.qos_count)
	while [ $i_mac != $count_mac ]
	do
		prior=$(uci get qos_database.qos${i_mac}.prior)
		mac=$(uci get qos_database.qos${i_mac}.client_mac)
		mapping_qos_str $prior
		prior_str=$?

		if [ "$mac" = "00:00:00:00:00:00" ]; then 
			echo "input mac is invalid" 
		else
			echo "input mac is $mac"  > /dev/console
			iptables -w -t mangle -A qos_mac_Default -m mark --mark 0 -m mac --mac-source $mac -j MARK --set-mark $prior_str
			ip6tables -w -t mangle -A qos_mac_Default -m mark --mark 0 -m mac --mac-source $mac -j MARK --set-mark $prior_str
			ebtables -t broute -A BROUTING -s $mac -j mark --mark-set $prior_str
		fi;
		i_mac=`expr $i_mac + 1`
	done
}

#main procedure for qos setting on iptables
i=0
j=1
count=$(uci -q get qos_database.summary.qos_count)
status=$(uci -q get qos_database.summary.qos_status)

if [ "$status" == "on" ]; then

	inset_module
	reset_iptables_rule
	
	add_qos_mac_rule
	:'
	while [ $i != $count ]
	do
		j=1
		while [ $j != 4 ]
		do
			prior=$(uci get qos_database.qos${i}.prior)
			portrange=$(uci get qos_database.qos${i}.port${j})
			startport=$(echo $portrange | cut -d '-' -f1)
			endport=$(echo $portrange | cut -d '-' -f2)
			proto=$(uci get qos_database.qos${i}.pro${j})
			mac=$(uci get qos_database.qos${i}.client_mac)
			#parsing port range for iptable command
			if [ $startport -ne 0 ] && [ $endport -ne 0 ];then
				if [ $startport -eq $endport ];then
					port_str="${startport}"
				elif [ $endport -gt $startport ];then
					port_str="${startport}:${endport}"
				else
					unset port_str
				fi
			else
				unset port_str
			fi
			
			mapping_qos_str $prior
			prior_str=$?
		
			#mapping protocol with GUI setting
			#UI Sring | UI Value 
			#TCP      |  1      
			#UDP      |  2      
			#BOTH     |  0      
			if [ -z "$port_str" ] || [ $prior_str -eq 4 ]; then
				echo "the port range[${port_str}] / prior_str[${prior_str}] is invalid " > /dev/console
			else
				echo "apply the iptables rule for port" > /dev/console
				if [ $proto -eq 1 ];then
					iptables -w -t mangle -A qos_Default -m mark --mark 0 -m tcp -p tcp --dport $port_str -j MARK --set-mark $prior_str
					ip6tables -w -t mangle -A qos_Default -m mark --mark 0 -m tcp -p tcp --dport $port_str -j MARK --set-mark $prior_str
				elif [ $proto -eq 2 ];then
					iptables -w -t mangle -A qos_Default -m mark --mark 0 -p udp -m udp --dport $port_str -j MARK --set-mark $prior_str
					ip6tables -w -t mangle -A qos_Default -m mark --mark 0 -p udp -m udp --dport $port_str -j MARK --set-mark $prior_str
				elif [ $proto -eq 0 ];then
					iptables -w -t mangle -A qos_Default -m mark --mark 0 -m tcp -p tcp --dport $port_str -j MARK --set-mark $prior_str
					iptables -w -t mangle -A qos_Default -m mark --mark 0 -p udp -m udp --dport $port_str -j MARK --set-mark $prior_str
					ip6tables -w -t mangle -A qos_Default -m mark --mark 0 -m tcp -p tcp --dport $port_str -j MARK --set-mark $prior_str
					ip6tables -w -t mangle -A qos_Default -m mark --mark 0 -p udp -m udp --dport $port_str -j MARK --set-mark $prior_str
				else
					:
				fi
			fi
			
			j=`expr $j + 1`
		done

		i=`expr $i + 1`
	done
	'
	add_rules_path
	enable_mtk_hwnatqos
	
else
	reset_iptables_rule
	disable_mtk_hwnatqos
fi
