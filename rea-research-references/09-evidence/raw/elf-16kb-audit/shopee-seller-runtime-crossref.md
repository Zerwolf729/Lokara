# Runtime-vs-static cross-reference — shopee-seller

Generated: 2026-12-16T12:18:38.334Z
Runtime log: `09-evidence/runtime-logs/seller-lib-load-20261216.log`
Static audit: `09-evidence/raw/elf-16kb-audit/shopee-seller.json`

## Scope

Libraries named in the runtime log that are also present in the static
arm64 ELF audit, split into RELRO-non-compliant and compliant sets.
System libraries not shipped by the application are listed separately.

## Summary

| Metric | Count |
|---|---:|
| Application libraries observed loaded | 17 |
| Of those, RELRO non-compliant | 8 |
| Of those, RELRO compliant | 9 |
| Non-application libraries observed (not audited) | 35 |
| Application libraries audited statically but not observed loaded | 142 |

## Loaded and RELRO non-compliant

| Library | Relro status | Detail |
|---|---|---|
| libNornTarget.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x5000 % 0x4000 != 0 and LOAD end 0x49f8 != RELRO end; writable data follows RELRO in the same page |
| libbytehook.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x12000 % 0x4000 != 0 and LOAD end 0x11dd8 != RELRO end; writable data follows RELRO in the same page |
| libkef.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x25000 % 0x4000 != 0 and LOAD end 0x24180 != RELRO end; writable data follows RELRO in the same page |
| liblogger.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x5000 % 0x4000 != 0 and LOAD end 0x4a50 != RELRO end; writable data follows RELRO in the same page |
| liblooper.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x27000 % 0x4000 != 0 and LOAD end 0x26588 != RELRO end; writable data follows RELRO in the same page |
| libnative-crash.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x37000 % 0x4000 != 0 and LOAD end 0x360e8 != RELRO end; writable data follows RELRO in the same page |
| libreflect.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x6000 % 0x4000 != 0 and LOAD end 0x5bc8 != RELRO end; writable data follows RELRO in the same page |
| libshadowhook.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x17000 % 0x4000 != 0 and LOAD end 0x16c68 != RELRO end; writable data follows RELRO in the same page |

## Loaded and RELRO compliant

- libc++_shared.so (ALIGNED)
- libmarsxlog.so (ALIGNED)
- libmessagedigestwrapper.so (ALIGNED)
- libmmcxlog.so (ALIGNED)
- libmmkv.so (ALIGNED)
- libshook.so (ALIGNED)
- libshpssdk.so (ALIGNED)
- libspxlog.so (ALIGNED)
- libun7zip.so (ALIGNED)

## Non-application libraries observed

- amidi.so
- ibOpenMAXAL.so
- libEGL.so
- libGLESv1_CM.so
- libGLESv2.so
- libGLESv3.so
- libOpenSLES.so
- libRS.so
- libaaudio.so
- libandroid.so
- libbinder_ndk.so
- libc.so
- libcamera2ndk.so
- libdl.so
- libframework-connectivity-tiramisu-jni.so
- libicu_jni.so
- libicui18n.so
- libicuuc.so
- libjavacore.so
- libjnigraphics.so
- liblog.so
- libm.so
- libmediandk.so
- libmonkey_jni.so
- libnativehelper.so
- libnativewindow.so
- liboemcrypto.so
- libopenjdk.so
- libstats_jni.so
- libstdc++.so
- libsync.so
- libvulkan.so
- libwebviewchromium.so
- libwebviewchromium_plat_support.so
- libz.so

