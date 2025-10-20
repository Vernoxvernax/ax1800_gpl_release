#!/bin/sh

isDeafult=$(uci get -q router.info.default)

if [ "$isDeafult" = "no" ]; then
	echo -n ''
else
	echo -n '$("#blocked").show();'
fi
