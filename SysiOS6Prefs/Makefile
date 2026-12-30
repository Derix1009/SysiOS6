TARGET := iphone:clang:12.4:7.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = SysiOS6Prefs
SysiOS6Prefs_FILES = S6RootListController.m
SysiOS6Prefs_FRAMEWORKS = UIKit
SysiOS6Prefs_PRIVATE_FRAMEWORKS = Preferences
SysiOS6Prefs_CFLAGS = -fobjc-arc
SysiOS6Prefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk