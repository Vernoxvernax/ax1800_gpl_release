#!/bin/sh

function ext_wan_phy_support()
{
    ext_phy=`uci show network 2> /dev/null | grep 'eth2'`
	if [ "$ext_phy" != "" ]; then
        echo "1"
    else
        echo "0"
    fi
}

#    $1 = enable or disable
if [ "$1" = "enable" ] || [ "$1" = "" ]; then

    wan_vid=$(uci -q get vlan_database.mpdn_summary.wan_vid)
    wantv_vid=$(uci -q get vlan_database.mpdn_summary.wantv_vid)

    ext_wan_phy=$(ext_wan_phy_support)
    if [ "$ext_wan_phy" = "0" ]; then
    #main vlan interface
    uci set network.wan.ifname='eth1.'$wan_vid''
    uci set network.wan.defaultroute='1'
    uci set network.wan6.ifname='eth1.'$wan_vid''
    uci set network.wan_dev.name='eth1.'$wan_vid''

    #TV vlan interface
    uci set network.wantv=interface
    uci set network.wantv.proto='dhcp'
    uci set network.wantv.hostname='T-Mobile'
    uci set network.wantv.ifname='eth1.'$wantv_vid''
    uci set network.wantv.defaultroute='0'
    uci set network.wan6tv=interface
    uci set network.wan6tv.ifname='eth1.'$wantv_vid''
    uci set network.wan6tv.proto='dhcpv6'

    #update vlan config for switch
    uci set network.@switch_vlan[1]=switch_vlan
    uci set network.@switch_vlan[1].device='switch0'
    uci set network.@switch_vlan[1].vlan=''$wan_vid''
    uci set network.@switch_vlan[1].ports='4t 5t'
    uci add network switch_vlan > /dev/null 2>&1
    uci set network.@switch_vlan[2]=switch_vlan
    uci set network.@switch_vlan[2].device='switch0'
    uci set network.@switch_vlan[2].vlan=''$wantv_vid''
    uci set network.@switch_vlan[2].ports='4t 5t'
    else
    #main vlan interface
    uci set network.wan.ifname='eth1.'$wan_vid''
    uci set network.wan.defaultroute='1'
    uci set network.wan6.ifname='eth1.'$wan_vid''

    uci set network.wan_dev.name='eth1.'$wan_vid''
	uci set network.wan_dev.vid=''$wan_vid''

    #TV vlan interface
    uci set network.wantv=interface
    uci set network.wantv.proto='dhcp'
    uci set network.wantv.hostname='T-Mobile'
    uci set network.wantv.ifname='eth1.'$wantv_vid''
    uci set network.wantv.defaultroute='0'
    uci set network.wan6tv=interface
    uci set network.wan6tv.ifname='eth1.'$wantv_vid''
    uci set network.wan6tv.proto='dhcpv6'

    uci set network.wantv_dev='device'
    uci set network.wantv_dev.name='eth1.'$wantv_vid''
    uci set network.wantv_dev.type='8021q'
    uci set network.wantv_dev.vid=''$wantv_vid''
    uci set network.wantv_dev.ifname='eth2'

    #update vlan config for switch
    uci set network.@switch_vlan[1]=switch_vlan
    uci set network.@switch_vlan[1].device='switch0'
    uci set network.@switch_vlan[1].vlan=''$wan_vid''
    uci set network.@switch_vlan[1].ports='4t 5t 6t'
    uci add network switch_vlan > /dev/null 2>&1
    uci set network.@switch_vlan[2]=switch_vlan
    uci set network.@switch_vlan[2].device='switch0'
    uci set network.@switch_vlan[2].vlan=''$wantv_vid''
    uci set network.@switch_vlan[2].ports='4t 5t 6t'
    fi
    uci commit

    #reload the network to enable vlan interface
    reload_config
    sleep 5

    #get TV interface gatewat IP
    wantv_gateway=$(route -n | grep eth1.'$wantv_vid' | grep UH | awk '{ print $1 }')

    #add static route rule
    uci set network.TV1=route
    uci set network.TV1.interface='wantv'
    uci set network.TV1.target='178.172.200.6'
    uci set network.TV1.netmask='255.255.255.255'
    #uci set network.TV1.gateway=''$wantv_gateway''
    uci set network.TV2=route
    uci set network.TV2.interface='wantv'
    uci set network.TV2.target='153.12.2.0'
    uci set network.TV2.netmask='255.255.255.0'
    #uci set network.TV2.gateway=''$wantv_gateway''
    uci set network.TV3=route
    uci set network.TV3.interface='wantv'
    uci set network.TV3.target='153.12.2.3'
    uci set network.TV3.netmask='255.255.255.255'
    #uci set network.TV3.gateway=''$wantv_gateway''
    uci set network.TV4=route
    uci set network.TV4.interface='wantv'
    uci set network.TV4.target='83.220.101.56'
    uci set network.TV4.netmask='255.255.255.255'
    #uci set network.TV4.gateway=''$wantv_gateway''

    #update the firewall rule
    uci add_list firewall.@zone[1].network='wantv'
    uci add_list firewall.@zone[1].network='wan6tv'

elif [ "$1" = "disable" ]; then
    uci set vlan_database.vlan_summary.vlan_status='0'
    while true; do
        vlannum=$(uci show | grep network.@switch_vlan | wc -l)
        if [ "$vlannum" = "0" ]; then
            echo -ne "\n[WNC_SYNC][I] vlan deleted\n\n" > /dev/console
            break
        else
            uci -q delete network.@switch_vlan[0]
            echo -ne "\n[WNC_SYNC][I] delete vlan\n\n" > /dev/console
        fi
    done

    ext_wan_phy=$(ext_wan_phy_support)
    if [ "$ext_wan_phy" = "0" ]; then
    #add
    uci add network switch_vlan
    uci add network switch_vlan

    #set
    uci set network.@switch_vlan[0].device='switch0'
    uci set network.@switch_vlan[0].vlan='1'
    uci set network.@switch_vlan[0].ports='0 1 2 3 6'
    uci set network.lan.ifname='eth0'
    uci set network.@switch_vlan[1].device='switch0'
    uci set network.@switch_vlan[1].vlan='2'
    uci set network.@switch_vlan[1].ports='4 5'
    uci set network.wan.ifname='eth1'
    uci set network.wan6.ifname='eth1'
    uci set network.wan_dev.name='eth1'

    #delete
    uci -q delete network.wantv.defaultroute
    uci -q delete network.TV1
    uci -q delete network.TV2
    uci -q delete network.TV3
    uci -q delete network.TV4
    uci -q delete network.wantv
    uci -q delete network.wan6tv
    else
    #add
    uci add network switch_vlan
    uci add network switch_vlan

    #set
    uci set network.@switch_vlan[0].device='switch0'
    uci set network.@switch_vlan[0].vlan='1'
    uci set network.@switch_vlan[0].ports='0 1 2 3 6t'
    uci set network.lan.ifname='eth0'

	uci set network.lan_dev.name='eth0'
	uci set network.type='8021q'
	uci set network.vid='1'
	uci set network.ifname='eth2'

    uci set network.@switch_vlan[1].device='switch0'
    uci set network.@switch_vlan[1].vlan='2'
    uci set network.@switch_vlan[1].ports='4 5 6t'
    uci set network.wan.ifname='eth1'
    uci set network.wan6.ifname='eth1'

	uci set network.wan_dev.name='eth1'
	uci set network.type='8021q'
	uci set network.vid='2'
	uci set network.ifname='eth2'

    #delete
    uci -q delete network.wantv.defaultroute
    uci -q delete network.TV1
    uci -q delete network.TV2
    uci -q delete network.TV3
    uci -q delete network.TV4
    uci -q delete network.wantv
    uci -q delete network.wan6tv
    uci -q delete network.wantv_dev
    fi

    uci -q del_list firewall.@zone[1].network=wantv && uci -q del_list firewall.@zone[1].network=wan6tv

else
    echo -ne "\n[WNC_SYNC][I] disable vlan error!\n\n" > /dev/console
    exit 1
fi
uci commit

reload_config

