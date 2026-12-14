TARGET := iphone:clang:latest:14.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SpotCC
SpotCC_FILES = Tweak.xm
SpotCC_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
SpotCC_FRAMEWORKS = Foundation UIKit
SpotCC_LIBRARIES = substrate
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS_MAKE_PATH)/tweak.mk
