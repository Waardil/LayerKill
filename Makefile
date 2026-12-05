THEOS_DEVICE_IP ?= 127.0.0.1
THEOS_DEVICE_PORT ?= 2222

# iOS 15+ deployment, build with whatever SDK Theos finds (16.5 installed)
TARGET := iphone:clang:latest:15.0
ARCHS  := arm64 arm64e

# Rootless by default when THEOS_PACKAGE_SCHEME=rootless is in env.
# Build rootful by leaving THEOS_PACKAGE_SCHEME unset.
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LayerKill

LayerKill_FILES         = Tweak.x
LayerKill_CFLAGS        = -fobjc-arc -Wno-deprecated-declarations
LayerKill_FRAMEWORKS    = UIKit Foundation CoreGraphics QuartzCore
LayerKill_PRIVATE_FRAMEWORKS =

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += layerkillprefs
include $(THEOS_MAKE_PATH)/aggregate.mk

after-install::
	install.exec "killall -9 SpringBoard"
