/////////////////////////////////////////////////////////////////////////////////////
//	following content is our common api based on jquery for gui to use
//  input_id should be put in the input
/////////////////////////////////////////////////////////////////////////////////////

//compatible with IE
var common_error_message = [
	"the input type is not support, please check the input type",					//0
	"the input action is not support, please check the input action",				//1
	"the input type is not select, please check the input type"						//2
];

/////////////////////////////////////////////////////////////////////////////////////
// usedful api for gui to use
/////////////////////////////////////////////////////////////////////////////////////
function hex2bin(hex){
	return (parseInt(hex, 16).toString(2)).padStart(8, '0');
}

function strncmp(str1, str2, n) {
	str1 = str1.substring(0, n);
	str2 = str2.substring(0, n);
	return ( ( str1 == str2 ) ? 0 : (( str1 > str2 ) ? 1 : -1 ));
}

function ipdigit_to_binary(input_num) 
{
	var ipdigit_bin="";
    var target_case = input_num.toString(2).length;
	switch(target_case) {
		case 1:
			ipdigit_bin += "0000000"+input_num.toString(2);
			break;
		case 2:
			ipdigit_bin += "000000"+input_num.toString(2);
			break;
		case 3:
			ipdigit_bin += "00000"+input_num.toString(2);
			break;
		case 4:
			ipdigit_bin += "0000"+input_num.toString(2);
			break;
		case 5:
			ipdigit_bin += "000"+input_num.toString(2);
			break;
		case 6:
			ipdigit_bin += "00"+input_num.toString(2);
			break;
		case 7:
			ipdigit_bin += "0"+input_num.toString(2);
			break;
		default:
			ipdigit_bin += input_num.toString(2);
			break;
	}
	return ipdigit_bin;
}

function ip2binary(input_ip1,input_ip2,input_ip3,input_ip4)
{
	var ip_bin = ipdigit_to_binary(input_ip1)+ipdigit_to_binary(input_ip2)+ipdigit_to_binary(input_ip3)+ipdigit_to_binary(input_ip4);
	return ip_bin
}

/////////////////////////////////////////////////////////////////////////////////////
//  following content is API List Content
//		combine_id_with_jquery(input_id)
//		get_id_element_type(input_id)
//		update_page_content(input_id, input_action, input_data)
//		common_get_data(input_action, input_success_function_name=success,input_error_function_name=error_callback)
//		success_callback(resp, status, xhr)		
//		error_callback(resp, status, xhr)
//		update_page_select_content(input_id, input_action, input_value, input_text)
//      createCookie(name, value, minutes, path)
//      readCookie(name)
//      eraseCookie(name)
//      logout()
/////////////////////////////////////////////////////////////////////////////////////
$.fn.serializeObject = function() {
  var o = {};
  var a = this.serializeArray();
  $.each(a, function() {
	  if (o[this.name] !== undefined) {
		  if (!o[this.name].push) {
			  o[this.name] = [o[this.name]];
		  }
		  o[this.name].push(this.value || '');
	  } else {
		  o[this.name] = this.value || '';
	  }
  });
  return o;
};

function createCookie(name, value, minutes, path) {
  var cookie_expired_time;
  if (minutes) {
    var date = new Date();
    date.setTime(date.getTime() + (minutes * 60 * 1000));
    cookie_expired_time = "; expires=" + date.toGMTString();
  }
  else {
	  cookie_expired_time = "";
  }
  document.cookie = name + "=" + value + cookie_expired_time + "; path=/";
}

function readCookie(name) {
   var nameEQ = name + "=";
   var ca = document.cookie.split(';');
   for (var i = 0; i < ca.length; i++) {
      var c = ca[i];
	  
      while (c.charAt(0) == ' ') 
		  c = c.substring(1, c.length);
	  
      if (c.indexOf(nameEQ) == 0) 
		  return c.substring(nameEQ.length, c.length);
   }
   return null;
}

function eraseCookie(name) {
   createCookie(name, "", -1);
}

function weblogout()
{
	eraseCookie('sessionid');
	//console.log("timeout event is trigger\n");
	var protocol = window.location.protocol;
	var hostname = window.location.hostname;
	var hostport = window.location.port;
	var first_page = "index.html"
	var redirect_url = protocol+"//"+hostname+":"+hostport+"/"+first_page;
	window.location.href = redirect_url;
}

function logout_log_success_callback(resp, status, xhr) {	
	weblogout();
}

function logout_log_error_callback(resp, status, xhr) {	
	weblogout();
}

function logout(doRecord){
	if(doRecord == 1){
		common_get_data("logout_log",logout_log_success_callback,logout_log_error_callback);
	}
	else{
		//timeout case
		weblogout();
	}
}

function get_router_name_suffix()
{
	var os = navigator.platform;
	var data = "";
	if (os.indexOf("Win")!=-1){
		data = "";
	}
	else if (os.indexOf("Linux")!=-1){ 
		data = ".local";
	}
	else if (os.indexOf("Mac")!=-1){ 
		data =".myrouter.local";
	}
	else{
		data = "";
	}
	return data;
}

function generate_redirect_url(target_page,target_host,target_port)
{
	var hostname;
	var hostport;
	var protocol = window.location.protocol;
	console.log(protocol);
	
	if(target_host === undefined)
		hostname = window.location.hostname;
	else
		hostname = target_host;
	
	if(target_port === undefined){
		if(protocol.indexOf("https")!= -1){
			hostport = "443";
		}
		else{
			hostport = "80";
		}
	}
	else{
		hostport = target_port;
	}
	
	console.log(hostport);
	var redirect_url = protocol+"//"+hostname+":"+hostport+"/"+target_page;
	console.log(redirect_url);
	return redirect_url;
}

function RedirecLocalPage(page_path)
{
	var host_protocol = window.location.protocol;
	var host_name = window.location.hostname;
	var host_port = window.location.port;
	var target_url = host_protocol+"//"+host_name+":"+host_port+"/"+page_path;
	window.location.href = target_url;
}

function dot2num(dot) 
{
    var d = dot.split('.');
    return ((((((+d[0])*256)+(+d[1]))*256)+(+d[2]))*256)+(+d[3]);
}

function num2dot(num) 
{
    var d = num%256;
    for (var i = 3; i > 0; i--) 
    { 
        num = Math.floor(num/256);
        d = num%256 + '.' + d;
    }
    return d;
}

function combine_id_with_jquery(input_id){
	var id = input_id;
	var select_id = '#'+id;
	return select_id;
}

function combine_class_with_jquery(input_class){
	var c_class = input_class;
	var select_class = '.'+c_class;
	return select_class;
}

function get_id_element_type(input_id) {
	var select_id = combine_id_with_jquery(input_id)
	var type = $(select_id).get(0).tagName;
	var type_lower_case = type.toLowerCase();
	//console.log("==========get_id_element_type start===========");
	//console.log(select_id);
	//console.log(type);
	//console.log(type_lower_case);
	//console.log("==========get_id_element_type end=============");
	if(type_lower_case=='input'){
		var input_detail = $(select_id).attr('type').toLowerCase();
		return input_detail;
	}
	else{
		return type_lower_case;
	}
}

function update_page_content(input_id, input_action, input_data) {
	var type = get_id_element_type(input_id);
	var select_id = combine_id_with_jquery(input_id);
	var action = input_action.toLowerCase();
	var get_value;
	//console.log("===========update_page_content===================");
	//console.log("type: "+type);
	//console.log("select id: "+select_id);
	//console.log("action: "+action);
	//console.log("===========update_page_content end===============");
	switch(action){
		case 'get':{
			switch(type) {
				case 'text':
				case 'password':
					get_value = $(select_id).val();
					break;
					
				case 'hidden':
					if(input_data=='html'){
						get_value = $(select_id).html();
					}
					else{
						get_value = $(select_id).val();
					}
					break;
				
				case 'select':
					if(input_data=='value'){
						get_value = $(select_id).val();
					}
					else{
						var new_select = select_id+' :selected';
						get_value = $(new_select).text();
					}
					break;

				case 'checkbox':
					get_value = $(select_id).parent().attr('class');
					break;
					
				case 'radio':
				case 'tbody':
					break;

				case 'td':
				case 'span':
					get_value = $(select_id).html();
					break;
					
				case 'p':
					get_value = $(select_id).text();
					break;
					
				case 'button':
					get_value = $(select_id).val();
					break;

				default:
					console.log(common_error_message[0]);
					break;
			}			 
			break;
		}
			
		case 'set':{
			switch(type) {
				case 'text':
				case 'select':
				case 'hidden':
				case 'password':
					$(select_id).val(input_data);
					break;

				case 'radio':
					//our GUI is that the input radio is in the span tag.
					//$(select_id).parent().get(0).addClass("checked");
					$(select_id).parent('span').addClass('checked');
					break;
					
				case 'checkbox':
					//our GUI is that the input checkbox is in the span tag.
					$(select_id).parent('span').addClass('checked');
					break;

				case 'td':
				case 'span':
					$(select_id).html(input_data);
					break;

				case 'tbody':
					//our CGI should return json format, include tr, td, content in string
					$(select_id).append(input_data);
					break;
					
				case 'p':
					$(select_id).text(input_data);
					break;
				
				case 'button':
					$(select_id).val(input_data);
					$(select_id).text(input_data);
					break;
					
					
				default:
					console.log(common_error_message[0]);
					break;
			}			
			break;
		}
			
		case 'clear':{
			switch(type) {
				case 'text':
				case 'hidden':
				case 'password':
					$(select_id).val("");
					break;

				case 'radio':
					//our GUI is that the input radio is in the span tag.
					$(select_id).parent('span').removeClass('checked');
					break;
					
				case 'checkbox':
					//our GUI is that the input checkbox is in the span tag.
					$(select_id).parent('span').removeClass('checked');
					break;

				case 'td':
				case 'span':
					$(select_id).html("");
					break;
					
				case 'tbody':
					$(select_id).empty();
					break;
					
				case 'select':
					$(select_id)[0].selectedIndex = 0;
					break;
				
				case 'p':
					$(select_id).text("");
					break;
				
				case button:
					$(select_id).val("");
					$(select_id).text("");
					break;

				default:
					console.log(common_error_message[0]);
					break;
			}
			break;
		}
			
		default:{
			console.log(common_error_message[1]);
			break;
		}
	}
	
	if(action == 'get')
		return get_value;
	else
		;
}

function sleep(milliseconds) {
  var start = new Date().getTime();
  for (var i = 0; i < 1e7; i++) {
    if ((new Date().getTime() - start) > milliseconds){
      break;
    }
  }
}

////////////////////////////////////////////////////////////////////////////////////////////
// show the function(success/error) prototype
//		function success(resp, status, xhr)
//		function error(resp, status, xhr)
//		function timeout_callback(resp, status, xhr)
//		function check_callback(input_id)
////////////////////////////////////////////////////////////////////////////////////////////
function success_callback(resp, status, xhr) {	
	//resp should be a json object format
	
	//console.log(resp);
	//console.log(status);
	//console.log(xhr);
	//console.log(resp.RouterInformation);
	console.log("post cgi success");
	console.log(resp);
}

function error_callback(resp, status, xhr) {	
	console.log("post cgi error");
	$('#loader').hide();
	console.log(resp);
}

function timeout_callback(resp, status, xhr) {	
	logout();
}

function check_callback(input_value) {	
	//return -1 : failed
	//return 0  : ok
}

function get_current_page_name()
{
	var path = window.location.pathname;
	var page = path.split("/").pop().replace(".html", "").replace(/-/g, '_');
	return page;
}

function common_get_data(input_action, input_success_function_name, input_error_function_name, input_timeout_function_name)
{
	if(input_success_function_name === undefined)
		input_success_function_name = success_callback;
	if(input_error_function_name === undefined)
		input_error_function_name = error_callback;
	if(input_timeout_function_name === undefined)
		input_timeout_function_name = timeout_callback;
	
	var pagename = get_current_page_name();
	if(document.getElementById('id_csrf_token_value') == null){
		var data = JSON.stringify({"action":input_action,"page":pagename});
	}else{
		var csrftoken = update_page_content('id_csrf_token_value','get');
		var data = JSON.stringify({"action":input_action,"page":pagename,"csrf_token_value":csrftoken});
	}

	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		success: function(resp, status, xhr) {
					if(resp.result === "success")
						input_success_function_name(resp,status,xhr);
					else if(resp.result === "timeout")
						input_timeout_function_name(resp,status,xhr);
					else
						input_error_function_name(resp,status,xhr);
				},
		error: input_error_function_name,
		contentType: 'application/json',
		dataType: 'json',
		timeout: 70*1000
	});
	return true;
}

function make_jsondata_from_form(input_form_id,input_action)
{	
	//get the form data from id, and package it with json format
	var pagename = get_current_page_name();
	var select_id = combine_id_with_jquery(input_form_id);
	var formData = JSON.stringify($(select_id).serializeObject());
	
	//console.log(pagename);
	//console.log(select_id);
	//console.log(formData);
	
	//add our key value to json, change from 
	var pure_object = JSON.parse(formData);
	pure_object.action = input_action;
	pure_object.page = pagename;
	
	var out_json_object = JSON.stringify(pure_object);

	return out_json_object;
}

function common_set_data(input_data,input_success_function_name,input_error_function_name,input_timeout_function_name){
	
	if(input_success_function_name === undefined)
		input_success_function_name = success_callback;
	if(input_error_function_name === undefined)
		input_error_function_name = error_callback;
	if(input_timeout_function_name === undefined)
		input_timeout_function_name = timeout_callback;
	
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		async: 'false',
		data: input_data,
		success: function(resp, status, xhr) {
					if(resp.result === "success")
						input_success_function_name(resp,status,xhr);
					else if(resp.result === "timeout")
						input_timeout_function_name(resp,status,xhr);
					else
						input_error_function_name(resp,status,xhr);
				},
		error: input_error_function_name,
		contentType: 'application/json',
		dataType: 'json',
		timeout: 70*1000
	});
	return true;
}

function update_page_select_content(input_id, input_action, input_value, input_text) {
    var type = get_id_element_type(input_id);
    var select_id = combine_id_with_jquery(input_id);
    var action = input_action.toLowerCase();
    if (type != 'select') {
        console.log(common_error_message[2]);
        return -1;
    } 
	else {
        switch (action) {
            case 'remove': {
				$(select_id).children('option').remove();
                break;
            }

            case 'append': {
                var select_content = '"<option value="' + input_value + '">' + input_text + '</option>';
                $(select_id).append(select_content);
                break;
            }

            case 'update': {
                update_page_content(input_id, 'clear');
                break;
            }

            default: {
                console.log(common_error_message[1]);
                break;
            }
        }
    }
}

function show_top_menu(input_wan_type, get_superuser)
{
	$(".c_page_top_dashboard").show();
	$(".c_page_top_configuration").show();
	$(".c_page_top_config_storage").show();
	$(".c_page_top_configuration > a").attr("href", "set_wan.html");
/*
	//default is all display none
	//top  class: id_page_top_dashboard, id_page_top_configuration, id_page_top_parent_control, id_page_top_troubleshooting
	switch (input_wan_type) {
		case 'dhcp':    //router mode
		case 'static':
		case 'pppoe':
		case 'pptp':
		case 'l2tp':
			$(".c_page_top_dashboard").show();
			$(".c_page_top_configuration").show();
			$(".c_page_top_config_storage").show();
			$(".c_page_top_configuration > a").attr("href", "config-conn-wan.html");
			break;

		case 'auto':    //bridge mode
			$(".c_page_top_dashboard").show();
			$(".c_page_top_configuration").show();
			$(".c_page_top_config_storage").show();
			$(".c_page_top_configuration > a").attr("href", "config-conn-wan.html");
			break;

		case 'wbridge': //wireless bridge mode
			$(".c_page_top_dashboard").show();
			$(".c_page_top_configuration").show();
			$(".c_page_top_config_storage").show();
			$(".c_page_top_configuration > a").attr("href", "config-conn-wan.html");
			break;
		
		default: 
			console.log("the input ipv4 wan type is incorrect");
			break;
	}
*/
	
	// Terry, checking superuser
	if ( 0 == get_superuser )
		$(".c_page_top_configuration > a").attr("href", "set_lan.html");
}

function show_subpages_bridge(item, index) {
	var show_subpages_index=[100,101,200,201,202,203,400,401,402,403,404,405,406,407,408];
	var target_page_class = combine_class_with_jquery(item.name_class);
	//compatible with IE
	var search_index = -1;
	for (var i = 0; i < show_subpages_index.length; i++) {
		if (show_subpages_index[i] == item.key_index) {
			search_index = i;
			break;
		}
	}
	if(search_index != -1)
		$(target_page_class).show();
}

function show_subpages_wirelessbridge(item, index) {
	var show_subpages_index=[100,101,400,401,402,403,404,405,406,407,408];
	var target_page_class = combine_class_with_jquery(item.name_class);
	//compatible with ie....
	var search_index = -1;
	for (var i = 0; i < show_subpages_index.length; i++) {
		if (show_subpages_index[i] == item.key_index) {
			search_index = i;
			break;
		}
	}
	if(search_index != -1)
		$(target_page_class).show();
}

function show_subpages_bridge_troubleshooting(item, index) {
  
	var show_subpages_index=[100,102];
	var target_page_class = combine_class_with_jquery(item.name_class);
	/*
	var check = show_subpages_index.find(element => element == item.key_index);
	if(check !== undefined){
	//console.log("show: "+ item.name_class);
	$(target_page_class).show();
	}
	else{
	//console.log("not show: "+ item.name_class);
	}
	*/
	//compatible with IE
	var search_index = -1;
	for (var i = 0; i < show_subpages_index.length; i++) {
		if (show_subpages_index[i] == item.key_index) {
			search_index = i;
			break;
		}
	}
	if(search_index != -1)
		$(target_page_class).show();
}

function show_configuration_left_menu(input_wan_type, get_superuser, feature_list)
{
	var pagename = get_current_page_name();
	/*var config_pages = ["config_conn_wan", "dashboard_configuration", "config_conn_vlan",
						"config_conn_mac", "dashboard_configuration_wifi", "config_wifi_guest", "dashboard_configuration_security",
						"dashboard_consec_ipv6", "config_wifi_filter", "dashboard_parental_control", "dashboard_consec_ddns",
						"dashboard_consec_DMZ", "config_admin_gateway", "dashboard_consec_portforwarding", "dashboard_consec_qos",
						"dashboard_consec_vpn", "dashboard_configuration_admin", "config_admin_password", "config_admin_mgmt",
						"dashboard_troubleshooting_diagnostics", "config_admin_backup", "config_admin_reset", "config_admin_firmware"];
    */
	var config_pages = ["set_wan", "set_lan", "set_vlan", "set_mac_clone", "set_basic_wifi", "set_guest", "set_adv_wifi",
						"set_firewall",	"set_wifi_filter", "set_url_filter", "set_ddns",
						"set_dmz", "set_upnp", "set_portfwd", "set_qos",
						"set_system", "set_password", "set_mgmt",
						"set_ping_test", "set_log", "set_backup_restore", "set_reboot_reset", "set_firmware", "set_cwmp", "set_fota"];
	var subpage_list = [
	{name_class:"c_page_left_config_connectivity",				key_index:100}, {name_class:"c_page_left_config_connectivity_wan",			key_index:101},
	{name_class:"c_page_left_config_connectivity_config",		key_index:102}, {name_class:"c_page_left_config_connectivity_vlan",			key_index:103},
	{name_class:"c_page_left_config_connectivity_mac",			key_index:105},

	{name_class:"c_page_left_config_wifi",						key_index:200}, {name_class:"c_page_left_config_wifi_basicWireless",		key_index:201},
	{name_class:"c_page_left_config_wifi_guestAccess",			key_index:202}, {name_class:"c_page_left_config_wifi_wifiBeamforming",		key_index:203},

	{name_class:"c_page_left_config_security",					key_index:300}, {name_class:"c_page_left_config_security_firewall",			key_index:301},
	{name_class:"c_page_left_config_wifi_macFilter",			key_index:302}, {name_class:"c_page_left_config_security_urlFilter",		key_index:303},
	{name_class:"c_page_left_config_security_ddns",				key_index:304}, {name_class:"c_page_left_config_security_DMZ",				key_index:305},
	{name_class:"c_page_left_config_administration_gateway",	key_index:306}, {name_class:"c_page_left_config_security_portForwarding",	key_index:307},
	{name_class:"c_page_left_config_security_qos",				key_index:308},

	{name_class:"c_page_left_config_administration",			key_index:400}, {name_class:"c_page_left_config_administration_admin",		key_index:401},
	{name_class:"c_page_left_config_administration_password",	key_index:402}, {name_class:"c_page_left_config_administration_management", key_index:403},
	{name_class:"c_page_left_troubleshooting_diagnostics",      key_index:404}, {name_class:"c_page_left_troubleshooting_log",    			key_index:405},
	{name_class:"c_page_left_config_administration_backup",     key_index:406},	{name_class:"c_page_left_config_administration_reset",		key_index:407},
	{name_class:"c_page_left_config_administration_firmware",   key_index:408}, {name_class:"c_page_left_config_administration_cwmp",   	key_index:409},
	{name_class:"c_page_left_config_administration_fota",   	key_index:410}];

	//check feature to show or not
	if(feature_list.search("cwmp") == -1) {
		config_pages.splice(23, 1);
		subpage_list.splice(27, 1);
	}
	
	// Terry, checking superuser
	if ( 0 == get_superuser )
	{
		// remove set_wan
		config_pages.splice(0, 1);
		subpage_list.splice(1, 1);
	}
	
	if(config_pages.includes(pagename)==true){
		//default is all display none
		switch (input_wan_type) {
			case 'dhcp': 	//router mode
			case 'static':
			case 'pppoe':
			case 'pptp':
			case 'l2tp':
				var i,j;
				for(i=0; i<subpage_list.length; i++){
					var j_c_class = combine_class_with_jquery(subpage_list[i].name_class);
						$(j_c_class).show();
				}
				break;

			case 'auto': 	//bridge mode
				subpage_list.forEach(show_subpages_bridge);
				break;

			case 'wbridge': //wireless bridge mode
				subpage_list.forEach(show_subpages_wirelessbridge);
				break;

			default:
				console.log("the input ipv4 wan type is incorrect");
				break;
		}
	}
}

/*
function show_shooting_left_menu(input_wan_type)
{
	var pagename = get_current_page_name();
	var config_pages = ["dashboard_troubleshooting","dashboard_troubleshooting_diagnostics"];
	var subpage_list=[
	                  {name_class:"c_page_left_troubleshooting",        key_index:100},	
	                  {name_class:"c_page_left_troubleshooting_log",    key_index:101},	  	  {name_class:"c_page_left_troubleshooting_diagnostics",            key_index:102}
					 ];
	
	if(config_pages.includes(pagename)==true){
		//default is all display none
		switch (input_wan_type) {
			case 'dhcp': 	//router mode
			case 'static':
			case 'pppoe':
			case 'pptp':
			case 'l2tp':
				var i;
				for(i=0; i<subpage_list.length; i++){
					var j_c_class = combine_class_with_jquery(subpage_list[i].name_class);
					$(j_c_class).show();
				}
				break;

			case 'auto': 	//bridge mode
				subpage_list.forEach(show_subpages_bridge_troubleshooting);
				break;

			case 'wbridge': //wireless bridge mode
				subpage_list.forEach(show_subpages_bridge_troubleshooting);
				break;
			
			default: 
				console.log("the input ipv4 wan type is incorrect");
				break;
		}
	}
}
*/

///////////////////////////////////////////////////////////
// common check function
///////////////////////////////////////////////////////////

function check_ip(input_ip)
{
	 var ipformat = /^(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$/;
	 if(input_ip.match(ipformat)){
		return true;
	 }
	 else{
		return false;
	 }
}

function check_netmask(input_net_mask)
{
	//based on rfc1878
	//true : in the range
	//false : not in the range
	var vliad_netmask_num = 33;
	var valid_netmask=["128.0.0.0","192.0.0.0","224.0.0.0","240.0.0.0","248.0.0.0","252.0.0.0","254.0.0.0","255.0.0.0",
						"255.128.0.0","255.192.0.0","255.224.0.0","255.240.0.0","255.248.0.0","255.252.0.0","255.254.0.0","255.255.0.0",
						"255.255.128.0","255.255.192.0","255.255.224.0","255.255.240.0","255.255.248.0","255.255.252.0","255.255.254.0","255.255.255.0",
						"255.255.255.128","255.255.255.192","255.255.255.224","255.255.255.240","255.255.255.248","255.255.255.252","255.255.255.254","255.255.255.255"];
	var i = 0;
	for(i=0; i<vliad_netmask_num; i++){
		if(input_net_mask == valid_netmask[i])
			break;
	}
	if(i<33)//0~32
		return true;
	else
		return false;
}
		
function check_strlen(value, min_value, max_value)
{
	//false : in the range
	//true  : not in the range

	if(value.length < min_value || value.length >max_value)
		return true;
	else
		return false;
}

function check_number(value, min_value, max_value)
{
	//false : [value is in the range value~max_value]
	//true  : not number or [value is less than min_value] or [value is greater than min_value] 
	if(isNaN(value))
		return true;
	if(value< min_value || value>max_value)
		return true;
	else
		return false;
}

function check_name(input_data)
{
	var noSpecialCharRegEx = /^[0-9a-zA-Z_\-]+$/;
	if (!noSpecialCharRegEx.test(input_data)) {
		//special char
		return false;
	}
	else{
		//no special char
		return true;
	}
}

function check_name_wo_underline(input_data)
{
	var noSpecialCharRegEx = /^[0-9a-zA-Z\-]+$/;
	if (!noSpecialCharRegEx.test(input_data)) {
		//special char
		return false;
	}
	else{
		//no special char
		return true;
	}
}

function check_ascii(input_data)
{
	var noSpecialCharRegEx =/^[\x00-\x7F]+$/;
	if (!noSpecialCharRegEx.test(input_data)) {
		//special char
		return false;
	}
	else{
		//no special char
		return true;
	}
}

function check_mac(input_data)
{
	var noMacCharRegEx = /^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$/;
	if (!noMacCharRegEx.test(input_data)) {
		//invalid mac address 
		return false;
	}
	else{
		//valid mac address
		return true;
	}
}

function check_mac_single(input_data)
{
	var noSpecialCharRegEx = /^[0-9a-zA-Z]+$/;
	if (!noSpecialCharRegEx.test(input_data)) {
		//special char
		return false;
	}
	else{
		//no special char
		return true;
	}
}

function check_ipv6(input_data)
{
	var ipv6RegEx = /^\s*((([0-9A-Fa-f]{1,4}:){7}([0-9A-Fa-f]{1,4}|:))|(([0-9A-Fa-f]{1,4}:){6}(:[0-9A-Fa-f]{1,4}|((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3})|:))|(([0-9A-Fa-f]{1,4}:){5}(((:[0-9A-Fa-f]{1,4}){1,2})|:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3})|:))|(([0-9A-Fa-f]{1,4}:){4}(((:[0-9A-Fa-f]{1,4}){1,3})|((:[0-9A-Fa-f]{1,4})?:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}))|:))|(([0-9A-Fa-f]{1,4}:){3}(((:[0-9A-Fa-f]{1,4}){1,4})|((:[0-9A-Fa-f]{1,4}){0,2}:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}))|:))|(([0-9A-Fa-f]{1,4}:){2}(((:[0-9A-Fa-f]{1,4}){1,5})|((:[0-9A-Fa-f]{1,4}){0,3}:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}))|:))|(([0-9A-Fa-f]{1,4}:){1}(((:[0-9A-Fa-f]{1,4}){1,6})|((:[0-9A-Fa-f]{1,4}){0,4}:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}))|:))|(:(((:[0-9A-Fa-f]{1,4}){1,7})|((:[0-9A-Fa-f]{1,4}){0,5}:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}))|:)))(%.+)?\s*$/
	if (input_data == "0:0:0:0:0:0:0:0")
		return false;
	
	if (!ipv6RegEx.test(input_data)) {
		return false;
	} else {
		return true;
	}
}

function check_ipv6_prefix(input_data)
{
	var ipv6RegEx = /^\s*((([0-9A-Fa-f]{1,4}:){3}([0-9A-Fa-f]{1,4}|:))|(([0-9A-Fa-f]{1,4}:){2}(:[0-9A-Fa-f]{1,4}|((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3})|:))|(([0-9A-Fa-f]{1,4}:){1}(((:[0-9A-Fa-f]{1,4}){1,2})|:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3})|:))|(:(((:[0-9A-Fa-f]{1,4}){1,3})|((:[0-9A-Fa-f]{1,4}){0,2}:((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}))|:)))(%.+)?\s*$/
	if (!ipv6RegEx.test(input_data)) {
		return false;
	} else {
		return true;
	}
}

function check_ipv4(input_data)
{
	var ipv4RegEx = /^(1\\d{2}|2[0-4]\\d|25[0-4]|[1-9]\\d|[1-9])\\.(1\\d{2}|2[0-4]\\d|25[0-4]|[1-9]\\d|\\d)\\.(1\\d{2}|2[0-4]\\d|25[0-4]|[1-9]\\d|\\d)\\.(1\\d{2}|2[0-4]\\d|25[0-4]|[1-9]\\d|\\d)$/;
	if(!ipv4RegEx.test(input_data)) {
		return false;
	} else {
		return true;
	}
}

function check_conflict_in_network_address(network_address1,prefix1, network_address2,prefix2)
{
	//return value 1 : conflict
	//return value 0 : not conflict
	//input data : 192.168.2.0 or 10.0.0.0
	var network_address_1_array = network_address1.split(".");
	var network_address_2_array = network_address2.split(".");
	var bin_network1 = ip2binary(parseInt(network_address_1_array[0]),parseInt(network_address_1_array[1]),parseInt(network_address_1_array[2]),parseInt(network_address_1_array[3]));
	var bin_network2 = ip2binary(parseInt(network_address_2_array[0]),parseInt(network_address_2_array[1]),parseInt(network_address_2_array[2]),parseInt(network_address_2_array[3]));
	var result_prefix;
	if(parseInt(prefix1) < parseInt(prefix2))
		result_prefix = parseInt(prefix1);
	else
		result_prefix = parseInt(prefix2);
	
	if(strncmp(bin_network1, bin_network2, result_prefix) == 0){
		console.log("ip will be conflict");
		console.log("bin_network1 is "+bin_network1);
		console.log("bin_network2 is "+bin_network2);
		console.log("prefix1 is "+prefix1+", prefix2 is "+prefix2+", result_prefix is "+result_prefix);
		is_conflict = 1;
	}
	else{
		console.log("no ip conflict");
		is_conflict = 0;
	}
	
	return is_conflict;
}

function check_white_space(input_data) {
	var space=/\s/;
	if(!space.test(input_data)) {
		return false;
	} else {
		//Have space
		return true;
	}	
}

function check_email(input_data)
{
	var emailRegEx = /^[a-zA-Z0-9.]{2,63}@[a-zA-Z0-9]{2,63}\.[a-zA-Z]{2,63}(\.[a-zA-Z]{2,63})?$/;
	if (!emailRegEx.test(input_data)) { // aa 
		//console.log("Not email format");
		return false;
	}else{ //aa@email.com
		//console.log("true");
		return true;
	}
}

///////////////////////////////////////////////////////////
// check function for input editor
///////////////////////////////////////////////////////////

function check_function_int(input_id,value_min,value_max,previous_value,message)
{
	//if the value start with 0800, the value will be set to 800
	var select_id = combine_id_with_jquery(input_id);
	var data_str = update_page_content(input_id,"get");
	data_str = data_str.trim();
	if(data_str.length != 0){
		var data = parseInt(update_page_content(input_id,"get"));
		if(check_number(data,value_min,value_max)){
			alert(message);
			update_page_content(input_id,"set",previous_value);
		}
		else{
			update_page_content(input_id,"set",data);
		}
	}
	else {
		update_page_content(input_id,"set","");
	}
}

function check_function_str(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(data.length != 0){
		if(!check_name(data)){
			alert(message);
			update_page_content(input_id,"set",previous_value);
		}
		else{
			update_page_content(input_id,"set",data);
		}
	}
	else{
		update_page_content(input_id,"set","");
	}
}

function check_function_ascii(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(data.length != 0){
		if(!check_ascii(data)){
			alert(message);
			update_page_content(input_id,"set",previous_value);
		}
		else{
			update_page_content(input_id,"set",data);
		}
	}
	else{
		update_page_content(input_id,"set","");
	}
}

function check_function_strlen(input_id,value_min,value_max,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(check_strlen(data,value_min,value_max)){
		alert(message);
		update_page_content(input_id,"set",previous_value);
	}
	else{
		update_page_content(input_id,"set",data);
	}
}

function check_function_mac(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(!check_mac(data)){
		alert(message);
		update_page_content(input_id,"set",previous_value);
	}
	else{
		update_page_content(input_id,"set",data);
	}
}

function check_function_mac_single(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(!check_mac_single(data)){
		alert(message);
		update_page_content(input_id,"set",previous_value);
	}
	else{
		update_page_content(input_id,"set",data);
	}
}

function check_function_check_ipv6(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(!check_ipv6(data)){
		alert(message);
		update_page_content(input_id,"set",previous_value);
	}
	else{
		update_page_content(input_id,"set",data);
	}
}

function check_function_check_ipv6_prefix(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(!check_ipv6_prefix(data)){
		alert(message);
		update_page_content(input_id,"set",previous_value);
	}
	else{
		update_page_content(input_id,"set",data);
	}
}

function check_function_check_ipv4(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	var data = update_page_content(input_id,"get");
	data = data.trim();
	if(!check_ipv4(data)){
		alert(message);
		update_page_content(input_id,"set",previous_value);
	}
	else{
		update_page_content(input_id,"set",data);
	}
}

///////////////////////////////////////////////////////////
// check function for input editor with blur event
///////////////////////////////////////////////////////////

function mount_check_function_int(input_id,value_min,value_max,previous_value,message,trigger)
{
	//if the value start with 0800, the value will be set to 800
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		if(parseInt(current_data) != parseInt(previous_value)){
			check_function_int(input_id,value_min,value_max,previous_value,message);
			if(trigger !== undefined){
				$(select_id).trigger( "change" );
			}
		} else {
			if (isNaN(current_data)) {
				alert(message);
				update_page_content(input_id,"set",previous_value);
			} 
		}
	});
}

function mount_check_function_str(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);

	
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		if(current_data != previous_value){
			check_function_str(input_id,previous_value,message);
		}
	});
}

function mount_check_function_ascii(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		if(current_data != previous_value){
			check_function_ascii(input_id,previous_value,message);
		}
	});
}

function mount_check_function_mac(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		if(current_data != previous_value){
			check_function_mac(input_id,previous_value,message);
		}
	});
}

function mount_check_function_mac_single(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		if(current_data != previous_value){
			check_function_mac_single(input_id,previous_value,message);
		}
	});
}

function mount_check_function_strlen(input_id,value_min,value_max,previous_value,message)
{
	//if the value start with 0800, the value will be set to 800
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		if(current_data != previous_value){
			check_function_strlen(input_id,value_min,value_max,previous_value,message);
		}
	});
}

function mount_check_function_ipv6(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		if(current_data != previous_value){
			check_function_check_ipv6(input_id,previous_value,message);
		}
	});
}

function mount_check_function_ipv6_prefix(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		if(current_data != previous_value){
			check_function_check_ipv6_prefix(input_id,previous_value,message);
		}
	});
}

function mount_check_function_ipv4(input_id,previous_value,message)
{
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		if(current_data != previous_value){
			check_function_check_ipv4(input_id,previous_value,message);
		}
	});
}

function mount_check_input_space(input_id)
{
	var select_id = combine_id_with_jquery(input_id);
	$(select_id).blur(function(){
		var current_data = update_page_content(input_id,"get");
		current_data = current_data.trim();
		update_page_content(input_id,"set",current_data);
	});
}

function convert_password_field_two_items(img_id, input_id, input_id2, action){
	var select_img_id = combine_id_with_jquery(img_id);
	var select_input_id = combine_id_with_jquery(input_id);
	var select_input_id2 = combine_id_with_jquery(input_id2);
	
	if ( action == 'onmouseover' )
	{
		var ua = navigator.userAgent;
		if(ua.indexOf('iPhone') === -1 && ua.indexOf('iPad') === -1 && ua.indexOf('iPod') === -1)
		{
			setTimeout(function(){
				$(select_img_id).attr("src", "img/encrypt_eye.png");
				$(select_input_id).attr("type", "text");
				$(select_input_id2).attr("type", "text");
			},2); // wait 2ms
		}
	}
	else if ( action == 'onmouseout' )
	{
		setTimeout(function(){
			$(select_img_id).attr("src", "img/encrypt_eye2.png");
			$(select_input_id).attr("type", "password");
			$(select_input_id2).attr("type", "password");
		},2); // wait 2ms
	}
	else if ( action == 'onclick' )
	{
		if($(select_img_id).attr("src") == "img/encrypt_eye.png")
			$(select_img_id).attr("src", "img/encrypt_eye2.png");
		else
			$(select_img_id).attr("src", "img/encrypt_eye.png");
		
		if($(select_input_id).attr("type") == "text")
		{
			$(select_input_id).attr("type", "password");
			$(select_input_id2).attr("type", "password");
		}
		else
		{
			$(select_input_id).attr("type", "text");
			$(select_input_id2).attr("type", "text");
		}
	}
	else 
	{
		;
	}
}

function convert_password_field(img_id, input_id, action){
	var select_img_id = combine_id_with_jquery(img_id);
	var select_input_id = combine_id_with_jquery(input_id);
	
	if ( action == 'onmouseover' )
	{
		var ua = navigator.userAgent;
		if(ua.indexOf('iPhone') === -1 && ua.indexOf('iPad') === -1 && ua.indexOf('iPod') === -1)
		{
			setTimeout(function(){
				$(select_img_id).attr("src", "img/encrypt_eye.png");
				$(select_input_id).attr("type", "text");
			},2); // wait 2ms
		}
	}
	else if ( action == 'onmouseout' )
	{
		setTimeout(function(){
			$(select_img_id).attr("src", "img/encrypt_eye2.png");
			$(select_input_id).attr("type", "password");
		},2); // wait 2ms
	}
	else if ( action == 'onclick' )
	{
		if($(select_img_id).attr("src") == "img/encrypt_eye.png")
			$(select_img_id).attr("src", "img/encrypt_eye2.png");
		else
			$(select_img_id).attr("src", "img/encrypt_eye.png");
		
		if($(select_input_id).attr("type") == "text")
			$(select_input_id).attr("type", "password");
		else
			$(select_input_id).attr("type", "text");
	}
	else 
	{
		;
	}
}

function brandlogo_prompt()
{
	// "Please input engineer password:"
	let temp = prompt(language_app.$t('config_conn_wan.str_wan_alert_engineer_password'), "");
	if (temp != null && temp != "") {
		set_superuser_flag(temp);
	}
	window.event.preventDefault();
	
	var pagename = get_current_page_name();
	var current_url = window.location.href ;
	
	if ( (0 == get_superuser_flag()) && (pagename == "set_wan") )
		window.location.href = current_url.replace('set_wan', 'set_lan');
	else
	{
		window.location.href = window.location.href;
		window.location.reload();
	}
}
