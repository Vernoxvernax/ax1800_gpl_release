#!/bin/sh
#
#
# WNC_Gary: update WiFi dat from luci configure
#

autochannel_2g=`uci get wireless.radio0.autochannelselect`
autochannel_5g=`uci get wireless.radio1.autochannelselect`
channel_2g=`uci get wireless.radio0.channel`
channel_5g=`uci get wireless.radio1.channel`
wirelessmode_2g=`uci get wireless.radio0.wirelessmode`
wirelessmode_5g=`uci get wireless.radio1.wirelessmode`
region_2g=`uci get wireless.radio0.region`
region_5g=`uci get wireless.radio1.region`
ht_bw_2g=`uci get wireless.radio0.ht_bw`
ht_bw_5g=`uci get wireless.radio1.ht_bw`
vht_bw_2g=`uci get wireless.radio0.vht_bw`
vht_bw_5g=`uci get wireless.radio1.vht_bw`

ssid_2g=`uci get wireless.2g.ssid`
ssid_5g=`uci get wireless.5g.ssid`
disabled_2g=`uci get wireless.2g.disabled`
disabled_5g=`uci get wireless.5g.disabled`
hidden_2g=`uci get wireless.2g.hidden`
hidden_5g=`uci get wireless.5g.hidden`
auth_2g=`uci get wireless.2g.auth`
auth_5g=`uci get wireless.5g.auth`
key_2g=`uci get wireless.2g.key`
key_5g=`uci get wireless.5g.key`

`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set SSID1 12345`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSelect $autochannel_2g`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Channel $channel_2g`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WirelessMode $wirelessmode_2g`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set HT_BW "$ht_bw_2g;$ht_bw_2g"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set VHT_BW "$vht_bw_2g;$vht_bw_2g"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set HideSSID 0 $hidden_2g`
#if [ "$region_2g" = "US" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryCode US`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 0`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion CountryRegionABand 10`
#fi
if [ "$auth_2g" = "wpa2psk" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AuthMode WPA2PSK;OPEN`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set EncrypType AES;NONE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set RekeyMethod TIME;DISABLE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WPAPSK1 $key_2g`
fi
if [ "$auth_2g" = "wpa3psk" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AuthMode WPA3PSK;OPEN`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set EncrypType AES;NONE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set RekeyMethod TIME;DISABLE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WPAPSK1 $key_2g`
fi
if [ "$auth_2g" = "wpa2pskwpa3psk" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AuthMode WPA2PSKWPA3PSK;OPEN`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set EncrypType AES;NONE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set RekeyMethod TIME;DISABLE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set WPAPSK1 $key_2g`
fi

`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SSID1 $ssid_5g`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AutoChannelSelect $autochannel_5g`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set Channel $channel_5g`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WirelessMode $wirelessmode_5g`

`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HideSSID 0 $hidden_5g`
if [ "$ht_bw_5g" = "2" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HT_BW "1;1"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set VHT_BW "1;1"`
fi
if [ "$ht_bw_5g" = "1" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HT_BW "1;1"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set VHT_BW "0;0"`
fi
if [ "$ht_bw_5g" = "0" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set HT_BW "0;0"`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set VHT_BW "0;0"`
fi

#if [ "$region_5g" = "US" ]; then
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryCode US`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegion 0`
#`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegion CountryRegionABand 10`
#fi
if [ "$auth_5g" = "WPA2PSK" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AuthMode WPA2PSK;OPEN`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set EncrypType AES;NONE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set RekeyMethod TIME;DISABLE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WPAPSK1 $key_5g`
fi
if [ "$auth_5g" = "wpa3psk" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AuthMode WPA3PSK;OPEN`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set EncrypType AES;NONE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set RekeyMethod TIME;DISABLE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WPAPSK1 $key_5g`
fi
if [ "$auth_5g" = "wpa2pskwpa3psk" ]; then
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set AuthMode WPA2PSKWPA3PSK;OPEN`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set EncrypType AES;NONE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set RekeyMethod TIME;DISABLE`
`/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set WPAPSK1 $key_5g`
fi
