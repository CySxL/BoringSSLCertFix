ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard
TARGET := iphone:clang:16.5:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BoringSSLCertFix

BoringSSLCertFix_FILES = Tweak.x
BoringSSLCertFix_CFLAGS = -fobjc-arc
BoringSSLCertFix_LIBRARIES = substrate
BoringSSLCertFix_FRAMEWORKS = CoreFoundation Security
BoringSSLCertFix_USE_MODULES = 0

include $(THEOS)/makefiles/tweak.mk
