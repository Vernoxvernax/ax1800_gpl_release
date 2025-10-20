#!/bin/sh

isDeafult=$(uci get -q router.info.default)

if [ "$isDeafult" = "no" ]; then
	echo -n '<body id="blocked">'
else
	echo -n '<body id="blocked" style="display:none">'
fi
