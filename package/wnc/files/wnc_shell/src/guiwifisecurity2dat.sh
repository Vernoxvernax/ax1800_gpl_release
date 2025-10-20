#!/bin/sh -e
#
#
# WNC_Gary: update WiFi dat from luci configure
#

auth_2g=`uci get wireless.2g.auth`
auth_5g=`uci get wireless.5g.auth`
key_2g=`uci get wireless.2g.key`
key_5g=`uci get wireless.5g.key`
radius_2g=`uci get wireless.2g.radius`
radius_5g=`uci get wireless.5g.radius`
port_2g=`uci get wireless.2g.port`
port_5g=`uci get wireless.5g.port`
radiuskey_2g=`uci get wireless.2g.radiuskey`
radiuskey_5g=`uci get wireless.5g.radiuskey`


wificonf use /etc/wireless/mediatek/mt7915.dbdc.b0.dat
if [ "$auth_2g" = "disabled" ]; then
    wificonf set AuthMode "OPEN;OPEN"
    wificonf set EncrypType "NONE;NONE"
    wificonf set RekeyMethod "DISABLE;DISABLE"
    wificonf set idle_timeout_interval 0
    wificonf set PMFMFPR 0
    wificonf set RADIUS_Server "0.0.0.0;0"
fi
if [ "$auth_2g" = "wpa2_personal" ]; then
    wificonf set AuthMode "WPA2PSK;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set RekeyMethod "TIME:DISABLE"
    wificonf set WPAPSK1 "$key_2g"
fi
if [ "$auth_2g" = "wpa3_personal" ]; then
    wificonf set AuthMode "WPA3PSK;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set PMFMFPR 1
    wificonf set WPAPSK1 "$key_2g"
fi
if [ "$auth_2g" = "wpa2_wpa3_personal" ]; then
    wificonf set AuthMode "WPA2PSKWPA3PSK;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set PMFMFPR 0
    wificonf set WPAPSK1 "$key_2g"
fi
if [ "$auth_2g" = "wpa2_enterprise" ]; then
    wificonf set AuthMode "WPA2;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set RADIUS_Key1 "$radiuskey_2g"
    wificonf set RADIUS_Server "$radius_2g;0"
    wificonf set RADIUS_Port 0 "$port_2g"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set idle_timeout_interval 0
    wificonf set PMFMFPC 1
    wificonf set PMFMFPR 0
fi
if [ "$auth_2g" = "wpa3_enterprise" ]; then
    wificonf set AuthMode "WPA3-192;OPEN"
    wificonf set EncrypType "GCMP256;NONE"
    wificonf set RADIUS_Key1 "$radiuskey_2g"
    wificonf set RADIUS_Server "$radius_2g;0"
    wificonf set RADIUS_Port 0 "$port_2g"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set idle_timeout_interval 0
    wificonf set PMFMFPC 1
    wificonf set PMFMFPR 1
fi

wificonf use /etc/wireless/mediatek/mt7915.dbdc.b1.dat
if [ "$auth_5g" = "disabled" ]; then
    wificonf set AuthMode "OPEN;OPEN"
    wificonf set EncrypType "NONE;NONE"
    wificonf set RekeyMethod "DISABLE;DISABLE"
    wificonf set idle_timeout_interval 0
    wificonf set PMFMFPR 0
    wificonf set RADIUS_Server "0.0.0.0;0"
fi
if [ "$auth_5g" = "wpa2_personal" ]; then
    wificonf set AuthMode "WPA2PSK;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set PMFMFPR 0
    wificonf set WPAPSK1 "$key_5g"
fi
if [ "$auth_5g" = "wpa3_personal" ]; then
    wificonf set AuthMode "WPA3PSK;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set PMFMFPR 1
    wificonf set WPAPSK1 "$key_5g"
fi
if [ "$auth_5g" = "wpa2_wpa3_personal" ]; then
    wificonf set AuthMode "WPA2PSKWPA3PSK;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set PMFMFPR 0
    wificonf set WPAPSK1 "$key_5g"
fi
if [ "$auth_5g" = "wpa2_enterprise" ]; then
    wificonf set AuthMode "WPA2;OPEN"
    wificonf set EncrypType "AES;NONE"
    wificonf set idle_timeout_interval 0
    wificonf set RADIUS_Key1 "$radiuskey_5g"
    wificonf set RADIUS_Server "$radius_5g;0"
    wificonf set RADIUS_Port 0 "$port_5g"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set PMFMFPC 1
    wificonf set PMFMFPR 0
fi
if [ "$auth_5g" = "wpa3_enterprise" ]; then
    wificonf set AuthMode "WPA3-192;OPEN"
    wificonf set EncrypType "GCMP256;NONE"
    wificonf set idle_timeout_interval 0
    wificonf set RADIUS_Key1 "$radiuskey_5g"
    wificonf set RADIUS_Server "$radius_5g;0"
    wificonf set RADIUS_Port 0 "$port_5g"
    wificonf set RekeyMethod "TIME;DISABLE"
    wificonf set PMFMFPC 1
    wificonf set PMFMFPR 1
fi
