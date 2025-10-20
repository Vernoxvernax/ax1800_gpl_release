#!/bin/sh 

bootup_flag=$1
vlan_status=$(uci -q get vlan_database.vlan_summary.vlan_status)
vlan_wan_vid=$(uci -q get vlan_database.vlan_summary.wan_vid)
vlan_wan_tagged=$(uci -q get vlan_database.vlan_summary.wan_tag)
vlan_wan_priority=$(uci -q get vlan_database.vlan_summary.wan_priority)
vlan_lan2_vid=$(uci -q get vlan_database.vlan_summary.lan2_vid)
vlan_lan2_tagged=$(uci -q get vlan_database.vlan_summary.lan2_tag)
vlan_lan2_priority=$(uci -q get vlan_database.vlan_summary.lan2_priority)
vlan_lan3_vid=$(uci -q get vlan_database.vlan_summary.lan3_vid)
vlan_lan3_tagged=$(uci -q get vlan_database.vlan_summary.lan3_tag)
vlan_lan3_priority=$(uci -q get vlan_database.vlan_summary.lan3_priority)
vlan_lan4_vid=$(uci -q get vlan_database.vlan_summary.lan4_vid)
vlan_lan4_tagged=$(uci -q get vlan_database.vlan_summary.lan4_tag)
vlan_lan4_priority=$(uci -q get vlan_database.vlan_summary.lan4_priority)
need_reload=$(uci -q get vlan_database.vlan_summary.need_reload)


#using openwrt method to reload new setting, which will generate the interface with vlan id
if [ $need_reload -eq 1 ]; then
	reload_config
	uci -q set vlan_database.vlan_summary.need_reload='0'
	uci commit
fi

#using vconfig to set the priority, which use ioctl in busybox
#set_flag with priority is not supported by mtk soc ioctl, using set_eggress_map to do
#reload_config no restart interface with tag/untagged changed
if [ $vlan_status -eq 1 ]; then	
	ifconfig eth1 down
	sleep 2
	ifconfig eth1 up
	sleep 2

	#manual mode
	if [ $vlan_wan_vid -ne 0 ] && [ $vlan_wan_priority -ge 0 ] && [ $vlan_wan_priority -le 7 ] ; then
		echo "dut add the priority on wan" > /dev/console	
		#vconfig set_flag eth1.$vlan_wan_vid 1 $vlan_wan_priority > /dev/null 2>&1
		vconfig set_egress_map eth1.$vlan_wan_vid 0 $vlan_wan_priority
		vconfig set_egress_map eth1.$vlan_wan_vid 1 $vlan_wan_priority
		vconfig set_egress_map eth1.$vlan_wan_vid 2 $vlan_wan_priority
		vconfig set_egress_map eth1.$vlan_wan_vid 3 $vlan_wan_priority
		vconfig set_egress_map eth1.$vlan_wan_vid 4 $vlan_wan_priority
		vconfig set_egress_map eth1.$vlan_wan_vid 5 $vlan_wan_priority
		vconfig set_egress_map eth1.$vlan_wan_vid 6 $vlan_wan_priority
		vconfig set_egress_map eth1.$vlan_wan_vid 7 $vlan_wan_priority
	fi

	if [ $vlan_lan2_vid -ne 0 ] && [ $vlan_lan2_priority -ge 0 ] && [ $vlan_lan2_priority -le 7 ] ; then
		echo "dut add the priority on lan2" > /dev/console

		#method 3, mtk command
		switch reg w 2140 171111
		switch reg w 2104 ${vlan_lan2_priority}ff0803
	else
		switch reg w 2140 234567
		switch reg w 2104 ff0003
	fi

	if [ $vlan_lan3_vid -ne 0 ] && [ $vlan_lan3_priority -ge 0 ] && [ $vlan_lan3_priority -le 7 ] ; then		
		echo "dut add the priority on lan3" > /dev/console
		#method 1, mtk not support
		#vconfig set_flag eth1.$vlan_lan3_vid 1 $vlan_lan3_priority > /dev/null 2>&1
		
		#method 2, the packert is not go to kernel
		#vconfig set_egress_map eth1.$vlan_lan3_vid 0 $vlan_lan3_priority
		#vconfig set_egress_map eth1.$vlan_lan3_vid 1 $vlan_lan3_priority
		#vconfig set_egress_map eth1.$vlan_lan3_vid 2 $vlan_lan3_priority
		#vconfig set_egress_map eth1.$vlan_lan3_vid 3 $vlan_lan3_priority
		#vconfig set_egress_map eth1.$vlan_lan3_vid 4 $vlan_lan3_priority
		#vconfig set_egress_map eth1.$vlan_lan3_vid 5 $vlan_lan3_priority
		#vconfig set_egress_map eth1.$vlan_lan3_vid 6 $vlan_lan3_priority
		#vconfig set_egress_map eth1.$vlan_lan3_vid 7 $vlan_lan3_priority

		#method 3, mtk command
		switch reg w 2240 171111
		switch reg w 2204 ${vlan_lan3_priority}ff0803
	else
		switch reg w 2240 234567
		switch reg w 2204 ff0003
	fi

	if [ $vlan_lan4_vid -ne 0 ] && [ $vlan_lan4_priority -ge 0 ] && [ $vlan_lan4_priority -le 7 ] ; then		
		echo "dut add the priority on lan4" > /dev/console
		#method 1, mtk not support
		#vconfig set_flag eth1.$vlan_lan4_vid 1 $vlan_lan4_priority > /dev/null 2>&1

		#method 2, the packert is not go to kernel
		#vconfig set_egress_map eth1.$vlan_lan4_vid 0 $vlan_lan4_priority
		#vconfig set_egress_map eth1.$vlan_lan4_vid 1 $vlan_lan4_priority
		#vconfig set_egress_map eth1.$vlan_lan4_vid 2 $vlan_lan4_priority
		#vconfig set_egress_map eth1.$vlan_lan4_vid 3 $vlan_lan4_priority
		#vconfig set_egress_map eth1.$vlan_lan4_vid 4 $vlan_lan4_priority
		#vconfig set_egress_map eth1.$vlan_lan4_vid 5 $vlan_lan4_priority
		#vconfig set_egress_map eth1.$vlan_lan4_vid 6 $vlan_lan4_priority
		#vconfig set_egress_map eth1.$vlan_lan4_vid 7 $vlan_lan4_priority
		
		#method 3, mtk command
		switch reg w 2340 171111
		switch reg w 2304 ${vlan_lan4_priority}ff0803
	else
		switch reg w 2340 234567
		switch reg w 2304 ff0003
	fi

	#openwrt do not reload the firewall, force dut to reload the firewall
	#dut need sleep to restart the firewall
	sleep 5
	/etc/init.d/firewall reload
else
	switch reg w 2140 234567
	switch reg w 2104 ff0003

	switch reg w 2240 234567
	switch reg w 2204 ff0003

	switch reg w 2340 234567
	switch reg w 2304 ff0003
fi

# LAN 2/3/4 restart, ref: service_lan_restart.sh
if [ $bootup_flag -eq 0 ]; then
	#switch phy cl22 w 0 0 0x1240
	switch phy cl22 w 1 0 0x1240
	switch phy cl22 w 2 0 0x1240
	switch phy cl22 w 3 0 0x1240
	sleep 2
	#mtkwifi.sh restart
	/etc/init.d/samba restart
	/etc/init.d/dnsmasq restart
fi
