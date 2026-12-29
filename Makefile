TARGET := iphone:clang:latest:7.0
ARCHS = arm64 arm64e
# Если собираешь со старым SDK под 32-бит (iPhone 4s/5, iPod 5):
# ARCHS = armv7 arm64 arm64e

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SysiOS6

SysiOS6_FILES = Tweak.x \
Launcher/S6IconManager.m \
Launcher/S6DockView.m \
Launcher/S6HomeView.m \
Launcher/S6LockView.m \
Hooks/UIKitClassic.x \
Hooks/SoundHooks.x

SysiOS6_CFLAGS = -fobjc-arc -I./Launcher -I./Hooks -Wno-deprecated-declarations
SysiOS6_FRAMEWORKS = UIKit CoreGraphics QuartzCore AudioToolbox

include $(THEOS)/makefiles/tweak.mk