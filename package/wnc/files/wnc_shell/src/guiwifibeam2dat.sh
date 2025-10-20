#!/bin/sh -e
#
#
# WNC_Gary: update WiFi dat from luci configure
#

country_region=`uci get wireless.radio0.region`

if [ "$country_region" = "AH" ] || [ "$country_region" = "CN" ]; then
    /sbin/transmit_region.sh
fi

bf_on=`uci get wireless.beamforming.enabled`
mimo_on=`uci get wireless.beamforming.mimo`


if [ "$bf_on" = "on" ] || [ "$bf_on" = "" ]; then   
	#/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set ETxBfEnCond 1
    #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set BFBACKOFFenable 1
	
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set ETxBfEnCond 1
    #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set BFBACKOFFenable 1
    if [ "$mimo_on" = "on" ]; then
	   #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MUTxRxEnable 1
       #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MuMimoDlEnable 1	
       #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MuMimoUlEnable 1
	   
       /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MUTxRxEnable 1
       /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MuMimoDlEnable 1	
       /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MuMimoUlEnable 1	
    else
       #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MUTxRxEnable 0
       #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MuMimoDlEnable 0
       #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MuMimoUlEnable 0
	   
       /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MUTxRxEnable 0
       /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MuMimoDlEnable 0
       /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MuMimoUlEnable 0
    fi
else
	#/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set ETxBfEnCond 0
    #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set BFBACKOFFenable 0
	
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set ETxBfEnCond 0
    #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set BFBACKOFFenable 0



    #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MUTxRxEnable 0
    #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MuMimoDlEnable 0
    #/usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set MuMimoUlEnable 0
	
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MUTxRxEnable 0
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MuMimoDlEnable 0
    /usr/bin/wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set MuMimoUlEnable 0
fi
