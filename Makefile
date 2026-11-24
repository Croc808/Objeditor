TARGET := iphone:clang:latest:13.0
ARCHS = arm64
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ObjEditor
ObjEditor_FILES = Tweak.xm
ObjEditor_CFLAGS = -fobjc-arc
ObjEditor_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
