ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = LayerKillPrefs

LayerKillPrefs_FILES         = LKRootListController.m LKAppsListController.m
LayerKillPrefs_INSTALL_PATH  = /Library/PreferenceBundles
LayerKillPrefs_FRAMEWORKS    = UIKit
LayerKillPrefs_CFLAGS        = -fobjc-arc
LayerKillPrefs_LDFLAGS       = -Wl,-undefined,dynamic_lookup

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/LayerKill.plist$(ECHO_END)
