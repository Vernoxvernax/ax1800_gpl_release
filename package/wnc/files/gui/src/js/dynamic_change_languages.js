//////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// after the html get ready, we will get the device language from device setting
// we only changhe the locale in i18n content with string value
// valid: option is 
// 		English(en), German(de), 
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////

var language_i18n;
var language_app;

var language_mapping_table=[
	{brower_language:"af",           mapping_language:"en"},
	{brower_language:"sq",           mapping_language:"en"},
	{brower_language:"ar",           mapping_language:"en"},
	{brower_language:"ar-SA",        mapping_language:"en"},
	{brower_language:"ar-IQ",        mapping_language:"en"},
	{brower_language:"ar-EG",        mapping_language:"en"},
	{brower_language:"ar-LY",        mapping_language:"en"},
	{brower_language:"ar-DZ",        mapping_language:"en"},
	{brower_language:"ar-MA",        mapping_language:"en"},
	{brower_language:"ar-TN",        mapping_language:"en"},
	{brower_language:"ar-OM",        mapping_language:"en"},
	{brower_language:"ar-YE",        mapping_language:"en"},
	{brower_language:"ar-SY",        mapping_language:"en"},
	{brower_language:"ar-JO",        mapping_language:"en"},
	{brower_language:"ar-LB",        mapping_language:"en"},
	{brower_language:"ar-KW",        mapping_language:"en"},
	{brower_language:"ar-AE",        mapping_language:"en"},
	{brower_language:"ar-BH",        mapping_language:"en"},
	{brower_language:"ar-QA",        mapping_language:"en"},
	{brower_language:"eu",           mapping_language:"en"},
	{brower_language:"bg",           mapping_language:"en"},
	{brower_language:"be",           mapping_language:"en"},
	{brower_language:"ca",           mapping_language:"en"},
	{brower_language:"zh-Hans",      mapping_language:"en"},
	{brower_language:"zh-CN",        mapping_language:"en"},
	{brower_language:"zh-SG",        mapping_language:"en"},
	{brower_language:"zh-Hans-cn",   mapping_language:"en"},
	{brower_language:"zh-Hans-sg",   mapping_language:"en"},
	{brower_language:"zh-Hant",      mapping_language:"en"},
	{brower_language:"zh-HK",        mapping_language:"en"},
	{brower_language:"zh-mo",        mapping_language:"en"},
	{brower_language:"zh-TW",        mapping_language:"en"},
	{brower_language:"zh-hant-hk",   mapping_language:"en"},
	{brower_language:"zh-hant-mo",   mapping_language:"en"},
	{brower_language:"zh-hant-tw",   mapping_language:"en"},
	{brower_language:"hr",           mapping_language:"en"},
	{brower_language:"cs",           mapping_language:"en"},
	{brower_language:"da",           mapping_language:"en"},
	{brower_language:"da-dk",        mapping_language:"en"},
	{brower_language:"nl",           mapping_language:"nl"},
	{brower_language:"nl-BE",        mapping_language:"nl"},
	{brower_language:"nl-nl",        mapping_language:"nl"},
	{brower_language:"en",           mapping_language:"en"},
	{brower_language:"en-US",        mapping_language:"en"},
	{brower_language:"en-EG",        mapping_language:"en"},
	{brower_language:"en-AU",        mapping_language:"en"},
	{brower_language:"en-GB",        mapping_language:"en"},
	{brower_language:"en-CA",        mapping_language:"en"},
	{brower_language:"en-NZ",        mapping_language:"en"},
	{brower_language:"en-IE",        mapping_language:"en"},
	{brower_language:"en-ZA",        mapping_language:"en"},
	{brower_language:"en-JM",        mapping_language:"en"},
	{brower_language:"en-BZ",        mapping_language:"en"},
	{brower_language:"en-TT",        mapping_language:"en"},
	{brower_language:"et",           mapping_language:"en"},
	{brower_language:"fo",           mapping_language:"en"},
	{brower_language:"fa",           mapping_language:"en"},
	{brower_language:"fi",           mapping_language:"en"},
	{brower_language:"fr",           mapping_language:"en"},
	{brower_language:"fr-FR",        mapping_language:"en"},
	{brower_language:"fr-BE",        mapping_language:"en"},
	{brower_language:"fr-CA",        mapping_language:"en"},
	{brower_language:"fr-CH",        mapping_language:"en"},
	{brower_language:"fr-LU",        mapping_language:"en"},
	{brower_language:"fr-015",       mapping_language:"en"},
	{brower_language:"fr-cd",        mapping_language:"en"},
	{brower_language:"fr-ci",        mapping_language:"en"},
	{brower_language:"fr-cm",        mapping_language:"en"},
	{brower_language:"fr-ht",        mapping_language:"en"},
	{brower_language:"fr-ma",        mapping_language:"en"},
	{brower_language:"fr-mc",        mapping_language:"en"},
	{brower_language:"fr-ml",        mapping_language:"en"},
	{brower_language:"fr-re",        mapping_language:"en"},
	{brower_language:"frc-latn",     mapping_language:"en"},
	{brower_language:"fr-155",       mapping_language:"en"},
	{brower_language:"fr-029",       mapping_language:"en"},
	{brower_language:"fr-021",       mapping_language:"en"},
	{brower_language:"fr-011",       mapping_language:"en"},
	{brower_language:"gd",           mapping_language:"en"},
	{brower_language:"gd-IE",        mapping_language:"en"},
	{brower_language:"de",           mapping_language:"de"},
	{brower_language:"de-DE",        mapping_language:"de"},
	{brower_language:"de-CH",        mapping_language:"de"},
	{brower_language:"de-AT",        mapping_language:"de"},
	{brower_language:"de-LU",        mapping_language:"de"},
	{brower_language:"de-LI",        mapping_language:"de"},
	{brower_language:"el",           mapping_language:"en"},
	{brower_language:"he",           mapping_language:"en"},
	{brower_language:"hi",           mapping_language:"en"},
	{brower_language:"hu",           mapping_language:"en"},
	{brower_language:"is",           mapping_language:"en"},
	{brower_language:"id",           mapping_language:"en"},
	{brower_language:"it",           mapping_language:"en"},
	{brower_language:"it-CH",        mapping_language:"en"},
	{brower_language:"it-IT",        mapping_language:"en"},
	{brower_language:"ja",           mapping_language:"en"},
	{brower_language:"ja-jp",        mapping_language:"en"},
	{brower_language:"ko",           mapping_language:"en"},
	{brower_language:"lv",           mapping_language:"en"},
	{brower_language:"lt",           mapping_language:"en"},
	{brower_language:"mk",           mapping_language:"en"},
	{brower_language:"mt",           mapping_language:"en"},
	{brower_language:"no",           mapping_language:"en"},
	{brower_language:"nb",           mapping_language:"en"},
	{brower_language:"pl",           mapping_language:"pl"},
	{brower_language:"pl-pl",        mapping_language:"pl"},
	{brower_language:"pt-BR",        mapping_language:"en"},
	{brower_language:"pt",           mapping_language:"en"},
	{brower_language:"pt-PT",        mapping_language:"en"},
	{brower_language:"rm",           mapping_language:"en"},
	{brower_language:"ro",           mapping_language:"en"},
	{brower_language:"ro-MO",        mapping_language:"en"},
	{brower_language:"ru",           mapping_language:"en"},
	{brower_language:"ru-MI",        mapping_language:"en"},
	{brower_language:"ru-ru",        mapping_language:"en"},
	{brower_language:"sz",           mapping_language:"en"},
	{brower_language:"sr",           mapping_language:"en"},
	{brower_language:"sk",           mapping_language:"en"},
	{brower_language:"sl",           mapping_language:"en"},
	{brower_language:"sb",           mapping_language:"en"},
	{brower_language:"es",           mapping_language:"en"},
	{brower_language:"es-ES",        mapping_language:"en"},
	{brower_language:"es-US",        mapping_language:"en"},
	{brower_language:"es-019",       mapping_language:"en"},
	{brower_language:"es-419",       mapping_language:"en"},
	{brower_language:"es-AR",        mapping_language:"en"},
	{brower_language:"es-GT",        mapping_language:"en"},
	{brower_language:"es-CR",        mapping_language:"en"},
	{brower_language:"es-PA",        mapping_language:"en"},
	{brower_language:"es-DO",        mapping_language:"en"},
	{brower_language:"es-MX",        mapping_language:"en"},
	{brower_language:"es-VE",        mapping_language:"en"},
	{brower_language:"es-CO",        mapping_language:"en"},
	{brower_language:"es-PE",        mapping_language:"en"},
	{brower_language:"es-EC",        mapping_language:"en"},
	{brower_language:"es-CL",        mapping_language:"en"},
	{brower_language:"es-UY",        mapping_language:"en"},
	{brower_language:"es-PY",        mapping_language:"en"},
	{brower_language:"es-BO",        mapping_language:"en"},
	{brower_language:"es-SV",        mapping_language:"en"},
	{brower_language:"es-HN",        mapping_language:"en"},
	{brower_language:"es-NI",        mapping_language:"en"},
	{brower_language:"es-PR",        mapping_language:"en"},
	{brower_language:"sx",           mapping_language:"en"},
	{brower_language:"sv",           mapping_language:"en"},
	{brower_language:"sv-FI",        mapping_language:"en"},
	{brower_language:"sv-se",        mapping_language:"en"},
	{brower_language:"th",           mapping_language:"en"},
	{brower_language:"th-th",        mapping_language:"en"},
	{brower_language:"ts",           mapping_language:"en"},
	{brower_language:"tn",           mapping_language:"en"},
	{brower_language:"tr",           mapping_language:"en"},
	{brower_language:"tr-tr",        mapping_language:"en"},
	{brower_language:"uk",           mapping_language:"en"},
	{brower_language:"ur",           mapping_language:"en"},
	{brower_language:"ve",           mapping_language:"en"},
	{brower_language:"vi",           mapping_language:"en"},
	{brower_language:"vi-vn",        mapping_language:"en"},
	{brower_language:"xh",           mapping_language:"en"},
	{brower_language:"ji",           mapping_language:"en"},
	{brower_language:"zu",           mapping_language:"en"}
];

var auto_timezone_table=[
	{select_value:"-12 1 0"		,target_value:"Pacific/Kwajalein"		},//0
	{select_value:"-11 1 0"		,target_value:"Pacific/Midway"			},
	{select_value:"-10 1 0"		,target_value:"Pacific/Honolulu"		},
	{select_value:"-09 1 1"		,target_value:"Pacific/Gambier"			},
	{select_value:"-08 1 1"		,target_value:"Pacific/Pitcairn"		},
	{select_value:"-07 1 0"		,target_value:"America/Phoenix"			},
	{select_value:"-07 2 1"		,target_value:"America/Phoenix"			},
	{select_value:"-06 1 6"		,target_value:"America/Belize"			},
	{select_value:"-06 2 1"		,target_value:"America/Belize"			},
	{select_value:"-05 1 0"		,target_value:"America/Panama"			},
	{select_value:"-05 2 1"		,target_value:"America/Panama"			},//10
	{select_value:"-04 1 0"		,target_value:"America/La_Paz"			},
	{select_value:"-04 2 1"		,target_value:"America/Montserrat"		},
	{select_value:"-03.5 1 1"	,target_value:"America/Grand_Turk"		},
	{select_value:"-03 1 0"		,target_value:"America/Guyana"			},
	{select_value:"-03 2 1"		,target_value:"America/Sao_Paulo"		},
	{select_value:"-02 1 2"		,target_value:"America/Noronha"			},
	{select_value:"-01 1 2"		,target_value:"Atlantic/Cape_Verde"		},
	{select_value:"+00 1 0"		,target_value:"Africa/Banjul"			},
	{select_value:"+00 2 2"		,target_value:"America/Danmarkshavn"	},
	{select_value:"+01 1 0"		,target_value:"Africa/Tunis"			},//20
	{select_value:"+01 2 2"		,target_value:"Africa/Tunis"			},
	{select_value:"+02 1 0"		,target_value:"Africa/Johannesburg"		},
	{select_value:"+02 2 2"		,target_value:"Cairo"					},
	{select_value:"+03 1 0"		,target_value:"Asia/Amman"				},
	{select_value:"+04 1 0"		,target_value:"Asia/Yerevan"			},
	{select_value:"+05 1 0"		,target_value:"Asia/Karachi"			},
	{select_value:"+05.5 1 0"	,target_value:"Asia/Kolkata"			},
	{select_value:"+06 1 0"		,target_value:"Asia/Dhaka"				},
	{select_value:"+07 1 0"		,target_value:"Asia/Bangkok"			},
	{select_value:"+08 1 0"		,target_value:"Asia/Hong_Kong"			},//30
	{select_value:"+08 2 0"		,target_value:"Asia/Taipei"				},
	{select_value:"+09 1 0"		,target_value:"Asia/Tokyo"				},
	{select_value:"+10 1 0"		,target_value:"Pacific/Guam"			},
	{select_value:"+10 2 4"		,target_value:"Australia/Sydney"		},
	{select_value:"+11 1 0"		,target_value:"Pacific/Guadalcanal"		},
	{select_value:"+12 1 0"		,target_value:"Pacific/Tarawa"			},
	{select_value:"undefined"	,target_value:"Pacific/Tarawa"			}
];

function get_device_fw_version()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"get_device_fw","page":pagename});
	var default_image_version = '1.0.00';
	var current_fw_version = '1.0.00';
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		async: false,
		success: function(resp, status, xhr) {
			console.log("get fw version success");
			current_fw_version = resp.Information.current_fw_version;
		},
		error: function() {
			console.log("get fw version error");
			current_fw_version = default_image_version;
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 60
	});

	return current_fw_version;
}

function get_device_wan_type()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"get_device_wan_mode","page":pagename});
	var default_wan = 'dhcp';
	var current_wan = 'dhcp';
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		async: false,
		success: function(resp, status, xhr) {
			console.log("get wan type success");
			current_wan = resp.Information.current_wan_mode;
		},
		error: function() {
			console.log("get wan type error");
			current_wan = default_wan;
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 60
	});

	return current_wan;
}

function get_token()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"check_csrf_token","page":pagename});
	var default_token = '0';
	var get_token = '1';
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		async: false,
		success: function(resp, status, xhr) {
			if(resp.result == "success")
				get_token = resp.Information.csrf_token;
			else
				get_token = default_token;
		},
		error: function() {
			get_token = default_token;
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 60
	});

	return get_token;
}

function get_device_model()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"get_device_model","page":pagename});
	var default_model = '5G Box Outdoor - inside';
	var current_model = '5G Box Outdoor - inside';
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		async: false,
		success: function(resp, status, xhr) {
			console.log("get device model success");
			current_model = resp.Information.device_model;
		},
		error: function() {
			console.log("get device model error");
			current_model = default_model;
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 60
	});

	return current_model;
}

function get_device_modelNumber()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"get_device_modelNumber","page":pagename});
	var default_modelNumber = 'AX1800';
	var current_modelNumber = 'AX1800';
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		async: false,
		success: function(resp, status, xhr) {
			console.log("get device model Number success");
			current_modelNumber = resp.Information.device_modelNumber;
		},
		error: function() {
			console.log("get device model Number error");
			current_modelNumber = default_modelNumber;
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 60
	});

	return current_modelNumber;
}

function modify_device_language(input_dut_language)
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"set_device_language","page":pagename,"dut_language":input_dut_language});
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		async: false,
		success: function(resp, status, xhr) {
			console.log("set init language success");
		},
		error: function() {
			console.log("set init language error");
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 60
	});
}

function get_device_language()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"get_device_lang","page":pagename});
	//console.log(data);
	var default_language = 'en';
	var setting_language = 'en';
	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		data: data,
		async: false,
		success: function(resp, status, xhr) {
			console.log("get language success");
			setting_language = resp.Information.setting_language;
		},
		error: function() {
			console.log("get language error");
			setting_language = default_language;
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 60
	});

	return setting_language;
}

function mount_language()
{
	//set the page content by devcie setting language
/*
	var device_language = 'English';
	var i18n = new VueI18n({
	  locale: device_language,
	  messages,
	});
	new Vue({ i18n }).$mount('#language_setting');
*/
	//compatible with ie browser...., change the code by following

	//var device_language = 'en';
	var device_language = get_device_language();
	language_i18n = new VueI18n({
		locale: device_language,
		messages: messages
	});
	language_app = new Vue({
		el: '#language_setting',
		i18n : language_i18n
	});
}

function set_superuser_flag(input_text)
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"set_superuser","page":pagename,"user_input_text":input_text});

	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		async: false,
		data: data,
		success: function(resp, status, xhr) {
			console.log("[set_superuser_flag]input_text="+input_text);
		},
		error: function() {
			console.log("set_superuser_flag error");
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 70*1000
	});

	return true;
}

function get_superuser_flag()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"get_superuser","page":pagename});

	var superuser_status = "0";

	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		async: false,
		data: data,
		success: function(resp, status, xhr) {
			//console.log("[get_superuser_flag]superuser_status="+superuser_status);
			superuser_status = resp.Information.superuser_status;
		},
		error: function() {
			console.log("get_superuser_flag error");
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 70*1000
	});

	return superuser_status;
}

function get_feature_list()
{
	var pagename = get_current_page_name();
	var data = JSON.stringify({"action":"get_feature_list","page":pagename});

	var resp_data = false;

	$.ajax({
		type: 'POST',
		url: 'cgi-bin/portal.cgi',
		async: false,
		data: data,
		success: function(resp, status, xhr) {
			//console.log("[get_superuser_flag]superuser_status="+superuser_status);
			resp_data = resp;
		},
		error: function() {
			console.log("feature_list error");
		},
		contentType: 'application/json',
		dataType: 'json',
		timeout: 70*1000
	});

	return resp_data;
}

$(function() {
	//update the logo link url and brandlogo CSS
	var current_modelNumber = get_device_modelNumber();
	if (current_modelNumber == "AX1800")
	{
		$(".c_left_top_logo > a").attr("href", "https://www.magenta.at/");
		$(".c_button_model").html("Magenta");

		$(".brandlogo").css("background-image", "url(../img/t-mobile_w.svg)");
		$(".brandlogo").css("background-size", "auto");
		$("#img_logo").css("background-image", "url(../img/t-mobile.svg)");
		$(".logo-form").css("background-image", "url(../img/t-mobile.svg)");
		//$(".logo-form").css("background", "transparent url(../img/t-mobile.svg) no-repeat 0");
		//$(".logo-form").css("background-size", "40%");
	}
	else if (current_modelNumber == "AX1800_PL")
	{
		$(".c_left_top_logo > a").attr("href", "https://www.t-mobile.pl/");
		$(".c_button_model").html("T-Mobile");

		$(".brandlogo").css("background-image", "url(../img/t-mobile_w.svg)");
		$(".brandlogo").css("background-size", "auto");
		$("#img_logo").css("background-image", "url(../img/t-mobile.svg)");
		$(".logo-form").css("background-image", "url(../img/t-mobile.svg)");
		//$(".logo-form").css("background", "transparent url(../img/t-mobile.svg) no-repeat 0");
		//$(".logo-form").css("background-size", "40%");
	}
	else if (current_modelNumber == "AX1800_DE")
	{
		$(".c_left_top_logo > a").attr("href", "https://www.t-mobile.de/");
		$(".c_button_model").html("T-Mobile");

		$(".brandlogo").css("background-image", "url(../img/t-mobile_w.svg)");
		$(".brandlogo").css("background-size", "auto");
		$("#img_logo").css("background-image", "url(../img/t-mobile.svg)");
		$(".logo-form").css("background-image", "url(../img/t-mobile.svg)");
		//$(".logo-form").css("background", "transparent url(../img/t-mobile.svg) no-repeat 0");
		//$(".logo-form").css("background-size", "40%");
	}
	else if (current_modelNumber == "AX1800_NL")
	{
		$(".c_left_top_logo > a").attr("href", ""); //https://www.t-mobile.nl/
		$(".c_button_model").html("");

		$(".brandlogo").css("background-image", "url(../img/hidden_logo.svg)");
		$(".brandlogo").css("background-size", "auto");
		$("#img_logo").css("background-image", "");
		$(".logo-form").css("background-image", "");
		//$(".logo-form").css("background", "transparent url(../img/t-mobile.svg) no-repeat 0");
		//$(".logo-form").css("background-size", "40%");
	}
	else if (current_modelNumber == "AX1800_A1")
	{
		$(".c_left_top_logo > a").attr("href", "https://www.wnc.com.tw/");
		$(".c_button_model").html("WNC");

		$(".brandlogo").css("background-image", "");
		$(".brandlogo").css("background-size", "auto");
		$("#img_logo").css("background-image", "");
		$(".logo-form").css("background-image", "");
		//$(".logo-form").css("background", "transparent url(../img/t-mobile.svg) no-repeat 0");
		//$(".logo-form").css("background-size", "40%");
	}
	else
	{
		$(".c_left_top_logo > a").attr("href", "");
		$(".c_button_model").html("");

		$(".brandlogo").css("background-image", "");
		$(".brandlogo").css("background-size", "");
		$("#img_logo").css("background-image", "");
		$(".logo-form").css("background", "");
		$(".logo-form").css("background-size", "");
	}


	//update the language
	mount_language();

	//update the fw version
	var get_current_fw_version = get_device_fw_version();
	$("#id_common_device_fw_version").text(get_current_fw_version);

	//update the csrf_token
	if(document.getElementById('id_csrf_token_value') !== null){
		var  token_value = get_token();
		if(0 != token_value)
			update_page_content('id_csrf_token_value','set' , token_value);
	}

	//update the menu by wan type
	var get_current_wan = get_device_wan_type();
	console.log(get_current_wan);

	// Terry, checking superuser
	var get_superuser = get_superuser_flag();
	console.log("superuser="+get_superuser);

	var resp_data = get_feature_list();
	var feature_list = resp_data.Information.feature_list;
	console.log("feature_list=" + feature_list);

	var current_model = get_device_model();
	$("#id_index_router_module").text(current_model);

	show_top_menu(get_current_wan, get_superuser);
	show_configuration_left_menu(get_current_wan, get_superuser, feature_list);
	//show_shooting_left_menu(get_current_wan);

	//hook the gui menu button event for moobile layout
	$('.c_page_menuButton').on('click', function () {
		$('.left-menu').toggleClass('open');
	});

	var current_page_name = get_current_page_name();
	var page_title=$('.submenu-link a[href="' + current_page_name +'.html"]').text();
	$(document).prop('title', page_title);
});
