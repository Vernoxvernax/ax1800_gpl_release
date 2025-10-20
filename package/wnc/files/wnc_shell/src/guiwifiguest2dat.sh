#!/bin/sh -e
#
#
# WNC_Gary: update WiFi dat from luci configure
#

guest_on=`uci get wireless.guest.enable`
guest_2g_on=`uci get wireless.guest.enable2g`
guest_5g_on=`uci get wireless.guest.enable5g`
password=`uci get wireless.guest.password`

if [ "$guest_on" = "on" ]; then
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_access_on 1
else
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_access_on 0
fi
if [ "$guest_2g_on" = "on" ]; then
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_network_on 1
else
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_network_on 0
fi
if [ "$guest_5g_on" = "on" ]; then
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set Guest_network_on 1
else
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set Guest_network_on 0
fi
if [ "$password" = "" ]; then
    pwd=$(cat /dev/urandom 2> /dev/null | tr -dc 'a-zA-Z0-9=%*' 2> /dev/null | head -c 8)
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_password "$pwd"
else
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set Guest_password "$password"
fi
