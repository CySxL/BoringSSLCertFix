#import <CoreFoundation/CoreFoundation.h>
#import <dlfcn.h>
#import <substrate.h>

typedef struct __SecCertificate *SecCertificateRef;
extern SecCertificateRef SecCertificateCreateWithBytes(CFAllocatorRef, const uint8_t *, CFIndex);

static const uint8_t *(*buffer_data)(const void *);
static size_t (*buffer_len)(const void *);

// https://github.com/google/boringssl/blob/44fd7610cb31e1be32736ed9028073f446cc6976/crypto/stack/stack.cc#L31-L34
typedef struct {
    size_t num;
    void **data;
} StackHeader;

static CFArrayRef (*orig_copy_certs)(id, void *);
static CFArrayRef hooked_copy_certs(id ctx, void *certs) {
    if (certs) {
        const StackHeader *stack = (const StackHeader *)certs;
        if (stack->num > 0 && stack->data) {
            const void *leaf = stack->data[0];
            if (leaf) {
                // validate leaf
                SecCertificateRef cert = SecCertificateCreateWithBytes(kCFAllocatorDefault, buffer_data(leaf), (CFIndex)buffer_len(leaf));
                if (!cert) return NULL; // leaf invalid, reject
                CFRelease(cert);
            }
        }
    }
    return orig_copy_certs(ctx, certs);
}

%ctor {
    // iOS 16 loads libboringssl after tweaks, and MSGetImageByName only sees loaded images
    dlopen("/usr/lib/libboringssl.dylib", RTLD_LAZY);

    MSImageRef image = MSGetImageByName("/usr/lib/libboringssl.dylib");
    if (!image) return;

    buffer_data = (const uint8_t *(*)(const void *))MSFindSymbol(image, "_CRYPTO_BUFFER_data");
    buffer_len = (size_t (*)(const void *))MSFindSymbol(image, "_CRYPTO_BUFFER_len");
    void *target = MSFindSymbol(image, "_boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs");

    if (!buffer_data || !buffer_len || !target) return;

    MSHookFunction(target, (void *)hooked_copy_certs, (void **)&orig_copy_certs);
}
