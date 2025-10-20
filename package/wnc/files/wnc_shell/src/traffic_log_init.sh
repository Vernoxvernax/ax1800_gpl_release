#!/bin/sh 


status=$1

if [ $status == "on" ]; then
	echo "script:status on"
	iptables -w -A INPUT -p tcp -j LOG --log-prefix="LOG_IN"
	iptables -w -A INPUT -p udp -j LOG --log-prefix="LOG_IN"
	iptables -w -A OUTPUT -p tcp -j LOG --log-prefix="LOG_OUT"
	iptables -w -A OUTPUT -p udp -j LOG --log-prefix="LOG_OUT"
fi
if [ $status == "off" ]; then
	INPUT_DEL_TCP=`iptables -w -L INPUT -n --line-numbers | grep -E 'tcp.*LOG_IN' | awk '{print $1}'`
	iptables -w -D INPUT $INPUT_DEL_TCP

	INPUT_DEL_UDP=`iptables -w -L INPUT -n --line-numbers | grep -E 'udp.*LOG_IN' | awk '{print $1}'`
	iptables -w -D INPUT $INPUT_DEL_UDP

	OUTPUT_DEL_TCP=`iptables -w -L OUTPUT -n --line-numbers | grep -E 'tcp.*LOG_OUT' | awk '{print $1}'`
	iptables -w -D OUTPUT $OUTPUT_DEL_TCP

	OUTPUT_DEL_UDP=`iptables -w -L OUTPUT -n --line-numbers | grep -E 'udp.*LOG_OUT' | awk '{print $1}'`
	iptables -w -D OUTPUT $OUTPUT_DEL_UDP

fi

