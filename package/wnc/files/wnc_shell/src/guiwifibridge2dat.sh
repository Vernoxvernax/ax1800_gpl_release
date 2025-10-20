#!/bin/sh
#
# update WiFi dat from luci configure
#

wbridge_proto=`uci get -q network_database.current_protocol.protocol`
wbridge_ssid=`uci get -q network_database.wireless_bridge.ssid`
wbridge_band=`uci get -q network_database.wireless_bridge.band`
wbridge_secu_mode=`uci get -q network_database.wireless_bridge.security_mode`
wbridge_key=`uci get -q network_database.wireless_bridge.wpa_psk`

# $1 wifi dat:
#   2G: /etc/wireless/mediatek/mt7915.dbdc.b0.dat
#   5G: /etc/wireless/mediatek/mt7915.dbdc.b1.dat
uci2dat()
{
    wificonf use $1
    wificonf set ApCliEnable 1
    if [ ! -z "$wbridge_ssid" ]; then
        wificonf set ApCliSsid "$wbridge_ssid"
    fi
    if [ ! -z "$wbridge_secu_mode" ]; then
        wificonf set ApCliAuthMode $wbridge_secu_mode
    fi
    if [ "$wbridge_secu_mode" = "OPEN" ]; then
        wificonf set ApCliEncrypType NONE
    else
        wificonf set ApCliEncrypType AES
    fi
    if [ ! -z "$wbridge_key" ]; then
        wificonf set ApCliWPAPSK "$wbridge_key"
    fi
}

#Wifi bridge configuration
if [ "$wbridge_proto" = "wbridge" ]; then
    if [ "$wbridge_band" = "0" ]; then
        uci2dat "/etc/wireless/mediatek/mt7915.dbdc.b0.dat"
        #set 5g ApCliEnable to disable
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set ApCliEnable 0
    elif [ "$wbridge_band" = "1" ]; then
        uci2dat "/etc/wireless/mediatek/mt7915.dbdc.b1.dat"
        #set 2g ApCliEnable to disable
        wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set ApCliEnable 0
    else
        echo "wifi bridge band selection($wbridge_band) error" > /dev/console
    fi
else
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set ApCliEnable 0
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set ApCliEnable 0
fi

