include $(TOPDIR)/rules.mk

PKG_NAME:=gui
PKG_RELEASE=1

include $(INCLUDE_DIR)/package.mk

define Package/gui
  CATEGORY:=WNC Proprietary
  SUBMENU:=files
  TITLE:=Collections of GUI
  DEPENDS:=
endef

define Build/InstallDev
	$(INSTALL_DIR) $(1)/www
	$(INSTALL_DIR) $(1)/www/assets
	$(INSTALL_DIR) $(1)/www/img
	$(INSTALL_DIR) $(1)/www/cgi-bin
	$(INSTALL_DIR) $(1)/www/js
	$(INSTALL_DIR) $(1)/www/css
	$(INSTALL_DIR) $(1)/www/generic_css
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/*.html $(1)/www/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/assets/* $(1)/www/assets/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/css/* $(1)/www/css/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/generic_css/* $(1)/www/generic_css/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/img/* $(1)/www/img/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/js/* $(1)/www/js/
ifneq ($(strip $(ENABLE_ENGINEER_MODE)), y)
	rm -f $(PKG_BUILD_DIR)/set_cwmp.html
	rm -f $(1)/www/set_cwmp.html
endif
endef

define Package/gui/install
	$(INSTALL_DIR) $(1)/www
	$(INSTALL_DIR) $(1)/www/assets
	$(INSTALL_DIR) $(1)/www/img
	$(INSTALL_DIR) $(1)/www/cgi-bin
	$(INSTALL_DIR) $(1)/www/js
	$(INSTALL_DIR) $(1)/www/css
	$(INSTALL_DIR) $(1)/www/generic_css
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/*.html $(1)/www/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/assets/* $(1)/www/assets/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/css/* $(1)/www/css/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/generic_css/* $(1)/www/generic_css/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/img/* $(1)/www/img/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/js/* $(1)/www/js/
ifneq ($(strip $(ENABLE_ENGINEER_MODE)), y)
	rm -f $(PKG_BUILD_DIR)/set_cwmp.html
	rm -f $(1)/www/set_cwmp.html
endif
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) -rf ./src/* $(PKG_BUILD_DIR)/
endef

$(eval $(call BuildPackage,gui))
