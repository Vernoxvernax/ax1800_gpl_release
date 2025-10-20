#!/bin/sh
lan_ip=$(uci -q get network.lan.ipaddr)
netmask=$(uci -q get network.lan.netmask)

## update lan ip of firewall rules
/sbin/update_lan_ip_of_rules.sh

web_access_id=$(iptables -w -t nat -L prerouting_rule --line-numbers|grep "Web Access"| head -n 1 | awk '{print $1}')
while [ -n "$web_access_id" ]
do
	iptables -w -t nat -D prerouting_rule $web_access_id
	web_access_id=$(iptables -w -t nat -L prerouting_rule --line-numbers|grep "Web Access"| head -n 1 | awk '{print $1}')
done
iptables -w -t nat -A prerouting_rule -p tcp -s $lan_ip/$netmask -d $lan_ip --dport 80 -m comment --comment "Web Access" -j ACCEPT

## Parental control
/sbin/parental_ctrl_user

## DMZ of firewall
/sbin/service_firewall_DMZ.sh restart

## vpn passthrough of firewall
/sbin/service_vpn_passthrough.sh restart

## singleport of firewall
#/sbin/service_firewall_singleport.sh restart

## portforwarding of firewall
/sbin/service_firewall_portforwarding.sh restart

## Remote management of firewall
/sbin/service_firewall_mgmt.sh restart

## SPI of firewall (MUST at the bottom)
/sbin/service_firewall_spi.sh restart

## advance routing (NAT, dynamic routing, static routing)
/sbin/service_adv_route.sh restart

## IPv6 of firewall
#/sbin/service_firewall_ipv6.sh restart

## porttrigger of firewall
#/sbin/service_firewall_porttriggering.sh restart

## QoS of firewall
/sbin/service_qos.sh restart

## SIP of firewall
/sbin/service_sip_alg.sh restart

## cdrouter_firewall_508
/sbin/service_forward_strict.sh restart

ip6_lan_forward_2_wan_rule=$(ip6tables -w -t filter -L -nv|grep ip6_lan_forward_2_wan)
if [ -n "$ip6_lan_forward_2_wan_rule" ]; then
	ip6_lan_forward_2_wan_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "lan forward to wan"| head -n 1 | awk '{print $1}')
	while [ -n "$ip6_lan_forward_2_wan_id" ]
	do
		ip6tables -w -t filter -D forwarding_rule $ip6_lan_forward_2_wan_id
		ip6_lan_forward_2_wan_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "lan forward to wan"| head -n 1 | awk '{print $1}')
	done
	ip6tables -w -t filter -F ip6_lan_forward_2_wan
else
	ip6tables -w -t filter -N ip6_lan_forward_2_wan
fi
ip6_forward_2_wan_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "ip6 forward to wan"| head -n 1 | awk '{print $1}')
if [ -z "$ip6_forward_2_wan_id" ]; then
	ip6tables -w -t filter -I forwarding_rule 1 -p all -i br-lan -o eth1 -m comment --comment "ip6 forward to wan" -j ip6_lan_forward_2_wan
fi
ip6tables -w -t filter -A ip6_lan_forward_2_wan -p all -j ACCEPT

ip6_wan_forward_2_lan_rule=$(ip6tables -w -t filter -L -nv|grep ip6_wan_forward_2_lan)
if [ -n "$ip6_wan_forward_2_lan_rule" ]; then
	ip6_wan_forward_2_lan_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "wan forward to lan"| head -n 1 | awk '{print $1}')
	while [ -n "$ip6_wan_forward_2_lan_id" ]
	do
		ip6tables -w -t filter -D forwarding_rule $ip6_wan_forward_2_lan_id
		ip6_wan_forward_2_lan_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "wan forward to lan"| head -n 1 | awk '{print $1}')
	done
	ip6tables -w -t filter -F ip6_wan_forward_2_lan
else
	ip6tables -w -t filter -N ip6_wan_forward_2_lan
fi
ip6_forward_2_lan_id=$(ip6tables -w -t filter -L forwarding_rule --line-numbers|grep "ip6 forward to lan"| head -n 1 | awk '{print $1}')
if [ -z "$ip6_forward_2_lan_id" ]; then
	ip6tables -w -t filter -I forwarding_rule 1 -p all -i eth1 -o br-lan -m comment --comment "ip6 forward to lan" -j ip6_wan_forward_2_lan
fi
ip6tables -w -t filter -A ip6_wan_forward_2_lan -p tcp -m tcp --tcp-flags FIN,ACK SYN -j ACCEPT
