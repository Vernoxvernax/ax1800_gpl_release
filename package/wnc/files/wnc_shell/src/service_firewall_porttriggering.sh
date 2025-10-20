#!/bin/sh

output_file=/tmp/firewall_out
count=$(uci -q get porttriggering.count)
wan_if=$(uci -q get network_database.current_wan.ifname)
wan_ip=$(ifconfig $wan_if |grep 'inet addr' | cut -d: -f2 | awk '{print $1}')
i=0
TRIGGER_QUEUE_NUM=10
TRIGGER_RULE_MASK=0xff00
TRIGGER_CTRL="trigger_ctrl"
TRIGGER_SRV="trigger_srv"
TRIGGER_CTRL_PID="/var/run/tirgger_ctrl.pid"
TRIGGER_SRV_PID="/var/run/tirgger_srv.pid"

if [ -z "$count" ]; then
	count=0
fi

service_start ()
{
	echo "Received request to start $0)" >> $output_file
	if [ -z "$wan_ip" ]; then
		return;
	fi
	while [ $i != $count ]
	do
		trigger_from=$(uci get porttriggering.@rule[$i].trigger_from)
		trigger_to=$(uci get porttriggering.@rule[$i].trigger_to)
		fwd_from=$(uci get porttriggering.@rule[$i].fwd_from)
		fwd_to=$(uci get porttriggering.@rule[$i].fwd_to)
		id=$(uci get porttriggering.@rule[$i].id)
		enable=$(uci get porttriggering.@rule[$i].enable)
		
		if [ "$enable" == "yes" ]; then
			#Filter lan forwarding
			forwarding_port_trigger_id=$(iptables -w -t filter -L forwarding_lan_rule --line-numbers|grep "forwarding port trigger"| head -n 1 | awk '{print $1}')
			if [ -z "$forwarding_port_trigger_id" ]; then
				iptables -w -t filter -A forwarding_lan_rule -p all -m comment --comment "forwarding port trigger" -j forwarding_port_trigger
			fi
			
			iptables -w -A forwarding_port_trigger -p tcp -m tcp --dport $trigger_from:$trigger_to -j NFQUEUE --queue-num $TRIGGER_QUEUE_NUM
			iptables -w -A forwarding_port_trigger -p udp -m udp --dport $trigger_from:$trigger_to -j NFQUEUE --queue-num $TRIGGER_QUEUE_NUM

			#mangle prerouting
			prerouting_port_trigger_id=$(iptables -w -t mangle -L PREROUTING --line-numbers|grep "prerouting port trigger"| head -n 1 | awk '{print $1}')
			if [ -z "$prerouting_port_trigger_id" ]; then
				iptables -w -t mangle -A PREROUTING -p all -m comment --comment "prerouting port trigger" -j prerouting_port_trigger
			fi
			
			mark_val=$((id<<8))
			iptables -w -t mangle -A prerouting_port_trigger -p tcp -m tcp --dport $trigger_from:$trigger_to -j MARK --set-xmark $mark_val/$TRIGGER_RULE_MASK
			iptables -w -t mangle -A prerouting_port_trigger -p udp -m udp --dport $trigger_from:$trigger_to -j MARK --set-xmark $mark_val/$TRIGGER_RULE_MASK
	

		fi
		i=`expr $i + 1`
	done

	if [ "$count" = "0" ]; then
		return
	fi

	if [ -f $TRIGGER_CTRL_PID ]; then
		cli_pid=`cat $TRIGGER_CTRL_PID`
		kill $cli_pid
		rm -f $TRIGGER_CTRL_PID
	fi

	if [ -f $TRIGGER_SRV_PID ]; then
		srv_pid=`cat $TRIGGER_SRV_PID`
		kill $srv_pid
		rm -f $TRIGGER_SRV_PID
	fi

	$TRIGGER_CTRL
	$TRIGGER_SRV
}

service_stop ()
{
	echo "Received request to stop $0" >> $output_file
	#filter forwarding
	forwarding_lan_chain=$(iptables -w -t filter -L -vn|grep forwarding_port_trigger)
	if [ -n "$forwarding_lan_chain" ]; then
		forwarding_port_trigger_id=$(iptables -w -t filter -L forwarding_lan_rule --line-numbers|grep "forwarding port trigger"| head -n 1 | awk '{print $1}')
		while [ -n "$forwarding_port_trigger_id" ]
		do
			iptables -w -t filter -D forwarding_lan_rule $forwarding_port_trigger_id
			forwarding_port_trigger_id=$(iptables -w -t filter -L forwarding_lan_rule --line-numbers|grep "forwarding port trigger"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t filter -F forwarding_port_trigger
	else
		iptables -w -t filter -N forwarding_port_trigger
	fi
	
	#mangle prerouting
	prerouting_port_trigger_chain=$(iptables -w -t mangle -L -nv|grep prerouting_port_trigger)
	if [ -n "$prerouting_port_trigger_chain" ]; then
		prerouting_port_trigger_id=$(iptables -w -t mangle -L PREROUTING --line-numbers|grep "prerouting port trigger"| head -n 1 | awk '{print $1}')
		while [ -n "$prerouting_port_trigger_id" ]
		do
			iptables -w -t mangle -D PREROUTING $prerouting_port_trigger_id
			prerouting_port_trigger_id=$(iptables -w -t mangle -L PREROUTING --line-numbers|grep "prerouting port trigger"| head -n 1 | awk '{print $1}')
		done
		iptables -w -t mangle -F prerouting_port_trigger
	else
		iptables -w -t mangle -N prerouting_port_trigger
	fi

	#delete all rules for trigger daemon
	#nat tb
	prerouting_trigger_fwd=$(iptables -w -t nat -L -vn|grep prerouting_trigger_fwd)
	if [ -n "$prerouting_trigger_fwd" ]; then
		iptables -w -t nat -F prerouting_trigger_fwd
	fi

	#filter tb
	forwarding_trigger_fwd=$(iptables -w -t filter -L -vn|grep forwarding_trigger_fwd)
	if [ -n "$forwarding_trigger_fwd" ]; then
		iptables -w -t filter -F forwarding_trigger_fwd
	fi

	killall -SIGKILL $TRIGGER_CTRL
	killall -SIGKILL $TRIGGER_SRV
}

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
      echo "Usage: $0 [ start | stop | restart]" > $output_file
      exit
      ;;
esac


