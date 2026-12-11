TARGET := iphone:clang:14.5:14.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = AudioToGB
AudioToGB_FILES = $(wildcard Sources/*.m)
AudioToGB_FRAMEWORKS = UIKit Foundation AVFoundation QuartzCore UniformTypeIdentifiers
AudioToGB_FRAMEWORKS = UIKit Foundation WebKit
AudioToGB_CODESIGN_FLAGS = -Sentitlements.plist
AudioToGB_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/application.mk
