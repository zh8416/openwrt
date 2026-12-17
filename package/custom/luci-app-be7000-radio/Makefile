include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-be7000-radio
PKG_VERSION:=1.0.0
PKG_RELEASE:=4
PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=zh8416
PKGARCH:=all

include $(INCLUDE_DIR)/package.mk

define Package/luci-app-be7000-radio
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=Xiaomi BE7000 dual/tri-band 5 GHz radio mode
  DEPENDS:=+luci-base +rpcd +jshn
  PKGARCH:=all
  CONFFILES:=/etc/config/be7000_radio
endef

define Package/luci-app-be7000-radio/description
  Dual-band / tri-band 5 GHz radio mode switch for Xiaomi BE7000.
  Ported from zh8416/immortalwrt (owrt-ZHrgb-a73). The mode is applied
  before ath12k probe and requires a reboot.
endef

define Package/luci-app-be7000-radio/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null
	exit 0
}
endef

define Build/Prepare
endef

define Build/Compile
endef

define Package/luci-app-be7000-radio/install
	$(INSTALL_DIR) $(1)/etc/config $(1)/etc/init.d
	$(INSTALL_DIR) $(1)/usr/libexec/rpcd
	$(INSTALL_DIR) $(1)/usr/share/luci/menu.d
	$(INSTALL_DIR) $(1)/usr/share/rpcd/acl.d
	$(INSTALL_DIR) $(1)/www/luci-static/resources/view/network
	$(INSTALL_DATA) ./files/etc/config/be7000_radio $(1)/etc/config/
	$(INSTALL_BIN) ./files/etc/init.d/be7000-radio $(1)/etc/init.d/
	$(INSTALL_BIN) ./files/etc/init.d/be7000-radio-late $(1)/etc/init.d/
	$(INSTALL_BIN) ./files/usr/libexec/be7000-radio $(1)/usr/libexec/
	$(INSTALL_BIN) ./files/usr/libexec/rpcd/be7000.radio $(1)/usr/libexec/rpcd/
	$(INSTALL_DATA) ./files/usr/share/luci/menu.d/luci-app-be7000-radio.json $(1)/usr/share/luci/menu.d/
	$(INSTALL_DATA) ./files/usr/share/rpcd/acl.d/luci-app-be7000-radio.json $(1)/usr/share/rpcd/acl.d/
	$(INSTALL_DATA) ./htdocs/luci-static/resources/view/network/be7000-radio.js $(1)/www/luci-static/resources/view/network/
endef

$(eval $(call BuildPackage,luci-app-be7000-radio))
