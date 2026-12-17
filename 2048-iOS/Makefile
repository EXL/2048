# 2048-iOS Theos Makefile
# Contributes to EXL/2048 (https://github.com/EXL/2048)
# Links directly against upstream ../src/2048.c and ../src/2048.h
# Supports iOS 3.0 to 6.1 with iPhoneOS 6.1 SDK (armv7 + armv7s)

export ARCHS = armv7 armv7s
export TARGET = iphone:clang:6.1:3.0

# Optional: Set THEOS_DEVICE_IP to deploy directly via `make package install`
# THEOS_DEVICE_IP = 192.168.1.50
# THEOS_DEVICE_PORT = 22

FINALPACKAGE ?= 1
DEBUG ?= 0

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = 2048

2048_FILES = \
	../src/2048.c \
	main.m \
	AppDelegate.m \
	GameViewController.m \
	BoardView.m \
	SettingsViewController.m

2048_FRAMEWORKS = UIKit Foundation CoreGraphics AudioToolbox

2048_CFLAGS = \
	-I../src \
	-std=c99 \
	-O2 \
	-Wall \
	-Wextra \
	-miphoneos-version-min=3.0

2048_OBJCFLAGS = \
	-I../src \
	-fno-objc-arc \
	-O2 \
	-Wall \
	-Wextra \
	-miphoneos-version-min=3.0 \
	-fvisibility=hidden

2048_LDFLAGS = \
	-miphoneos-version-min=3.0 \
	-Wl,-dead_strip

2048_RESOURCE_DIRS = Resources
2048_INSTALL_PATH = /Applications

include $(THEOS_MAKE_PATH)/application.mk

after-install::
	install.exec "uicache" || true
