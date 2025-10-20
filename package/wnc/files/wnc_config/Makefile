include $(TOPDIR)/rules.mk

PKG_NAME:=wnc_config
PKG_RELEASE=1

include $(INCLUDE_DIR)/package.mk

define Package/wnc_config
  CATEGORY:=WNC Proprietary
  SUBMENU:=files
  TITLE:=Configuration defined by WNC
  DEPENDS:=
endef

define Build/InstallDev
	$(INSTALL_DIR) $(1)/etc/config
	$(CP) $(PKG_BUILD_DIR)/configs/* $(1)/etc/config/
endef

define Package/wnc_config/install
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_DIR) $(1)/etc/hotplug.d
	$(INSTALL_DIR) $(1)/etc/hotplug.d/iface
	$(CP) $(PKG_BUILD_DIR)/configs/* $(1)/etc/config/
	#$(INSTALL_BIN) $(PKG_BUILD_DIR)/init/wireless.init $(1)/etc/init.d/wireless
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/init/uproxyd.init $(1)/etc/init.d/uproxyd
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/init/link_mgr.init $(1)/etc/init.d/link_mgr
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/init/file_sharing.init $(1)/etc/init.d/file_sharing
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/init/proprietary.init $(1)/etc/init.d/proprietary
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/hotplug/ip-conflict-detection.hotplug $(1)/etc/hotplug.d/iface/30-ip-conflict-detection
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/hotplug/igmpproxy.hotplug $(1)/etc/hotplug.d/iface/40-igmpproxy
endef

Build/Compile=true

$(eval $(call BuildPackage,wnc_config))
