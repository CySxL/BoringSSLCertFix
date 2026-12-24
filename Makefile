ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard
export SDKVERSION = 14.5
export PREFIX = $(THEOS)/toolchain/Xcode16.xctoolchain/usr/bin/

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BoringSSLCertFix

BoringSSLCertFix_FILES = Tweak.c
BoringSSLCertFix_CFLAGS = -fobjc-arc
BoringSSLCertFix_LIBRARIES = substrate
BoringSSLCertFix_FRAMEWORKS = CoreFoundation Security
BoringSSLCertFix_USE_MODULES = 0

include $(THEOS)/makefiles/tweak.mk
