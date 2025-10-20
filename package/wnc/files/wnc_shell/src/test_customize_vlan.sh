#!/bin/sh

if [ "$#" -ne 3 ]; then
	echo "Please input main_vlan, tv_vlan, tv_ip_gateway"
	echo "Usage: $0 <main_vlan> <tv_vlan> <tv_ip_gateway>"
	echo "if <main_vlan> is equal to 0, there is no vlan tag on main interface"
	exit 1
fi	

echo "Main Path VLAN: $1";
echo "TV Path VLAN: $2";
echo "TV path Gateway IP: $3";

#default the config
cp -rf /etc/config/network_init_backup /etc/config/network

#main vlan interface
if [ "$1" == "0" ]; then
	uci set network.wan.defaultroute='1'
else
	uci set network.wan.ifname='eth1.'$1''
	uci set network.wan.defaultroute='1'
	uci set network.wan6.ifname='eth1.'$1''
fi
#TV vlan interface
uci set network.wantv=interface
uci set network.wantv.proto='dhcp'
uci set network.wantv.hostname='T-Mobile'
uci set network.wantv.ifname='eth1.'$2''
uci set network.wantv.defaultroute='0'
uci set network.wan6tv=interface
uci set network.wan6tv.ifname='eth1.'$2''
uci set network.wan6tv.proto='dhcpv6'

#update vlan config for switch
if [ "$1" == "0" ]; then
	uci set network.@switch_vlan[1]=switch_vlan
	uci set network.@switch_vlan[1].device='switch0'
	uci set network.@switch_vlan[1].vlan='2'
	uci set network.@switch_vlan[1].ports='4 5'
	uci add network switch_vlan > /dev/null 2>&1
	uci set network.@switch_vlan[2]=switch_vlan
	uci set network.@switch_vlan[2].device='switch0'
	uci set network.@switch_vlan[2].vlan=''$2''
	uci set network.@switch_vlan[2].ports='4t 5t'
else
	uci set network.@switch_vlan[1]=switch_vlan
	uci set network.@switch_vlan[1].device='switch0'
	uci set network.@switch_vlan[1].vlan=''$1''
	uci set network.@switch_vlan[1].ports='4t 5t'
	uci add network switch_vlan > /dev/null 2>&1
	uci set network.@switch_vlan[2]=switch_vlan
	uci set network.@switch_vlan[2].device='switch0'
	uci set network.@switch_vlan[2].vlan=''$2''
	uci set network.@switch_vlan[2].ports='4t 5t'
fi

#add static route rule
uci set network.TV1=route
uci set network.TV1.interface='wantv'
uci set network.TV1.target='178.172.200.6'
uci set network.TV1.netmask='255.255.255.255'
uci set network.TV1.gateway=''$3''
uci set network.TV2=route
uci set network.TV2.interface='wantv'
uci set network.TV2.target='153.12.2.0'
uci set network.TV2.netmask='255.255.255.0'
uci set network.TV2.gateway=''$3''
uci set network.TV3=route
uci set network.TV3.interface='wantv'
uci set network.TV3.target='153.12.2.3'
uci set network.TV3.netmask='255.255.255.255'
uci set network.TV3.gateway=''$3''
uci set network.TV4=route
uci set network.TV4.interface='wantv'
uci set network.TV4.target='83.220.101.56'
uci set network.TV4.netmask='255.255.255.255'
uci set network.TV4.gateway=''$3''

#update the firewall rule
uci add_list firewall.@zone[1].network='wantv'
uci add_list firewall.@zone[1].network='wan6tv'

#commit to flash
uci commit

#trigger the config
/etc/init.d/network restart

