include $(TOPDIR)/rules.mk

PKG_NAME:=wnc_shell
PKG_RELEASE=1

include $(INCLUDE_DIR)/package.mk

define Package/wnc_shell
  CATEGORY:=WNC Proprietary
  SUBMENU:=files
  TITLE:=Collections of shell script
  DEPENDS:=
endef

define Build/InstallDev
	$(INSTALL_DIR) $(1)/sbin/
	$(CP) $(PKG_BUILD_DIR)/*.sh $(1)/sbin/
endef

define Package/wnc_shell/install
	$(INSTALL_DIR) $(1)/sbin/
	$(CP) $(PKG_BUILD_DIR)/*.sh $(1)/sbin/
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/devinfo $(1)/sbin/
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) ./src/* $(PKG_BUILD_DIR)/
endef

$(eval $(call BuildPackage,wnc_shell))
