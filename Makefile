TARGET := iphone:clang:latest:12.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BoringSSLCertFix

BoringSSLCertFix_FILES = Tweak.x
BoringSSLCertFix_CFLAGS = -fobjc-arc
BoringSSLCertFix_FRAMEWORKS = CoreFoundation Security

include $(THEOS)/makefiles/tweak.mk
