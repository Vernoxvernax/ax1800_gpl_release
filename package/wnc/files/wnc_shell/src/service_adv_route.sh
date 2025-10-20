#!/bin/sh

output_file=/tmp/firewall_out
nat_status=$(uci -q get adv-route.summary.nat_status)


service_start_nat ()
{
	echo "service_start_nat" >> $output_file
    iptables -w -t nat -A zone_wan_postrouting -m comment --comment "!fw3" -j MASQUERADE
}

service_stop_nat ()
{
    echo "  service_stop_nat" >> $output_file
    num=`iptables -w -t nat -L zone_wan_postrouting -nv --line-numbers | grep MASQUERADE | head -n 1| sed 's/ .*$//'`
    while [ "$num" != "" ]
    do
        echo "iptables -w -t nat -D zone_wan_postrouting $num" >> $output_file
        iptables -w -t nat -D zone_wan_postrouting $num
        num=""
        num=`iptables -w -t nat -L zone_wan_postrouting -nv --line-numbers | grep MASQUERADE | head -n 1| sed '1,1s/ .*$//'`
    done    
   
}

service_start ()
{
    echo "Received request to start $0" >> $output_file
    if [ "$nat_status" == "1" ]; then
        service_start_nat
    fi
    
}

service_stop ()
{
    service_stop_nat
}


case "$1" in
    start | restart)
        service_stop
        service_start
        ;;
    stop)
        service_stop
        ;;

   *)
      echo "Usage: $0 [ start | stop | restart ]" > $output_file
      exit
      ;;
esac
