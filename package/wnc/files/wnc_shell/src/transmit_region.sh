#!/bin/sh -e
#
#
# WNC_Gary: update WiFi dat from luci configure
#

country_region=`uci get wireless.radio0.region`
channel_2g=`uci get wireless.radio0.channel`
channel_5g=`uci get wireless.radio1.channel`


if [ "$country_region" = "AH" ] || [ "$country_region" = "CN" ]; then

transmit=`uci get wireless.mpt.trasmit_region`

if [ "$transmit" = "1" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList ""
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 4
    cp -f /etc/wireless/mediatek/MPT/7622_BF_CN.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_CN.dat /etc/wireless/mediatek/mt7615e-sku.dat
fi
if [ "$transmit" = "2" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 1
    cp -f /etc/wireless/mediatek/MPT/7622_BF_IC.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_IC.dat /etc/wireless/mediatek/mt7615e-sku.dat
    if [ "$channel_2g" = "12" ] || [ "$channel_2g" = "13" ]; then
	uci set wireless.radio0.channel="0"
	uci commit
    fi	
fi
if [ "$transmit" = "3" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 0
    cp -f /etc/wireless/mediatek/MPT/7622_BF_FCC.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_FCC.dat /etc/wireless/mediatek/mt7615e-sku.dat
    if [ "$channel_2g" = "12" ] || [ "$channel_2g" = "13" ]; then
        uci set wireless.radio0.channel="0"
        uci commit
    fi
fi
if [ "$transmit" = "4" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 5
    cp -f /etc/wireless/mediatek/MPT/7622_BF_SI.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_SI.dat /etc/wireless/mediatek/mt7615e-sku.dat
fi
if [ "$transmit" = "5" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 6
    cp -f /etc/wireless/mediatek/MPT/7622_BF_MA.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_MA.dat /etc/wireless/mediatek/mt7615e-sku.dat
fi
if [ "$transmit" = "6" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 7
    cp -f /etc/wireless/mediatek/MPT/7622_BF_PH.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_PH.dat /etc/wireless/mediatek/mt7615e-sku.dat
fi
if [ "$transmit" = "7" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 5
    cp -f /etc/wireless/mediatek/MPT/7622_BF_SI.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_SI.dat /etc/wireless/mediatek/mt7615e-sku.dat
fi
if [ "$transmit" = "9" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 0
    cp -f /etc/wireless/mediatek/MPT/7622_BF_FCC.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_FCC.dat /etc/wireless/mediatek/mt7615e-sku.dat
    if [ "$channel_2g" = "12" ] || [ "$channel_2g" = "13" ]; then
        uci set wireless.radio0.channel="0"
        uci commit
    fi
fi
if [ "$transmit" = "10" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList ""
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 8
    cp -f /etc/wireless/mediatek/MPT/7622_BF_TH.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_TH.dat /etc/wireless/mediatek/mt7615e-sku.dat
fi
if [ "$transmit" = "11" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList "12;13"
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 5
    cp -f /etc/wireless/mediatek/MPT/7622_BF_SI.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_SI.dat /etc/wireless/mediatek/mt7615e-sku.dat
fi
if [ "$transmit" = "14" ]; then    
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 0
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList ""
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 1
    cp -f /etc/wireless/mediatek/MPT/7622_BF_IC.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_IC.dat /etc/wireless/mediatek/mt7615e-sku.dat
    if [ "$channel_2g" = "12" ] || [ "$channel_2g" = "13" ]; then
        uci set wireless.radio0.channel="0"
        uci commit
    fi
fi
if  [ "$transmit" = "8" ] || [ "$transmit" = "12" ] || [ "$transmit" = "13" ] || [ "$transmit" = "15" ] ||  [ "$transmit" = "16" ] ||  [ "$transmit" = "17" ] ||  [ "$transmit" = "18" ]  ; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 1
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList ""
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 6
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 2
    cp -f /etc/wireless/mediatek/MPT/7622_BF_CE.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_CE.dat /etc/wireless/mediatek/mt7615e-sku.dat
    if [ "$channel_5g" = "149" -o "$channel_5g" = "153" -o "$channel_5g" = "157" -o "$channel_5g" = "161" -o "$channel_5g" = "165" ]; then
        uci set wireless.radio1.channel="0"
        uci commit
    fi
fi
if [ "$transmit" = "19" ]; then
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set CountryRegion 0
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b0.dat set AutoChannelSkipList ""
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set CountryRegionABand 10
    wificonf -f /etc/wireless/mediatek/mt7915.dbdc.b1.dat set SkuTableIdx 0
    cp -f /etc/wireless/mediatek/MPT/7622_BF_FCC.dat /etc/wireless/mediatek/mt7615e-sku-bf.dat
    cp -f /etc/wireless/mediatek/MPT/7622_FCC.dat /etc/wireless/mediatek/mt7615e-sku.dat
    if [ "$channel_2g" = "12" ] || [ "$channel_2g" = "13" ]; then
        uci set wireless.radio0.channel="0"
        uci commit
    fi
fi
fi

