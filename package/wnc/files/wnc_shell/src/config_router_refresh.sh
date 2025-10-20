#!/bin/sh

refresh=`uci get router.refresh.enabled`
new_file=/rom/etc/config/router
model_sku=""
txpower=`uci get -q wireless.transmit_power.level`

if [ "$refresh" = "yes" ]; then
	fw_version=`grep "fw_version" $new_file |cut -d "'" -f 2`
	fw_build=`grep "fw_build" $new_file |cut -d "'" -f 2`
	fw_date=`grep "fw_date" $new_file |cut -d "'" -f 2`
	model=`grep "model" $new_file | cut -d "'" -f 2`
	wan6_proto=$(uci get network.wan6.proto)
	lan_ra=$(uci get dhcp.lan.ra)
	lan_ndp=$(uci get dhcp.lan.ndp)
	lan_dhcpv6=$(uci get dhcp.lan.dhcpv6)
	guest_ra=$(uci get dhcp.guest.ra)
	guest_ndp=$(uci get dhcp.guest.ndp)
	guest_dhcpv6=$(uci get dhcp.guest.dhcpv6)
	wan6_ra=$(uci get dhcp.wan6.ra)
	wan6_ndp=$(uci get dhcp.wan6.ndp)
	wan6_dhcpv6=$(uci get dhcp.wan6.dhcpv6)

	if [ -n "$fw_version" ]; then
		uci set router.firmware.fw_version="$fw_version"
	fi

	if [ -n "$fw_build" ]; then
		uci set router.firmware.fw_build="$fw_build"
	fi

	if [ -n "$fw_date" ]; then
		uci set router.firmware.fw_date="$fw_date"
	fi

	if [ -n "$model" ]; then
		uci set router.info.model="$model"
	fi

	uci set router.refresh.enabled="no"
    if [ -z "$txpower" ]; then
		uci set wireless.transmit_power=wifi-iface
		uci set wireless.transmit_power.level="0"
	fi

	if [ $wan6_proto != "dhcpv6" ]; then
		uci set network.wan6.proto="dhcpv6"
	fi

	if [ $lan_ra != "relay" ]; then
		uci set dhcp.lan.ra="relay"
	fi

	if [ $lan_ndp != "relay" ]; then
		uci set dhcp.lan.ndp="relay"
	fi

	if [ $lan_dhcpv6 != "relay" ]; then
		uci set dhcp.lan.dhcpv6="relay"
	fi

	if [ $guest_ra != "relay" ]; then
		uci set dhcp.guest.ra="relay"
	fi

	if [ $guest_ndp != "relay" ]; then
		uci set dhcp.guest.ndp="relay"
	fi

	if [ $guest_dhcpv6 != "relay" ]; then
		uci set dhcp.guest.dhcpv6="relay"
	fi

	if [ $wan6_ra != "relay" ]; then
		uci set dhcp.wan6.ra="relay"
	fi

	if [ $wan6_ndp != "relay" ]; then
		uci set dhcp.wan6.ndp="relay"
	fi

	if [ $wan6_dhcpv6 != "relay" ]; then
		uci set dhcp.wan6.dhcpv6="relay"
	fi

	rm -rf /www
    cp -rf /rom/www/ /
	
	modelNumber=`cat /tmp/devinfo.txt | grep modelNumber | cut -d "=" -f2-`
	if [ "$modelNumber" != "" ]; then
        uci set router.info.modelNumber="$modelNumber"
		if [ "$modelNumber" = "AX1800" ]; then
			uci set router.info.name="Magenta"
			uci set router.info.model="5G Box Outdoor - inside"
			uci set router.info.url="https://www.magenta.at"
			#DHCP client host name option for wan
			uci set network.wan.hostname='telekom.ip'
			#DHCP server domain name option for lan
			uci set dhcp.lan_dns.domain='home'
			#DHCP server domain name for local dns and mDNS
			uci set dhcp.@domain[0].name='home'
			uci set dhcp.@domain[1].name='home.local'
			uci set easycwmp.@acs[0].periodic_interval='3600'
			model_sku=""
		elif [ "$modelNumber" = "AX1800_PL" ]; then
			uci set router.info.name="T-Mobile"
			uci set router.info.model="T-Mobile 5G Box IDU"
			uci set router.info.url="https://www.t-mobile.pl"
			#DHCP client host name option for wan
			uci set network.wan.hostname='T-Mobile'
			#DHCP server domain name option for lan
			uci set dhcp.lan_dns.domain='T-Mobile'
			#DHCP server domain name for local dns and mDNS
			uci set dhcp.@domain[0].name='T-Mobile'
			uci set dhcp.@domain[1].name='T-Mobile.local'
			uci set easycwmp.@acs[0].periodic_interval='3600'
			model_sku="_PL"
		elif [ "$modelNumber" = "AX1800_DE" ]; then
			uci set router.info.name="T-Mobile"
			uci set router.info.model="Telekom Box 5G Pro"
			uci set router.info.url="https://www.t-mobile.de"
			#DHCP client host name option for wan
			uci set network.wan.hostname='T-Mobile'
			#DHCP server domain name option for lan
			uci set dhcp.lan_dns.domain='T-Mobile'
			#DHCP server domain name for local dns and mDNS
			uci set dhcp.@domain[0].name='T-Mobile'
			uci set dhcp.@domain[1].name='T-Mobile.local'
			uci set easycwmp.@acs[0].periodic_interval='3600'
			model_sku="_DE"
		elif [ "$modelNumber" = "AX1800_NL" ]; then
			uci set router.info.name="AF55"
			uci set router.info.model="AF55 Outdoor - Inside"
			uci set router.info.url="" # https://www.t-mobile.nl
			model_sku="_NL"
		else
			uci set router.info.name="Generic"
			uci set router.info.model="AX1800"
			uci set user.info.superuser="1"
			#DHCP client host name option for wan
			uci set network.wan.hostname='Generic'
			#DHCP server domain name option for lan
			uci set dhcp.lan_dns.domain='Generic'
			#DHCP server domain name for local dns and mDNS
			uci set dhcp.@domain[0].name='Generic'
			uci set dhcp.@domain[1].name='Generic.local'
			cp -rf /www/generic_css/* /www/css/
			model_sku=""
		fi
	fi

	pwd=$(cat /dev/urandom 2> /dev/null | tr -dc 'a-zA-Z0-9=%*' 2> /dev/null | head -c 8)
	uci set wireless.guest.password="$pwd"
	/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_password "$pwd"

	## WPS factory settings
	manufacturer=$(uci -q get router.info.name)
	wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscManufacturer "$manufacturer"
	wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscManufacturer "$manufacturer"

	model_number=$(uci -q get router.info.modelNumber)
	if [ ! -z "$model_number" ]; then
		wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscModelNumber "$model_number"
		wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscModelNumber "$model_number"
	fi

	model_name=$(uci -q get router.info.model)
	if [ ! -z "$model_name" ]; then
		wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscModelName "$model_name"
		wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscModelName "$model_name"
		wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscDeviceName "$model_name"
		wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscDeviceName "$model_name"
	fi
	
	## update vlan_database config for MPDN mode
	checking=`cat /etc/config/vlan_database | grep 'vlan_summary' | wc -l`
	if [ "$checking" == "0" ]; then
		uci rename vlan_database.summary=vlan_summary
		uci set vlan_database.vlan_summary=vlan_summary
		uci set vlan_database.mpdn_summary=mpdn_summary
		uci set vlan_database.mpdn_summary.wan_vid=0
		uci set vlan_database.mpdn_summary.wantv_vid=0
	fi

	force=`uci set dhcp.guest.force`
	if [ "$force" != "1" ]; then
		uci set dhcp.guest.force='1'
	fi
	force=`uci set dhcp.lan.force`
	if [ "$force" != "1" ]; then
		uci set dhcp.lan.force='1'
	fi

	uci commit
	rm /etc/config/easycmp /etc/config/xmpp
	cp -af "/rom/etc/config/easycwmp$model_sku" /etc/config/easycwmp
	cp -af "/rom/etc/config/xmpp$model_sku" /etc/config/xmpp
	cp -f /rom/etc/shadow /etc/shadow
fi


