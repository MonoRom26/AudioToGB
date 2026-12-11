TARGET := iphone:clang:14.5:14.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = AudioToGB
AudioToGB_FILES = $(wildcard Sources/*.swift)
AudioToGB_FRAMEWORKS = UIKit SwiftUI Foundation AVFoundation UniformTypeIdentifiers
AudioToGB_CODESIGN_FLAGS = -Sentitlements.plist
AudioToGB_SWIFTFLAGS = -target arm64-apple-ios14.0 -resource-dir $(THEOS)/toolchain/linux/iphone/lib/swift

include $(THEOS_MAKE_PATH)/application.mk
