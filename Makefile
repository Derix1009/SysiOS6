TARGET := iphone:clang:12.4:7.0
ARCHS = arm64

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SysiOS6

SysiOS6_FILES = Tweak.x \
Launcher/S6IconManager.m \
Launcher/S6DockView.m \
Launcher/S6HomeView.m \
Launcher/S6LockView.m \
Launcher/S6NotificationCenterView.m \
Hooks/UIKitClassic.x \
Hooks/SoundHooks.x \
Hooks/KeyboardClassic.x \
Hooks/StatusBarClassic.x \
Hooks/SiriClassic.x

SysiOS6_CFLAGS = -fobjc-arc -Wno-unguarded-availability-new -I./Launcher -I./Hooks -Wno-deprecated-declarations -Wno-unused-variable
SysiOS6_FRAMEWORKS = UIKit CoreGraphics QuartzCore AudioToolbox AVFoundation

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += SysiOS6Prefs
include $(THEOS_MAKE_PATH)/aggregate.mk

before-package::
chmod 644 "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/SysiOS6.plist"
$(THEOS)/toolchain/linux/iphone/bin/ldid -S "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/SysiOS6.dylib"
if [ -f "$(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/SysiOS6.plist" ]; then \
chmod 644 "$(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/SysiOS6.plist"; \
fi
if [ -f "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/SysiOS6Prefs.bundle/SysiOS6Prefs" ]; then \
$(THEOS)/toolchain/linux/iphone/bin/ldid -S "$(THEOS_STAGING_DIR)/Library/PreferenceBundles/SysiOS6Prefs.bundle/SysiOS6Prefs"; \
fi
chmod 755 "$(THEOS_STAGING_DIR)/DEBIAN/postinst" "$(THEOS_STAGING_DIR)/DEBIAN/postrm" 2>/dev/null || true