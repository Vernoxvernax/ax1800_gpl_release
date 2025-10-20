#!/bin/sh

#/sbin/firewall.sh

# If bridge mode with static ip, need to write gateway to /etc/resolv.conf
protocol=$(uci -q get network_database.current_protocol.protocol)
bridge_mode=$(uci -q get network_database.bridge.mode)
lan_gateway=$(uci -q get network.lan.gateway)
pc_enabled=$(uci -q get parental_ctrl.global.pc_enabled)
resolv_file=/etc/resolv.conf

# Clean boot count
mtd erase senv

if [ "$pc_enabled" == "no" ]; then
	rmmod parental_ctrl_kernel
fi

if [ "$protocol" == "auto" ]; then
	if [ "$bridge_mode" == "static" ]; then
		mv $resolv_file /etc/resolv.conf.bak
		echo "nameserver $lan_gateway" > $resolv_file
    fi
fi

# Force client to renew ip for dnsmasq request to establish dhcp table
switch phy cl22 w 0 0 0x1240
switch phy cl22 w 1 0 0x1240
switch phy cl22 w 2 0 0x1240
switch phy cl22 w 3 0 0x1240
sleep 5

# When dut boot up, dd the vlan priority on interface
vlan_trigger.sh 1

#boot up link manager
/etc/init.d/link_mgr restart

#boot up wireless bridge service
/sbin/service_wifi_bridge.sh restart

#avahi daemon is keep registering status and force to restart it
/etc/init.d/avahi-daemon restart

#RFC4787: keep UDP mapping alive at least for 2 minutes.
sysctl -w net.netfilter.nf_conntrack_udp_timeout=120

#RFC5508: keep ICMP Query sessions alive at least for 1 minute.
sysctl -w net.netfilter.nf_conntrack_icmp_timeout=60

#Verify checksum of incoming packets.
sysctl -w net.netfilter.nf_conntrack_checksum=1

# Verify DUT ARP mode behavior - open, restricted, strict (arp_40)
sysctl -w net.ipv4.conf.all.arp_ignore=2

