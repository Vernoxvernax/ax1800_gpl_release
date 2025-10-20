#!/bin/sh
#
#
# WNC_Gary: update WiFi dat from devinfo
#

updated=`wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat get UpdatefromDevinfo`
DEVINFO_FILE="/tmp/devinfo.txt"
model_sku=""

if [ "$updated" = "0" ]; then
    ssid_2g=`cat /tmp/devinfo.txt | grep default_ssid | cut -d "=" -f 2`_24GHz
    ssid_5g=`cat /tmp/devinfo.txt | grep default_ssid | cut -d "=" -f 2`
    password=`cat /tmp/devinfo.txt | grep default_passphrase | cut -d "=" -f 2`
    region=`cat /tmp/devinfo.txt | grep cert_region | cut -d "=" -f 2`
    ssid_guest_2g="$ssid_2g"-guest
    ssid_guest_5g="$ssid_5g"-guest
    webpassword=`cat /tmp/devinfo.txt | grep webpassword | cut -d "=" -f 2`

    mac_2g=`cat /tmp/devinfo.txt | grep wifi_2g_mac_addr | cut -d "=" -f 2`
    mac_5g=`cat /tmp/devinfo.txt | grep wifi_5g_mac_addr | cut -d "=" -f 2`
	
	modelNumber=`cat /tmp/devinfo.txt | grep modelNumber | cut -d "=" -f 2`
	if [ "$modelNumber" != "" ]; then
        uci set router.info.modelNumber="$modelNumber"
		if [ "$modelNumber" = "AX1800" ]; then
			uci set router.info.name="Magenta"
			uci set router.info.model="5G Box Outdoor - inside"
			uci set router.info.url="https://www.magenta.at"
			model_sku=""
			#DHCP client host name option for wan
			uci set network.wan.hostname='telekom.ip'
			#DHCP server domain name option for lan
			uci set dhcp.lan_dns.domain='home'
			#DHCP server domain name for local dns and mDNS
			uci set dhcp.@domain[0].name='home'
			uci set dhcp.@domain[1].name='home.local'
            uci set easycwmp.@acs[0].periodic_interval='3600'
		elif [ "$modelNumber" = "AX1800_PL" ]; then
			uci set router.info.name="T-Mobile"
			uci set router.info.model="T-Mobile 5G Box IDU"
			uci set router.info.url="https://www.t-mobile.pl"
			ssid_2g="T-Mobile_5G_HomeOffice_2.4GHz"
			ssid_5g="T-Mobile_5G_HomeOffice_5GHz"
			ssid_guest_2g="T-Mobile_2.4GHz-guest"
			ssid_guest_5g="T-Mobile_5GHz-guest"
			uci set router.info.language='pl'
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
			ssid_2g="Telekom_Box_5G_Pro_2.4GHz"
			ssid_5g="Telekom_Box_5G_Pro_5GHz"
			ssid_guest_2g="Telekom_2.4GHz-guest"
			ssid_guest_5g="Telekom_5GHz-guest"
			uci set router.info.language='de'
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
			#ssid_2g="AF55_HomeOffice_2.4GHz"
			#ssid_5g="AF55_HomeOffice_5GHz"
			ssid_guest_2g="2.4GHz-guest"
			ssid_guest_5g="5GHz-guest"
			uci set router.info.language='nl'
			model_sku="_NL"
		elif [ "$modelNumber" = "AX1800_A1" ]; then
			uci set router.info.name="WNC"
			uci set router.info.model="WNC Wi-Fi Router"
			uci set router.info.url="https://www.wnc.com.tw"
			ssid_2g="WNC_5G_HomeOffice_2.4GHz"
			ssid_5g="WNC_5G_HomeOffice_5GHz"
			ssid_guest_2g="WNC_2.4GHz-guest"
			ssid_guest_5g="WNC_5GHz-guest"
			uci set router.info.language='de'
			#DHCP client host name option for wan
			uci set network.wan.hostname='WNC'
			#DHCP server domain name option for lan
			uci set dhcp.lan_dns.domain='WNC'
			#DHCP server domain name for local dns and mDNS
			uci set dhcp.@domain[0].name='WNC'
			uci set dhcp.@domain[1].name='WNC.local'
			model_sku="_A1"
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
	       	rm /etc/config/easycmp /etc/config/xmpp
		cp -af "/rom/etc/config/easycwmp$model_sku" /etc/config/easycwmp
		cp -af "/rom/etc/config/xmpp$model_sku" /etc/config/xmpp

    fi
	
    if [ "$mac_2g" != "" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MacAddress "$mac_2g"
    fi

    if [ "$mac_5g" != "" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MacAddress "$mac_5g"
    fi

    if [ "$ssid_2g" = "_24GHz" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SSID1 AX1800_24GHz
    else
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SSID1 "$ssid_2g"
    fi

    if [ "$ssid_5g" = "" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SSID1 AX1800
        uci set storage.ftp.server_name='AX1800'
    else
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SSID1 "$ssid_5g"
		if [ "$modelNumber" = "AX1800_PL" ]; then
            uci set storage.ftp.server_name="T-Mobile_FTP"
		elif [ "$modelNumber" = "AX1800_DE" ]; then
            uci set storage.ftp.server_name="T-Mobile_FTP"
		elif [ "$modelNumber" = "AX1800_NL" ]; then
        	uci set storage.ftp.server_name="AF55_Inside_FTP"
        elif [ "$modelNumber" = "AX1800_A1" ]; then
            uci set storage.ftp.server_name="WNC_FTP"
        else
            uci set storage.ftp.server_name="$ssid_5g"
		fi
    fi

    if [ "$ssid_guest_2g" = "" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SSID2 AX1800-guest
    else
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SSID2 "$ssid_guest_2g"
    fi
    if [ "$ssid_guest_2g" = "-guest" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SSID2 AX1800_5GHz-guest
    else
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SSID2 "$ssid_guest_5g"
    fi

	pwd=$(cat /dev/urandom 2> /dev/null | tr -dc 'a-zA-Z0-9=%*' 2> /dev/null | head -c 8)
	uci set wireless.guest.password="$pwd"
	wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_password "$pwd"

    if [ "$password" = "" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WPAPSK1 12345678
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WPAPSK1 12345678
    else
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WPAPSK1 "$password"
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WPAPSK1 "$password"
    fi
    if [ "$wps_pin" = "" ]; then
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscVendorPinCode 12345670
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscVendorPinCode 12345670
    else
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscVendorPinCode "$wps_pin"
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscVendorPinCode "$wps_pin"
    fi
#    if [ "$region" = "US" ] || [ "$region" = "CA" ]; then
#       wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 0
#       wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
#    fi

#    if [ "$region" = "EU" ] || [ "$region" = "UK" ] || [ "$region" = "ME" ]; then
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set EDCCAEnable 1
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 6
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set EDCCAEnable 1
#    fi

#    if [ "$region" = "JP" ]; then
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 6
#    fi

#    if [ "$region" = "AH" ]; then
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 6
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 2
#        uci set wireless.mpt.trasmit_region='12'
#        cp -f /etc/wireless/mediatek/MPT/7622_BF_CE.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
#        cp -f /etc/wireless/mediatek/MPT/7622_CE.dat /etc/wireless/mediatek/mt7615e-sku.dat
#    fi

#    if [ "$region" = "CN" ]; then
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
#        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 4
#       uci set wireless.mpt.trasmit_region='1'
#       cp -f /etc/wireless/mediatek/MPT/7622_BF_CN.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
#        cp -f /etc/wireless/mediatek/MPT/7622_CN.dat /etc/wireless/mediatek/mt7615e-sku.dat
#    fi


   # wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryCode "$region"
   # wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryCode "$region"

    ## WPS factory settings
    if [ -f $DEVINFO_FILE ]; then
        #router_pin=`cat ${DEVINFO_FILE} | grep wps_device_pin | cut -d"=" -f 2`
        #if [ ! -z "$router_pin" ]; then
        #    #router PIN code
        #    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscVendorPinCode $router_pin
        #    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscVendorPinCode $router_pin
        #fi

        uuid_str=`cat $DEVINFO_FILE | grep uuid_key | cut -d "=" -f 2`
        uuid_hex=`echo $uuid_str | awk -F'-' '{print $1$2$3$4$5}'`
        if [ ! -z "$uuid_str" ]; then
            wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WSC_UUID_Str1 $uuid_str
            wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WSC_UUID_E1 $uuid_hex
            wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WSC_UUID_Str1 $uuid_str
            wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WSC_UUID_E1 $uuid_hex
        fi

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

        serial_number=`cat $DEVINFO_FILE | grep serial_number | cut -d "=" -f 2`
        if [ ! -z "$serial_number" ]; then
            wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscSerialNumber "$serial_number"
            wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscSerialNumber "$serial_number"
        fi
    fi

    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set UpdatefromDevinfo 1
     /sbin/dat2gui.sh

    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WSC_UUID_Str1 "$uuid_str"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WSC_UUID_E1 "$uuid_hex"
    #wifi dbdc mode 5g wps should set WSC_UUID_Str3/WSC_UUID_E3
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WSC_UUID_Str3 "$uuid_str"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WSC_UUID_E3 "$uuid_hex"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WSC_UUID_Str1 "$uuid_str"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WSC_UUID_E1 "$uuid_hex"

    #1. create private key
    openssl genrsa -out private.key 2048
    #2. use private key to generate Certificate Signing Request(CSR)
    openssl req -new -key private.key -out server.csr -subj "/C=US/ST=LA/O={$ssid_2g}"
    #3. create SSL Certificate(CRT)
    openssl x509 -req -days 365 -in server.csr -signkey private.key -out server.crt
    #4. merge private key and CRT to PEM
    cat private.key server.crt > server.pem
    #5. move all of files to /etc/lighttpd/ssl
    mv private.key server.csr server.crt server.pem /etc/lighttpd/ssl

    #back up the init config for wan change
    cp -rf /etc/config/network /etc/config/network_init_backup

    #web gui password
    guipwd=$(echo -n "$webpassword" | base64)

    if [ "$guipwd" = "" ]; then
        pwdadmin=$(echo -n admin | base64)
            uci set user.@login[0].password="$pwdadmin"
        else
        uci set user.@login[0].password="$guipwd"
        fi
    # set 'no' by set_device_language event
    #uci set router.info.default=no

    #samba netbios name for Windows os
    domain_name=$(uci -q get dhcp.lan_dns.domain)
    uci set samba.@samba[0].name=$domain_name
    uci set samba.@samba[0].description=AX1800
    uci commit
fi
