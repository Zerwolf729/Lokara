# Runtime-vs-static cross-reference — shopee-buyer

Generated: 2026-12-16T12:52:20.426Z
Runtime log: `09-evidence/runtime-logs/shopee-buyer-launch-20261216.log`
Static audit: `09-evidence/raw/elf-16kb-audit/shopee-buyer.json`

## Scope

Libraries named in the runtime log that are also present in the static
arm64 ELF audit, split into RELRO-non-compliant and compliant sets.
System libraries not shipped by the application are listed separately.

## Summary

| Metric | Count |
|---|---:|
| Application libraries observed loaded | 18 |
| Of those, RELRO non-compliant | 5 |
| Of those, RELRO compliant | 13 |
| Non-application libraries observed (not audited) | 35 |
| Application libraries audited statically but not observed loaded | 151 |

## Loaded and RELRO non-compliant

| Library | Relro status | Detail |
|---|---|---|
| libNornTarget.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x5000 % 0x4000 != 0 and LOAD end 0x49f8 != RELRO end; writable data follows RELRO in the same page |
| libkef.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x25000 % 0x4000 != 0 and LOAD end 0x24180 != RELRO end; writable data follows RELRO in the same page |
| libnative-crash.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x37000 % 0x4000 != 0 and LOAD end 0x360e8 != RELRO end; writable data follows RELRO in the same page |
| libreflect.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x6000 % 0x4000 != 0 and LOAD end 0x5bc8 != RELRO end; writable data follows RELRO in the same page |
| libshadowhook.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x17000 % 0x4000 != 0 and LOAD end 0x16c68 != RELRO end; writable data follows RELRO in the same page |

## Loaded and RELRO compliant

- libc++_shared.so (ALIGNED)
- libffmpegsz.so (ALIGNED)
- libhermes.so (ALIGNED)
- liblogging-mmap.so (ALIGNED)
- libmediatransportsdk.so (ALIGNED)
- libmmcafx.so (ALIGNED)
- libmmcplayersdk.so (ALIGNED)
- libmmkv.so (ALIGNED)
- libshook.so (ALIGNED)
- libshp_weaknetwork.so (ALIGNED)
- libshpssdk.so (ALIGNED)
- libspxlog.so (ALIGNED)
- libtracker-mmap.so (ALIGNED)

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
- libhermes-executor-debug.so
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
- libopenjdk.so
- libstats_jni.so
- libstdc++.so
- libsync.so
- libvulkan.so
- libwebviewchromium.so
- libwebviewchromium_plat_support.so
- libz.so

