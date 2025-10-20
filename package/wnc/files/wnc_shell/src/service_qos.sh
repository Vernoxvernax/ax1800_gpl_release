#!/bin/sh

qos_en=$(uci -q get qos_database.summary.qos_status)

add_chain()
{
    bin_opt=$1
    tb=$2
    chain=$3
    new=$4

    ret=$($bin_opt -t $tb -L | grep $new)
    if [ -z "$ret" ]; then
        $bin_opt -t $tb -N $new
    else
        $bin_opt -t $tb -F $new
    fi

    ret=$($bin_opt -t $tb -L $chain | grep $new)
    if [ -z "$ret" ]; then
        $bin_opt -t $tb -A $chain -j $new
    fi
}

del_chain()
{
    bin_opt=$1
    tb=$2
    chain=$3
    new=$4

    ret=$($bin_opt -t $tb -L $chain | grep $new)
    if [ ! -z "$ret" ]; then
        $bin_opt -t $tb -D $chain -j $new
    fi

    ret=$($bin_opt -t $tb -L |grep $new)
    if [ ! -z "$ret" ]; then
        $bin_opt -t $tb -F $new
        $bin_opt -t $tb -X $new
    fi
}

gui_prio_2_queue_id()
{
    qui_prio=$1
    if [ "$qui_prio" = "2" ]; then
        echo "1"
    elif [ "$qui_prio" = "1" ]; then
        echo "2"
    elif [ "$qui_prio" = "0" ]; then
        echo "3"
    else
        echo "-1"
    fi
}

fill_rule()
{
    bin=$1
    tb=$2
    new=$3

    i=0
    count=$(uci -q get qos_database.summary.qos_count)
    while [ $i -lt $count ]
    do
        prior=$(uci get qos_database.qos${i}.prior)
        mac=$(uci get qos_database.qos${i}.client_mac)
        queue_id=$(gui_prio_2_queue_id $prior)
        [ "$queue_id" != "-1" ] && {
           [ "$bin" = "iptables" ] && $bin -w -t $tb -A $new -m mark --mark 0 -m mac --mac-source $mac -j MARK --set-mark $queue_id
           [ "$bin" = "ebtables" ] && $bin -t $tb -A $new -s $mac -j mark --mark-set $queue_id
        }
        i=$(expr $i + 1)
    done
}

service_start()
{
    [ "$qos_en" != "on" ] && exit 0

    #handle mtk hnat and hqos
    /sbin/mtkhnat

    #handle firewall
    conntrack -F > /dev/null 2>&1
    #for ethernet device
    add_chain "iptables -w" "mangle" "FORWARD" "forward_qos_mac"
    fill_rule "iptables" "mangle" "forward_qos_mac"
    #for wireless device
    add_chain "ebtables" "broute" "BROUTING" "broute_qos_mac"
    fill_rule "ebtables" "broute" "broute_qos_mac"
}

service_stop()
{
    del_chain "iptables -w" "mangle" "FORWARD" "forward_qos_mac"
    del_chain "ebtables" "broute" "BROUTING" "broute_qos_mac"
    conntrack -F > /dev/null 2>&1
    /sbin/mtkhnat
}

#init
# $1 : service option
echo "##### [$0]:receive event $1 #####" > /dev/console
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
        echo "Usage: $0 [ start | stop | restart ]" > /dev/console
        exit
        ;;
esac
