#!/bin/sh

modelNumber=$(uci get -q router.info.modelNumber)

if [ "$modelNumber" != "AX1800" ] && [ "$modelNumber" != "AX1800_PL" ] && [ "$modelNumber" != "AX1800_DE" ] && [ "$modelNumber" != "AX1800_NL" ]; then
	echo -n '<div class="radio ">'
	echo -n '	<span class="internetSetupRadioBtn ">'
	echo -n '		<input type="radio" id="id_wantype_wbridge" name="wan_proto" value="wbridge" onclick="SelWAN(this.form);update_checked(this.value, this)">'
	echo -n '	</span>'
	echo -n '</div>'
	echo -n '<span class="radiostd radioSpan" v-html="$t('\''config_conn_wan.str_wan_wireless_bridge'\'')">Wireless Bridge</span>'

fi
