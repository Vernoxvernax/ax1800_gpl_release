#!/bin/sh

#[ "$(uci get system.@system[0].ttylogin)" == 1 ] || exec /bin/ash --login
[ "$(uci get system.@system[0].ttylogin)" == 1 ] || exec /bin/login

exec /bin/login
