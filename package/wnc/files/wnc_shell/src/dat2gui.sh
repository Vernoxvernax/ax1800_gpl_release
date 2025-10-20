#!/bin/sh
#
#
# WNC_Gary: update CGI configure from Wi-Fi data
#

wificonf use /etc/wireless/mediatek/mt7915.dbdc.b0.dat
ssid_2g=`wificonf get SSID1`
ssid_guest_2g=`wificonf get SSID2`
wirelessmode_2g=`wificonf get WirelessMode`
ht_bw_2g=`wificonf get HT_BW 0`
hidden_2g=`wificonf get HideSSID 0`
autochannel_2g=`wificonf get AutoChannelSelect`
channel_2g=`wificonf get Channel`
countrycode_2g=`wificonf get CountryCode`
auth_2g=`wificonf get AuthMode 0`
key_2g=`wificonf get WPAPSK1`
radius_2g=`wificonf get RADIUS_Server 0`
port_2g=`wificonf get RADIUS_Port 0`
radiuskey_2g=`wificonf get RADIUS_Key1`
guest_on=`wificonf get Guest_access_on`

wificonf use /etc/wireless/mediatek/mt7915.dbdc.b1.dat
ssid_5g=`wificonf get SSID1`
ssid_guest_5g=`wificonf get SSID2`
wirelessmode_5g=`wificonf get WirelessMode`
ht_bw_5g=`wificonf get HT_BW 0`
vht_bw_5g=`wificonf get VHT_BW 0`
hidden_5g=`wificonf get HideSSID 0`
autochannel_5g=`wificonf get AutoChannelSelect`
channel_5g=`wificonf get Channel`
countrycode_5g=`wificonf get CountryCode`
auth_5g=`wificonf get AuthMode 0`
key_5g=`wificonf get WPAPSK1`
radius_5g=`wificonf get RADIUS_Server 0`
port_5g=`wificonf get RADIUS_Port 0`
radiuskey_5g=`wificonf get RADIUS_Key1`


if [ "$ssid_guest_2g" = "" ]; then
    uci set wireless.guest.ssid2g=AX1800-guest
else
    uci set wireless.guest.ssid2g=$ssid_guest_2g
fi
if [ "$ssid_guest_5g" = "" ]; then
    uci set wireless.guest.ssid5g=AX1800_5GHz-guest
else
    uci set wireless.guest.ssid5g=$ssid_guest_5g
fi



if [ "$guest_on" = "1" ]; then
    uci set wireless.guest.enable=on
else
    uci set wireless.guest.enable=off
fi


if [ "$ssid_2g" = "" ]; then
    uci set wireless.2g.ssid=defaultSSID
else
    uci set wireless.2g.ssid=$ssid_2g
fi
if [ "$wirelessmode_2g" = "" ]; then
    uci set wireless.radio0.wirelessmode=9
else
    uci set wireless.radio0.wirelessmode=$wirelessmode_2g
fi
if [ "$ht_bw_2g" = "" ]; then
    uci set wireless.radio0.ht_bw=1
else
    uci set wireless.radio0.ht_bw=$ht_bw_2g
fi
if [ "$hidden_2g" = "" ]; then
    uci set wireless.2g.hidden=on
else
    if [ "$hidden_2g" = "0" ]; then
	uci set wireless.2g.hidden=on
    else
        uci set wireless.2g.hidden=off
    fi
fi
if [ "$autochannel_2g" = "" ] || [ "$channel_2g" = "" ]; then
    uci set wireless.radio0.channel=0
else
    if [ "$autochannel_2g" = "3" ]; then
        uci set wireless.radio0.channel=0
    else
	uci set wireless.radio0.channel=$channel_2g
    fi
fi
if [ "$countrycode_2g" = "" ]; then
    uci set wireless.radio0.region=US
else
    uci set wireless.radio0.region=$countrycode_2g
fi
if [ "$auth_2g" = "" ]; then
    uci set wireless.2g.auth=disabled
else
    if [ "$auth_2g" = "WPA2PSK" ]; then
        uci set wireless.2g.auth=wpa2_personal
    fi
    if [ "$auth_2g" = "WPA3PSK" ]; then
        uci set wireless.2g.auth=wpa3_personal
    fi
    if [ "$auth_2g" = "WPA2" ]; then
        uci set wireless.2g.auth=wpa2_enterprise
    fi
    if [ "$auth_2g" = "WPA3" ]; then
        uci set wireless.2g.auth=wpa3_enterprise
    fi
    if [ "$auth_2g" = "WPA2PSKWPA3PSK" ]; then
        uci set wireless.2g.auth=wpa2_wpa3_personal
    fi
    if [ "$auth_2g" = "OPEN" ]; then
        uci set wireless.2g.auth=disabled
    fi
fi
if [ "$key_2g" = "" ]; then
    uci set wireless.2g.key=12345678
else
    uci set wireless.2g.key=$key_2g
fi
if [ "$radius_2g" = "" ] || [ "$radius_2g" = "0" ]; then
    uci set wireless.2g.radius=0.0.0.0
else
    uci set wireless.2g.radius=$radius_2g
fi
if [ "$port_2g" = "" ]; then
    uci set wireless.2g.port=1812
else
    uci set wireless.2g.port=$port_2g
fi
if [ "$radiuskey_2g" = "" ]; then
    uci set wireless.2g.radiuskey=1234
else
    uci set wireless.2g.radiuskey=$radiuskey_2g
fi


if [ "$ssid_5g" = "" ]; then
    uci set wireless.5g.ssid=defaultSSID
else
    uci set wireless.5g.ssid=$ssid_5g
fi
if [ "$wirelessmode_5g" = "" ]; then
    uci set wireless.radio1.wirelessmode=14
else
    uci set wireless.radio1.wirelessmode=$wirelessmode_5g
fi
if [ "$ht_bw_5g" = "" ]; then
    uci set wireless.radio1.ht_bw=1
else
    uci set wireless.radio1.ht_bw=$ht_bw_5g
fi
if [ "$vht_bw_5g" = "" ]; then
    uci set wireless.radio1.ht_bw=1
    uci set wireless.radio1.vht_bw=1
else
    if [ "$vht_bw_5g" = "1" -a "$ht_bw_5g" = "1" ]; then
        uci set wireless.radio1.ht_bw=1
        uci set wireless.radio1.vht_bw=$vht_bw_5g
    fi
    if [ "$vht_bw_5g" = "1" -a "$ht_bw_5g" = "0" ]; then
        uci set wireless.radio1.ht_bw=2
        uci set wireless.radio1.vht_bw=$vht_bw_5g
    fi
    if [ "$vht_bw_5g" = "0" -a "$ht_bw_5g" = "0" ]; then
        uci set wireless.radio1.ht_bw=0
        uci set wireless.radio1.vht_bw=$vht_bw_5g
    fi
fi
if [ "$hidden_5g" = "" ]; then
    uci set wireless.5g.hidden=on
else
    if [ "$hidden_5g" = "0" ]; then
        uci set wireless.5g.hidden=on
    else
        uci set wireless.5g.hidden=off
    fi
fi
if [ "$autochannel_5g" = "" ] || [ "$channel_5g" = "" ]; then
    uci set wireless.radio1.channel=0
else
    if [ "$autochannel_5g" = "3" ]; then
        uci set wireless.radio1.channel=0
    else
        uci set wireless.radio1.channel=$channel_5g
    fi
fi
if [ "$countrycode_5g" = "" ]; then
    uci set wireless.radio1.region=US
else
    uci set wireless.radio1.region=$countrycode_5g
fi
if [ "$auth_5g" = "" ]; then
    uci set wireless.5g.auth=disabled
else
    if [ "$auth_5g" = "WPA2PSK" ]; then
        uci set wireless.5g.auth=wpa2_personal
    fi
    if [ "$auth_5g" = "WPA3PSK" ]; then
        uci set wireless.5g.auth=wpa3_personal
    fi
    if [ "$auth_5g" = "WPA2" ]; then
        uci set wireless.5g.auth=wpa2_enterprise
    fi
    if [ "$auth_5g" = "WPA3" ]; then
        uci set wireless.5g.auth=wpa3_enterprise
    fi
    if [ "$auth_5g" = "WPA2PSKWPA3PSK" ]; then
        uci set wireless.5g.auth=wpa2_wpa3_personal
    fi
    if [ "$auth_5g" = "OPEN" ]; then
        uci set wireless.5g.auth=disabled
    fi
fi
if [ "$key_5g" = "" ]; then
    uci set wireless.5g.key=12345678
else
    uci set wireless.5g.key=$key_5g
fi
if [ "$radius_5g" = "" ] || [ "$radius_5g" = "0" ]; then
    uci set wireless.5g.radius=0.0.0.0
else
    uci set wireless.5g.radius=$radius_5g
fi
if [ "$port_5g" = "" ]; then
    uci set wireless.5g.port=1812
else
    uci set wireless.5g.port=$port_5g
fi
if [ "$radiuskey_5g" = "" ]; then
    uci set wireless.5g.radiuskey=1234
else
    uci set wireless.5g.radiuskey=$radiuskey_5g
fi


uci commit
