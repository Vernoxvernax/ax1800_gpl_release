include $(TOPDIR)/rules.mk

PKG_NAME:=mtk_private
PKG_RELEASE=1

include $(INCLUDE_DIR)/package.mk

define Package/mtk_private
  CATEGORY:=MTK Proprietary
  SUBMENU:=files
  TITLE:=Collections of private files
  DEPENDS:= +libnl-tiny +kmod-ata-core +kmod-ata-ahci-mtk +kmod-mmc
endef

define Build/Compile
	
endef

define Package/mtk_private/install
	$(CP) $(PKG_BUILD_DIR)/root/* $(1)/
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)/root
	$(CP) ./files/* $(PKG_BUILD_DIR)/root/
endef

$(eval $(call BuildPackage,mtk_private))
