include $(TOPDIR)/rules.mk

PKG_NAME:=wnc_private
PKG_RELEASE=1

include $(INCLUDE_DIR)/package.mk

define Package/wnc_private
  CATEGORY:=WNC Proprietary
  SUBMENU:=files
  TITLE:=Collections of private files
  DEPENDS:= +libubox +libubus +libuci +libblobmsg-json +libnetfilter-queue +libnfnetlink +librt +libjson-c +libstrophe +libnl-tiny
endef

define Build/Compile
	
endef

define Package/wnc_private/install
	$(CP) $(PKG_BUILD_DIR)/root/* $(1)/
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)/root
	$(CP) ./files/* $(PKG_BUILD_DIR)/root/
endef

$(eval $(call BuildPackage,wnc_private))
