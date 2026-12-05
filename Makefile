TARGET := iphone:clang:latest:18.0
ARCHS = arm64 arm64e
# Rootless by default; "make package FINALPACKAGE=1 ROOTFUL=1" builds the rootful package.
ifneq ($(ROOTFUL),1)
THEOS_PACKAGE_SCHEME = rootless
endif

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = CCGridPlus
CCGridPlus_FILES = Tweak.x
CCGridPlus_CFLAGS = -fobjc-arc
CCGridPlus_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk

# Files under layout/ may use @PREFIX@: /var/jb when rootless, nothing when rootful.
before-package::
	@grep -rl "@PREFIX@" "$(THEOS_STAGING_DIR)" | xargs perl -pi -e 's#\@PREFIX\@#$(THEOS_PACKAGE_INSTALL_PREFIX)#g' || true

after-install::
	install.exec "aic respring 2>/dev/null || respring 2>/dev/null || sbreload"
