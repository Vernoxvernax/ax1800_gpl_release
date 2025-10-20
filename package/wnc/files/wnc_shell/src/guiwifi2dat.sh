#!/bin/sh
#
#
# WNC_Gary: update WiFi dat from luci configure
#

channel_2g=`uci get wireless.radio0.channel`
channel_5g=`uci get wireless.radio1.channel`
wirelessmode_2g=`uci get wireless.radio0.wirelessmode`
wirelessmode_5g=`uci get wireless.radio1.wirelessmode`
region_2g=`uci get wireless.radio0.region`
region_5g=`uci get wireless.radio1.region`
ht_bw_2g=`uci get wireless.radio0.ht_bw`
ht_bw_5g=`uci get wireless.radio1.ht_bw`

ssid_2g=`uci get wireless.2g.ssid`
ssid_5g=`uci get wireless.5g.ssid`
ssid_guest_2g=`uci get wireless.guest.ssid2g`
ssid_guest_5g=`uci get wireless.guest.ssid5g`
disabled_2g=`uci get wireless.2g.disabled`
disabled_5g=`uci get wireless.5g.disabled`
hidden_2g=`uci get wireless.2g.hidden`
hidden_5g=`uci get wireless.5g.hidden`

/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SSID1 "$ssid_2g"
/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SSID2 "$ssid_guest_2g"
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WirelessMode $wirelessmode_2g`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set HT_BW "$ht_bw_2g;$ht_bw_2g"`
if [ "$hidden_2g" = "off" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set HideSSID 0 1`
else
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set HideSSID 0 0`
fi
if [ "$channel_2g" = "0" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSelect 3`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Channel 6`
else
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSelect 0`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Channel $channel_2g`
fi
#if [ "$region_2g" = "US" ] || [ "$region_2g" = "CA" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryCode US`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 0`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegionABand 10`
#fi
#if [ "$region_2g" = "EU" ] || [ "$region_2g" = "UK" ] || [ "$region_2g" = "ME" ] || [ "$region_2g" = "AH" ] || [ "$region_2g" = "JP" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryCode EU`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegionABand 6`
#fi
#if [ "$region_2g" = "CN" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryCode CN`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegionABand 10`
#fi


/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SSID1 "$ssid_5g"
/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SSID2 "$ssid_guest_5g"
/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WirelessMode $wirelessmode_5g
if [ "$hidden_5g" = "off" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HideSSID 0 1`
else
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HideSSID 0 0`
fi
if [ "$channel_5g" = "0" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AutoChannelSelect 3`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set Channel 36`
else
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AutoChannelSelect 0`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set Channel $channel_5g`
fi
if [ "$ht_bw_5g" = "2" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HT_BW "1;1"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set VHT_BW "0;0"`
fi
if [ "$ht_bw_5g" = "1" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HT_BW "1;1"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set VHT_BW "1;1"`
fi
if [ "$ht_bw_5g" = "0" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HT_BW "0;0"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set VHT_BW "0;0"`
fi
#if [ "$region_5g" = "US" ] || [ "$region_5g" = "CA" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryCode US`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegion 0`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10`
#fi
#if [ "$region_5g" = "EU" ] || [ "$region_5g" = "UK" ] || [ "$region_5g" = "ME" ] || [ "$region_5g" = "AH" ] || [ "$region_5g" = "JP" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryCode EU`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegion 1`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 6`
#fi
#if [ "$region_5g" = "CN" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryCode CN`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegion 1`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10`
#fi
if [ "$hidden_5g" = "off" -a "$hidden_2g" = "off" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WscConfMode "0;0"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WscConfMode "0;0"`
fi
