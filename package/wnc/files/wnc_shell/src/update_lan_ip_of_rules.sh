#!/bin/sh

old_lease_file=/tmp/bk_dhcp.leases
lan_ip_1=$(uci -q get network.lan.ipaddr|cut -d "." -f 1)
lan_ip_2=$(uci -q get network.lan.ipaddr|cut -d "." -f 2)
lan_ip_3=$(uci -q get network.lan.ipaddr|cut -d "." -f 3)
netmask=$(uci -q get network.lan.netmask)
singleport_update()
{
	if [ "$netmask" == "255.255.255.0" ]; then
		i=0
		count=$(uci get singleport.global.count)

		while [ $i != $count ]
		do
			ip_4=$(uci -q get singleport.@rule[$i].ip|cut -d "." -f 4)
			uci -q set singleport.@rule[$i].ip=$lan_ip_1.$lan_ip_2.$lan_ip_3.$ip_4		
			i=`expr $i + 1`
		done
		uci commit singleport
	else
		rm -rf /etc/config/singleport
	fi
}

portforwarding_update()
{
	if [ "$netmask" == "255.255.255.0" ]; then
		i=0
		count=$(uci -q get portforwarding.global.count)
		
		while [ $i != $count ]
		do
			ip_4=$(uci -q get portforwarding.@rule[$i].ip|cut -d "." -f 4)
			uci -q set portforwarding.@rule[$i].ip=$lan_ip_1.$lan_ip_2.$lan_ip_3.$ip_4	
			i=`expr $i + 1`
		done
		uci commit portforwarding
	else
		rm -rf /etc/config/portforwarding
	fi
}

dmz_update()
{
	if [ "$netmask" == "255.255.255.0" ]; then
		dmz_ip_4=$(uci -q get firewall_global.DMZ.dest_ip|cut -d "." -f 4)
		uci -q set firewall_global.DMZ.dest_ip=$lan_ip_1.$lan_ip_2.$lan_ip_3.$dmz_ip_4		
	else
		uci -q set firewall_global.DMZ.dest_ip=$lan_ip_1.$lan_ip_2.$lan_ip_3.0
	fi
	uci commit firewall_global
}

if [ -e $old_lease_file ]; then
	singleport_update
	portforwarding_update
	dmz_update
fi
