# Preferences.framework is missing from the newest SDKs: keep this subproject on 16.5.
TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = CCGridPlusPrefs
CCGridPlusPrefs_FILES = CCGRootListController.m
CCGridPlusPrefs_CFLAGS = -fobjc-arc
CCGridPlusPrefs_FRAMEWORKS = UIKit
CCGridPlusPrefs_PRIVATE_FRAMEWORKS = Preferences FrontBoardServices SpringBoardServices
CCGridPlusPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk
