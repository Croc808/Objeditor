TARGET := iphone:clang:latest:14.0
ARCHS = arm64
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = KickMenu
KickMenu_FILES = KickMenu.xm
KickMenu_CFLAGS = -fobjc-arc -Wno-unused-function
KickMenu_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk
