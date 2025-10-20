#!/bin/sh
# usage: service_upnp.sh
#

MINIUPNPD_FILE="/etc/miniupnpd.conf"
WAN_IF=`uci -q get network_database.current_wan.ifname`
LAN_IF="br-lan"
UPNP_ENABLE=`uci -q get firewall_global.gateway.upnp_status`
DEVINFO_FILE="/tmp/devinfo.txt"
UPNP_PORT=`uci -q get upnpd.config.port`
MANUFACTURER_NAME=$(uci -q get router.info.name)
MANUFACTURER_URL=$(uci -q get router.info.url)
MODEL_DESC=$(uci -q get router.info.model)
MODEL_NUM=$(uci -q get router.info.modelNumber)

gen_conf_file()
{
    [ -f $DEVINFO_FILE ] || getdevinfo.sh
    if [ -f $DEVINFO_FILE ]; then
        UUID=`cat ${DEVINFO_FILE} | grep uuid_key | cut -d"=" -f 2`
        SN=`cat ${DEVINFO_FILE} | grep serial_number | cut -d"=" -f 2`
    fi

    echo "ext_ifname=$WAN_IF" > $MINIUPNPD_FILE
    echo "listening_ip=$LAN_IF" >> $MINIUPNPD_FILE
    echo "http_port=$UPNP_PORT" >> $MINIUPNPD_FILE
    echo "bitrate_up=800000000" >> $MINIUPNPD_FILE
    echo "bitrate_down=800000000" >> $MINIUPNPD_FILE
    echo "secure_mode=no" >> $MINIUPNPD_FILE
    echo "system_uptime=yes" >> $MINIUPNPD_FILE
    echo "notify_interval=30" >> $MINIUPNPD_FILE
    echo "uuid=$UUID" >> $MINIUPNPD_FILE
    echo "serial=$SN" >> $MINIUPNPD_FILE
    echo "friendly_name=$MANUFACTURER_NAME Router" >> $MINIUPNPD_FILE
    echo "manufacturer_name=$MANUFACTURER_NAME" >> $MINIUPNPD_FILE
    echo "manufacturer_url=$MANUFACTURER_URL" >> $MINIUPNPD_FILE
    echo "model_name=$MANUFACTURER_NAME Series Router $MODEL_NUM" >> $MINIUPNPD_FILE
    echo "model_number=$MODEL_NUM" >> $MINIUPNPD_FILE
    echo "model_description=$MODEL_DESC"  >> $MINIUPNPD_FILE
    echo "model_url=$MANUFACTURER_URL"  >> $MINIUPNPD_FILE
}

fresh_miniupnpd_fw()
{
    iptables -w -t nat -F MINIUPNPD 2>/dev/null
    iptables -w -t nat -F MINIUPNPD-POSTROUTING 2>/dev/null
    iptables -w -t filter -F MINIUPNPD 2>/dev/null

    [ -x /usr/sbin/ip6tables ] && {
        ip6tables -t filter -F MINIUPNPD 2>/dev/null
    }
}

service_stop()
{
    fresh_miniupnpd_fw
    killall -q miniupnpd 1>/dev/null 2>&1
    rm -f $MINIUPNPD_FILE 1>/dev/null 2>&1
}

service_start()
{
    if [ "$UPNP_ENABLE" != "yes" ]; then
        return
    fi

    gen_conf_file
    /usr/sbin/miniupnpd -f $MINIUPNPD_FILE
}

#init
echo "#### [$0]:receive event $1 ####"  > /dev/console
case "$1" in
  start)
      service_start
      ;;
  stop)
      service_stop
      ;;
  restart)
      service_stop
      service_start
      ;;
   *)
      echo "Usage: $0 [ start | stop | restart ]" >&2
      exit
      ;;
esac
