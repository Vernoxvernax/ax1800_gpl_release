#!/bin/sh
#
# update WiFi dat from luci configure
#

wps_en=`uci get wireless.wps.enabled`
wirelessmode_2g=`uci get wireless.radio0.wirelessmode`
wirelessmode_5g=`uci get wireless.radio1.wirelessmode`
hidden_2g=`uci get wireless.2g.hidden`
hidden_5g=`uci get wireless.5g.hidden`
wps_mode=`uci -q get wireless.wps.wscmode`
wps_pin=`uci -q get wireless.wps.wscpincode`

# $1 wifi dat:
#   2G: /etc/wireless/mediatek/mt7915.dbdc.b0.dat
#   5G: /etc/wireless/mediatek/mt7915.dbdc.b1.dat
# $2 wireless mode
#   not 99 :  not disabled
#   99     :  disabled
# $3 wifi hidden
#   on: broadcast
#  off: not broadcast
#
uci2dat()
{
    wificonf use $1
    if [ "$2" != "99" ] && [ "$3" = "on" ]; then
        /usr/bin/wificonf set WscConfMode "4;0"
        if [ ! -z "$wps_mode" ]; then
            /usr/bin/wificonf set WscMode $wps_mode
        fi
        if [ ! -z "$wps_pin" ]; then
            /usr/bin/wificonf set WscPinCode $wps_pin
        fi
    else
        /usr/bin/wificonf set WscConfMode "0;0"
    fi
}

#WPS configuration
if [ "$wps_en" = "on" ]; then
    uci2dat "/etc/wireless/mediatek/mt7915.dbdc.b0.dat" $wirelessmode_2g $hidden_2g
    uci2dat "/etc/wireless/mediatek/mt7915.dbdc.b1.dat" $wirelessmode_5g $hidden_5g
else
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscConfMode "0;0"
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscConfMode "0;0"
fi

