$(document).ready(function(){
	//$('#getStarted').hide();
	onLoadFunctions();

});

function onLoadFunctions() {
	// code block for DHCP Client Table
	var clientBox = localStorage.getItem('clientBox');
	if(clientBox == 'checked') {
		$('#dhcp_statics_table').show();
	}

	// Default check for NAT advanced routing
	localStorage.setItem('wk_mode','true');

	// Default check for SSID Broadcast
	localStorage.setItem('SelBroadcast','true');
}

// STATUS - ROUTER FUNCTIONS

function goto_next() {

	var checker = $('.radio').find('#spanChecker').hasClass('checked');
	console.log(checker);
	if(!checker){
		alert('Please check the license checkbox.');
	} else {
		$('#getStarted').hide();
		$('#loader').show();
		setTimeout(function(){ 
			$('#loader').hide();
			$('#settings').show();
		}, 1500);
	}

}

function goto_back() {

	$('#loader').show();
	$('#settings').hide();
	
	setTimeout(function(){ 
		$('#loader').hide();
		$('#getStarted').show();
	}, 1500);

}

function goto_back_settings() {

	$('#loader').show();
	$('#routerPassword').hide();
	
	setTimeout(function(){ 
		$('#loader').hide();
		$('#settings').show();
	}, 1500);

}

function goto_back_pw() {

	$('#loader').show();
	$('#summary').hide();
	
	setTimeout(function(){ 
		$('#loader').hide();
		$('#routerPassword').show();
	}, 1500);

}

function back2Register() {

	$('#privacyModal').hide();
	$('#loader').show();
	
	setTimeout(function(){ 
		$('#loader').hide();
		//$('#setupWizard').show();
		$('#registerProduct').show();
	}, 1500);

}

function privacy() {

	$('#registerProduct').hide();
	$('#loader').show();
	
	setTimeout(function(){ 
		$('#loader').hide();
		$('#privacyModal').show();
	}, 1500);

}

function to_finish() {

	$('#congratulations').hide();
	$('#loader').show();
	
	setTimeout(function(){ 
		$('#loader').hide();
		$('#finish').show();
	}, 1500);

}

function goto_checkfirmware() {
	$('#congratulations').hide();
	$('#loader').show();
	
	setTimeout(function(){ 
		$('#loader').hide();
		$('#congratulations').show();
		$('#upgrade_fw').show();
	}, 1500);
}

function goto_next_final() {

	$('#setupWizard').hide();
	$('#loader').show();
	
	setTimeout(function(){ 
		$('#loader').hide();
		skip_setup();
	}, 1500);
	localStorage.setItem('setupStatus','Done');

}

function skip_setup() {

	localStorage.setItem('setupStatus','Done');

}

function refreshPage() {
	closeRoute();
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		location.reload();
		skip_setup();
		ViewRoute();
	}, 1500);
	
}

// STATUS - LOCAL NETWORK FUNCTIONS

function DHCPTable() {
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		$('#DHCPTable').show();
	}, 1500);
}

// Close DHCP Client Table
function closePopout() { 
	$('#DHCPTable').hide();
}

function to_delete() {
	$('#DHCPTable').hide();
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		$('#DHCPTable').show();
		$('#DHCPTable-client-name, #DHCPTable-interface, #DHCPTable-ip-address, #DHCPTable-mac-address, #DHCPTable-expires-time').html('None');
	}, 1500);
}

function refreshDHCP() {
	$('#DHCPTable').hide();
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		$('#DHCPTable').show();
	}, 1500);
	
}

function DHCPsortby() {
	var sortby = $('#DHCPSortBy').find(":selected").text();
	$('#DHCPTable').hide();
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		$('#DHCPTable').show();

		$('.selectSpan p').html(sortby);		
	}, 1500);
	
}


// CONFIGURATION CODES
function DHCP_Res() {
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		$('#DHCPResModal').show();
	}, 1500);
}


function addClient(e) {
	$('.clientTable').removeClass('checked');
	var val = localStorage.getItem('clientBox');
	if(val){
		localStorage.removeItem('clientBox');
		$(e).parent().removeClass('checked');
	} else {
		localStorage.setItem('clientBox', 'checked');
		$(e).parent().addClass('checked');
	}
}

function cancel_change() {
	localStorage.remove('clientBox')
}

function select_add() {
	var clientStatus = localStorage.getItem('clientBox');
	if(clientStatus == 'checked'){
		$('#dhcp_statics_table').show();
	} else {
		alert('You must select a client.');
	}
}

function delRow(val) {
	if(val == 0){
		localStorage.removeItem('clientBox');
		$('#dhcp_statics_table').hide();
	}
}

function refreshDHCPModal(val) {
	$('#DHCPResModal').hide();
	$('#DHCPTable').hide();
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		if(val != 'exit'){
			$('#DHCPResModal').show();
			$('#DHCPTable').show();
		} else {
			$('#DHCPResModal').hide();
		}
		
	}, 1500);
	
}

function CloseDHCP_Res() {
	$('#DHCPResModal').hide();
}

function loader(trigger, update) {
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		if(trigger != null){
			saveAlert();
		}

		if(update != null){
			$('#upgrade_fw').show();
		}
	}, 1500);
}

function SelWAN(F){
	$('.staticTextBox').attr('disabled',true);
	$('.pppoeTextBox').attr('disabled',true);
	$('.l2tpTextbox').attr('disabled',true);
	$('.bridgeTextbox').attr('disabled',true);
	
	var current_modelNumber = get_device_modelNumber();
	// Terry, enable wireless bridge feature for Generic GUI
	if ((current_modelNumber != "AX1800") && (current_modelNumber != "AX1800_PL") &&
		(current_modelNumber != "AX1800_DE") && (current_modelNumber != "AX1800_NL"))
	{
		$('.wbTextbox').attr('disabled',true);
	}

	var temp = document.getElementsByName("wan_proto");
	for(var i=0;i<temp.length;i++){
		if(temp[i].checked)
			var wanproto = temp[i].value;
		}
		//disable_value(F,wanproto);
		document.getElementById('trhostname').style.display = "none";
		document.getElementById('trdomainname').style.display = "none";
		document.getElementById('trmtu').style.display = "none";
		document.getElementById('trmtusize').style.display = "none";
		document.getElementById('trinderipaddr').style.display = "none";
		document.getElementById('trsubmask').style.display = "none";
		document.getElementById('trgateway').style.display = "none";
		document.getElementById('trdns').style.display = "none";
		document.getElementById('trdns1').style.display = "none";
		document.getElementById('trdns2').style.display = "none";
		document.getElementById('trusrname1').style.display = "none";
		document.getElementById('trpasswd').style.display = "none";
		document.getElementById('trsrvname').style.display = "none";
		document.getElementById('trconndemand').style.display = "none";
		document.getElementById('trkeepalive').style.display = "none";
		document.getElementById('trpptpdhcp').style.display = "none";
		document.getElementById('trpptpstaticip').style.display = "none";
		document.getElementById('trdefgateway').style.display = "none";
		document.getElementById('trpptpdns1').style.display = "none";
		document.getElementById('pptpdns2').style.display = "none";
		document.getElementById('pptpdns3').style.display = "none";
		document.getElementById('trgateway1').style.display = "none";
		document.getElementById('class').style.display = "none";
		document.getElementById('trsrvipaddr').style.display = "none";
		document.getElementById('trbridge').style.display = "none";
		document.getElementById('tripaddr').style.display = "none";
		document.getElementById('submask1').style.display = "none";
		document.getElementById('trdefgateway1').style.display = "none";
		document.getElementById('trroutename').style.display = "none";

		// Terry, enable wireless bridge feature for Generic GUI
		if ((current_modelNumber != "AX1800") && (current_modelNumber != "AX1800_PL") &&
			(current_modelNumber != "AX1800_DE") && (current_modelNumber != "AX1800_NL"))
		{
			document.getElementById('ssid').style.display = "none";
			document.getElementById('networkband').style.display = "none";
			document.getElementById('secmode').style.display = "none";
			document.getElementById('passphrase').style.display = "none";
		}

		//document.getElementById('class1').style.display = "none";
		document.getElementById('lefe').style.display = "none";
	if(wanproto == "dhcp")
	{
		//document.getElementById('trhostname').style.display = "";
		//document.getElementById('trdomainname').style.display = "";
		document.getElementById('trmtu').style.display = "";
		document.getElementById('trmtusize').style.display = "";
		document.getElementById('lefe').style.display = "";
		//SelMTU(F);
		// F.wbridge_mode.value = "0";
	}
	if(wanproto == "static")
	{
		//document.getElementById('trhostname').style.display = "";
		//document.getElementById('trdomainname').style.display = "";
		document.getElementById('trmtu').style.display = "";
		document.getElementById('trmtusize').style.display = "";
		document.getElementById('trinderipaddr').style.display = "";
		document.getElementById('trsubmask').style.display = "";
		document.getElementById('trdns').style.display = "";
		document.getElementById('trdns1').style.display = "";
		document.getElementById('trdns2').style.display = "";
		document.getElementById('trgateway').style.display = "";
		document.getElementById('lefe').style.display = "";
		
		$('.staticTextBox').removeAttr('disabled');
		
	}
	if(wanproto == "pppoe")
	{
		//document.getElementById('trhostname').style.display = "";
		//document.getElementById('trdomainname').style.display = "";
		document.getElementById('trmtu').style.display = "";
		document.getElementById('trmtusize').style.display = "";
		document.getElementById('trusrname1').style.display = "";
		document.getElementById('trpasswd').style.display = "";
		document.getElementById('trsrvname').style.display = "";
		document.getElementById('trconndemand').style.display = "";
		document.getElementById('trkeepalive').style.display = "";
		document.getElementById('lefe').style.display = "";
		
		$('.pppoeTextBox').removeAttr('disabled');
	}
	if(wanproto == "pptp")
	{
		//document.getElementById('trhostname').style.display = "";
		//document.getElementById('trdomainname').style.display = "";
		document.getElementById('trmtu').style.display = "";
		document.getElementById('trmtusize').style.display = "";
		document.getElementById('trpptpdhcp').style.display = "";
		document.getElementById('trpptpstaticip').style.display = "";
		document.getElementById('trconndemand').style.display = "";
		document.getElementById('trkeepalive').style.display = "";
		document.getElementById('trdefgateway').style.display = "";
		document.getElementById('trpptpdns1').style.display = "";
		document.getElementById('pptpdns2').style.display = "";
		document.getElementById('pptpdns3').style.display = "";
		document.getElementById('class').style.display = "";
		document.getElementById('trgateway1').style.display = "";
		document.getElementById('trusrname1').style.display = "";
		document.getElementById('trpasswd').style.display = "";
		document.getElementById('trinderipaddr').style.display = "";
		document.getElementById('trsubmask').style.display = "";
		document.getElementById('lefe').style.display = "";
		//pptp_dhcp = "1" ;
		//selpptpmode(pptp_dhcp);
		//ppp_enable_disable(F,'0');
		//SelMTU(F);
		// F.wbridge_mode.value = "0";
	}
	if(wanproto == "l2tp")
	{
		//document.getElementById('trhostname').style.display = "";
		//document.getElementById('trdomainname').style.display = "";
		document.getElementById('trmtu').style.display = "";
		document.getElementById('trmtusize').style.display = "";
		document.getElementById('trsrvipaddr').style.display = "";
		document.getElementById('trusrname1').style.display = "";
		document.getElementById('trpasswd').style.display = "";
		document.getElementById('trconndemand').style.display = "";
		document.getElementById('trkeepalive').style.display = "";
		document.getElementById('lefe').style.display = "";
		
		$('.l2tpTextbox').removeAttr('disabled');
	}
	if(wanproto == "auto")
	{
		document.getElementById('trbridge').style.display = "";
		document.getElementById('tripaddr').style.display = "";
		document.getElementById('submask1').style.display = "";
		document.getElementById('trdefgateway1').style.display = "";
		//document.getElementById('trroutename').style.display = "";
		
		$('.bridgeTextbox').removeAttr('disabled');
	}

	// Terry, enable wireless bridge feature for Generic GUI
	if ((current_modelNumber != "AX1800") && (current_modelNumber != "AX1800_PL") &&
		(current_modelNumber != "AX1800_DE") && (current_modelNumber != "AX1800_NL"))
	{
		if(wanproto == "wbridge")
		{
			document.getElementById('ssid').style.display = "";
			document.getElementById('networkband').style.display = "";
			document.getElementById('secmode').style.display = "";
			document.getElementById('passphrase').style.display = ""; 	       
			//document.getElementById('class1').style.display = "";
			//   SelWLSecMode(F.wbridge_security_mode.selectedIndex,F);
			//document.getElementById('trbridge').style.display = "";
			//document.getElementById('tripaddr').style.display = "";
			//document.getElementById('submask1').style.display = "";
			//document.getElementById('trroutename').style.display = "";
			
			$('.wbTextbox').removeAttr('disabled');
		}
	}
}

function update_checked(value, e) {
	$('.internetSetupRadioBtn').removeClass('checked');
	if($(e).parent('span').hasClass('checked')){
		$(e).parent('span').removeClass('checked');
	} else {
		$(e).parent('span').addClass('checked');
	}
    
}

function pppoeDemand(e, v) {
	$('.pppoeDemand').removeClass('checked');
	$(e).parent().addClass('checked');

	if(v == 1){
		$('#ppp_idletime').removeAttr('disabled');
		$('#ppp_redialperiod').attr('disabled',true);
	} else {
		$('#ppp_redialperiod').removeAttr('disabled');
		$('#ppp_idletime').attr('disabled',true);
	}
}

function selpptpmode(e, value) {
	$('.selpptpmode').removeClass('checked');
	$(e).parent().addClass('checked');
		
	if(value == 0){
		$('.staticTextBox').removeAttr('disabled');
	} else {
		$('.staticTextBox').attr('disabled', true);
	}
}

function SelBridgeDhcp(selected) {
	$('.selectSpanBM p').html(selected);
}


function SelWLSecMode(selected) { // Terry, enable wireless bridge feature for Generic GUI
	$('.selectSpanWB p').html(selected);
	if(selected != 'Disabled') {
		$('.wbridge_wpa_psk').removeAttr('disabled');
	} else {
		$('.wbridge_wpa_psk').attr('disabled',true);
	}
}

function saveAlert() {
	$('#alertArea').show();
	setTimeout(function(){ 
		$('#alertArea').hide();
	}, 1500);
}

function SelWANTunnel(item) {
	$('.selectSpan p').html(item);
	if(item == 'Manual Configuration'){
		$('.manualConfig').show();
	} else {
		$('.manualConfig').hide();
	}
}

function dr_setting(e) {
	$('.dr_setting').removeClass('checked');
	
	var dr_setting = localStorage.getItem('dr_setting');
	if(dr_setting){
		localStorage.removeItem('dr_setting','true');
		$(e).parent().removeClass('checked');
	} else {
		localStorage.setItem('dr_setting','true');
		$(e).parent().addClass('checked');
	}
}

function wk_mode(e) {
	$('.wk_mode').removeClass('checked');
	
	var wk_mode = localStorage.getItem('wk_mode');
	if(wk_mode){
		localStorage.removeItem('wk_mode','true');
		$(e).parent().removeClass('checked');
		$('#_dr_setting').removeAttr('disabled');
		$('.dr_setting').removeClass('disabled');
	} else {
		localStorage.setItem('wk_mode','true');
		$(e).parent().addClass('checked');
		$('#_dr_setting').attr('disabled',true);
		$('.dr_setting').addClass('disabled');
	}
}

function CloneMAC() {
	$('#def_hwaddr_0').val('98');
	$('#def_hwaddr_1').val('9E');
	$('#def_hwaddr_2').val('63');
	$('#def_hwaddr_3').val('48');
	$('#def_hwaddr_4').val('90');
	$('#def_hwaddr_5').val('58');
}

function routePage() {
	var routepage = $('#route_page').find(":selected").text();
	$('.selectSpanRE p').html(routepage);		
}

function routeifname() {
	var route = $('#route_ifname').find(":selected").text();
	$('.selectSpanNTP p').html(route);		
}

function ViewRoute() {
	$('#RoutingTable').show();
}

function closeRoute() {
	$('#RoutingTable').hide();
}

function refreshRoute() {
	closeRoute();
	$('#loader').show();
	setTimeout(function(){ 
		$('#loader').hide();
		ViewRoute();
	}, 1500);
	
}

// WIFI Basic Settings
var ac_support = "1";

function update_selected(name) {
    var obj = null,
        txt = null,
        prt = null,
        dev = null;
    if (name.length && typeof name == 'string')
        obj = document.getElementsByName(name);
    else if (name.options)
        obj = [name]; // single element
    else
        obj = name; // element group
    if (obj.length)
        obj = obj[0];
    else
        return;
    if (obj.size && parseInt(obj.size) >= 1)
        return;
    if (!obj.name || obj.name == '')
        return;
    prt = obj.parentNode || obj.parentElement;
    txt = obj.options[obj.selectedIndex].innerHTML || '';
    dev = prt.getElementsByClassName('selectSpan');
    if (dev.length)
        dev = dev[0].children;
    if (dev.length)
        dev[0].innerHTML = txt;
    if (obj.disabled)
        addClassName(prt, 'disabled');
    else
        delClassName(prt, 'disabled');
}

function delClassName(obj, name) {
    var cls = (obj.className || '').split(' '),
        names = [];
    for (var i = 0, j = 0; i < cls.length; i++) {
        if (cls[i].length == 0) continue;
        if (cls[i] != name)
            names[j++] = cls[i];
    }
    obj.className = names.join(' ');
}

function addClassName(obj, name) {
    var cls = (obj.className || '').split(' '),
        names = [],
        found = 0;
    for (var i = 0, j = 0; i < cls.length; i++) {
        if (cls[i].length == 0) continue;
        names[j++] = cls[i];
        if (cls[i] == name)
            found = 1;
    }
    if (found == 0)
        names[j] = name;
    obj.className = names.join(' ');
}

function BandWidthChange1(passForm) {
        /*createChannel1(passForm._wl1_widechannel.selectedIndex, passForm);*/
        passForm._wl1_channel.disabled = false;
        var wl1_country_code = 'US';
        if (ac_support == '1') {
            if (wl1_country_code == "US") {
                if (passForm.net_mode_5g.value == 'ac-mixed') {
                    if (passForm._wl1_nbw.value == '0' || passForm._wl1_nbw.value == '80') {
                        document.getElementById("_wl1_channel").options[22] = null;
                    } else if (passForm._wl1_channel.length < 23 && passForm._wl1_nbw.value == '20') {
                        document.getElementById("_wl1_channel").add(new Option("165 - 5.825GHz", "165"));
                    }
                    if (passForm._wl1_nbw.value == '80') {
                        document.getElementById("_wl1_channel").options[13] = null;
                    } else if (passForm._wl1_channel.length < 22 && passForm._wl1_nbw.value == '0') {
                        document.getElementById("_wl1_channel").add(new Option("116 - 5.580GHz", "116"), 13);
                    } else if (passForm._wl1_channel.length < 23 && passForm._wl1_nbw.value == '20') {
                        document.getElementById("_wl1_channel").add(new Option("116 - 5.580GHz", "116"), 13);
                    }
                } else {
                    if (passForm._wl1_nbw.value == '0') {
                        document.getElementById("_wl1_channel").options[22] = null;
                    } else if (passForm._wl1_channel.length < 23) {
                        document.getElementById("_wl1_channel").add(new Option("165 - 5.825GHz", "165"));
                    }
                }
            } else if (wl1_country_code == "CA") {
                if (passForm.net_mode_5g.value == 'ac-mixed') {
                    if (passForm._wl1_nbw.value == '80' || passForm._wl1_nbw.value == '0') {
                        document.getElementById("_wl1_channel").options[9] = null;
                    } else if (passForm._wl1_channel.length < 10) {
                        document.getElementById("_wl1_channel").add(new Option("165 - 5.825GHz", "165"), 9);
                    }
                } else {
                    if (passForm._wl1_nbw.value == '0') {
                        document.getElementById("_wl1_channel").options[9] = null;
                    } else if (passForm._wl1_channel.length < 10) {
                        document.getElementById("_wl1_channel").add(new Option("165 - 5.825GHz", "165"), 9);
                    }
                }
            }
            if (wl1_country_code == "EU" || wl1_country_code == "UK" || wl1_country_code == "ME") {
                if (passForm._wl1_nbw.selectedIndex == '2') {
                    document.getElementById("_wl1_channel").options[17] = null;
                    document.getElementById("_wl1_channel").options[17] = null;
                    document.getElementById("_wl1_channel").options[17] = null;
                } else if (passForm._wl1_channel.length < 20) {
                    document.getElementById("_wl1_channel").add(new Option("132 - 5,660GHz", "132"), 17);
                    document.getElementById("_wl1_channel").add(new Option("136 - 5.680GHz", "136"), 18);
                    document.getElementById("_wl1_channel").add(new Option("140 - 5.700GHz", "140"), 19);
                }
            }
        }
    }

    function ModeChange(passForm) {
        var security = "wpa2_personal";
        var security_0 = "psk psk2";
        var old_net_mode = "mixed";
        /*Jemmy add warn message for swicth to mixed mode when security select wep/wpa_personal/wpa_enterprise 2009.8.12*/
        if ((passForm.net_mode_24g.value == "mixed") && (security == "wep" || security == "wpa_personal" || security == "wpa_enterprise")) {
            if (confirm(errmsg.mixedmodesecurity) == false) {
                passForm.net_mode_24g.value = "mixed";
            }
            $('.SSID2GHz').removeClass('disabled');
        }
        /*Jemmy add warn message when wireless switch from other modes to n-only if security mode is not disabled/wpa2-personal 2009.12.10*/
        if ((passForm.net_mode_24g.value == "n-only") && (old_net_mode != "n-only")) {
            if (security_0 != "disabled" && security_0 != "psk2" && security_0 != "wpa2") {
                if (confirm(errmsg.nonly) == false) {
                    passForm.net_mode_24g.value = old_net_mode;
                }
            }
            $('.SSID2GHz').removeClass('disabled');
        }
        if (passForm.net_mode_24g.selectedIndex != '5') //Not disabled
        {
            passForm.ssid_24g.disabled = false;
            passForm._wl0_nbw.disabled = false;
            update_selected(passForm._wl0_nbw);
            passForm._wl0_channel.disabled = false;
            update_selected(passForm._wl0_channel);
            passForm._closed_24g.disabled = false;
            update_checked(passForm._closed_24g);
            $('.SSID2GHz').removeClass('disabled');
        }
        if (passForm.net_mode_24g.selectedIndex == '0' || passForm.net_mode_24g.selectedIndex == '4') { //Mixed & N-only
            passForm._wl0_nbw.disabled = false;
        } else { // B-only & G-only & Disabled
            passForm._wl0_nbw.disabled = true;
            passForm._wl0_nbw.selectedIndex = '1';
            $('.SSID2GHz').removeClass('disabled');
        }
        update_selected(passForm._wl0_nbw);
        BandWidthChange(passForm);
        if (passForm.net_mode_24g.selectedIndex == '5') //Disabled
        {
            passForm.ssid_24g.disabled = true;
            passForm._wl0_nbw.disabled = true;
            update_selected(passForm._wl0_nbw);
            passForm._wl0_channel.disabled = true;
            update_selected(passForm._wl0_channel);
            passForm._closed_24g.disabled = true;
            update_checked(passForm._closed_24g);
            $('.SSID2GHz').addClass('disabled');
        }
    }

    function BandWidthChange(passForm) {
        createChannel0(passForm);
        passForm._wl0_channel.disabled = false;
        update_selected(passForm._wl0_channel);
    }

    function createChannel0(F) {
        var max_channel = '11';
        var start = 0;
        var len = 0;
        start = 0;
        len = parseInt(max_channel) + 1;
        F._wl0_channel.length = len;
        for (i = 0; i < len; i++) {
            if (i == 0) {
                F._wl0_channel[0] = new Option(share.auto);
                F._wl0_channel[0].value = 0;
            } else {
                var ch = start + i;
                var CH = eval("wlansetup.ch" + i);
                F._wl0_channel[i] = new Option(ch + " - " + CH);
                F._wl0_channel[i].value = ch;
            }
        }
        update_selected(F._wl0_channel);
    }


function wsc_mode(e) {
	$('.wsc_mode').removeClass('checked');
	
	var wsc = localStorage.getItem('wsc_mode');
	if(wsc){
		localStorage.removeItem('wsc_mode');
		$(e).parent('span').removeClass('checked');
	} else {
		localStorage.setItem('wsc_mode','true');
		$(e).parent('span').addClass('checked');
	}
}

function PushButton() {
	$('#loader').show();
	setTimeout(function(){
		$('#loader').hide();
		$('#wpsModal').show(); 
			setTimeout( function(){
			$('#wpsModal').hide();
		},1500)
	}, 3300)


}

function closewpsModal() {
	$('#wpsModal').hide(); 
}

function SelGuestStatus(e) {
	$('.SelGuestStatus').removeClass('checked');
	
	var SelGuestStatus = localStorage.getItem('SelGuestStatus');
	if(SelGuestStatus){
		localStorage.removeItem('SelGuestStatus');
		$(e).parent('span').removeClass('checked');
	} else {
		localStorage.setItem('SelGuestStatus','true');
		$(e).parent('span').addClass('checked');
	}
}

function EditPassword() {
	$('#loader').show();
	setTimeout(function(){
		$('#loader').hide();
		$('#changePW').show();
	}, 1500)
	
}

function closePWModal() {
	$('#changePW').hide();
}

function SelTotalGuest(num, F) {
   	var total = $('#GuestTotal').val();
   	$('.GuestTotal').html();
}

function SelBroadcast(e) {
	$('.SelBroadcast').removeClass('checked');
	
	var SelBroadcast = localStorage.getItem('SelBroadcast');
	if(SelBroadcast){
		localStorage.removeItem('SelBroadcast');
		$(e).parent('span').removeClass('checked');
	} else {
		localStorage.setItem('SelBroadcast','true');
		$(e).parent('span').addClass('checked');
	}
}

function logout(){
	window.location.href = "index.html";
}

function SelRegions(num, F) {
	var total = $('#beamRegions').val();
	$('.beamRegions').html();
}













