#!/bin/sh

modelNumber=$(uci get -q router.info.modelNumber)

if [ "$modelNumber" = "AX1800" ]; then
	echo -n '<div class="col-md-3 col-sm-4 col-xs-6 brandlogo c_left_top_logo" oncontextmenu="brandlogo_prompt()">'
	echo -n '<a href="https://www.magenta.at/" target="_newtab" style="padding: 32px 26px; margin: 0px -20px;"></a>'
	echo -n '</div>'
elif [ "$modelNumber" = "AX1800_PL" ]; then
	echo -n '<div class="col-md-3 col-sm-4 col-xs-6 brandlogo c_left_top_logo" oncontextmenu="brandlogo_prompt()">'
	echo -n '<a href="https://www.t-mobile.pl/" target="_newtab" style="padding: 32px 26px; margin: 0px -20px;"></a>'
	echo -n '</div>'
elif [ "$modelNumber" = "AX1800_DE" ]; then
	echo -n '<div class="col-md-3 col-sm-4 col-xs-6 brandlogo c_left_top_logo" oncontextmenu="brandlogo_prompt()">'
	echo -n '<a href="https://www.t-mobile.de/" target="_newtab" style="padding: 32px 26px; margin: 0px -20px;"></a>'
	echo -n '</div>'
elif [ "$modelNumber" = "AX1800_A1" ]; then
	echo -n '<div class="col-md-3 col-sm-4 col-xs-6 brandlogo c_left_top_logo">'
	echo -n '<a href="https://www.wnc.com.tw/" target="_newtab" style="padding: 32px 26px; margin: 0px -20px;"></a>'
	echo -n '</div>'
elif [ "$modelNumber" = "AX1800_NL" ]; then
	echo -n '<div class="col-md-3 col-sm-4 col-xs-6 brandlogo c_left_top_logo" oncontextmenu="brandlogo_prompt()">'
	echo -n '<a href="" target="" style="padding: 32px 26px; margin: 0px -20px;"></a>'
	echo -n '</div>'
else
	echo -n ''
fi
