#import <CoreFoundation/CoreFoundation.h>
#import <substrate.h>

typedef struct __SecCertificate *SecCertificateRef;
extern SecCertificateRef SecCertificateCreateWithBytes(CFAllocatorRef, const uint8_t *, CFIndex);

static CFArrayRef (*orig_copy_certs)(id, void *);
static int (*sk_num)(const void *);
static void *(*sk_value)(const void *, int);
static const uint8_t *(*buffer_data)(const void *);
static size_t (*buffer_len)(const void *);

static CFArrayRef hooked_copy_certs(id ctx, void *certs) {
    if (certs && sk_num(certs) > 0) {
        void *leaf = sk_value(certs, 0);
        if (leaf) {
            SecCertificateRef cert = SecCertificateCreateWithBytes(
                kCFAllocatorDefault,
                buffer_data(leaf),
                (CFIndex)buffer_len(leaf)
            );
            if (!cert) return NULL;
            CFRelease(cert);
        }
    }
    return orig_copy_certs(ctx, certs);
}

%ctor {
    MSImageRef image = MSGetImageByName("/usr/lib/libboringssl.dylib");
    if (!image) return;

    sk_num = (int (*)(const void *))MSFindSymbol(image, "_sk_num");
    sk_value = (void *(*)(const void *, int))MSFindSymbol(image, "_sk_value");
    buffer_data = (const uint8_t *(*)(const void *))MSFindSymbol(image, "_CRYPTO_BUFFER_data");
    buffer_len = (size_t (*)(const void *))MSFindSymbol(image, "_CRYPTO_BUFFER_len");
    void *target = MSFindSymbol(image, "_boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs");

    if (!sk_num || !sk_value || !buffer_data || !buffer_len || !target) return;

    MSHookFunction(target, (void *)hooked_copy_certs, (void **)&orig_copy_certs);
}
