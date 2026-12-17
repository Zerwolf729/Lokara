# Runtime-vs-static cross-reference — tokopedia-seller

Generated: 2026-12-16T13:00:20.959Z
Runtime log: `09-evidence/runtime-logs/tiktok-seller-launch-20261216.log`
Static audit: `09-evidence/raw/elf-16kb-audit/tokopedia-seller.json`

## Scope

Libraries named in the runtime log that are also present in the static
arm64 ELF audit, split into RELRO-non-compliant and compliant sets.
System libraries not shipped by the application are listed separately.

## Summary

| Metric | Count |
|---|---:|
| Application libraries observed loaded | 56 |
| Of those, RELRO non-compliant | 11 |
| Of those, RELRO compliant | 45 |
| Non-application libraries observed (not audited) | 37 |
| Application libraries audited statically but not observed loaded | 60 |

## Loaded and RELRO non-compliant

| Library | Relro status | Detail |
|---|---|---|
| libbytehook.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x12000 % 0x4000 != 0 and LOAD end 0x11da8 != RELRO end; writable data follows RELRO in the same page |
| libfastcv.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0xe3000 % 0x4000 != 0 and LOAD end 0xe26c0 != RELRO end; writable data follows RELRO in the same page |
| libicu.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x16000 % 0x4000 != 0 and LOAD end 0x151d8 != RELRO end; writable data follows RELRO in the same page |
| liblynx.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x34a000 % 0x4000 != 0 and LOAD end 0x3498d8 != RELRO end; writable data follows RELRO in the same page |
| liblynxsecurity.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8338 != RELRO end; writable data follows RELRO in the same page |
| liblynxtrace.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8528 != RELRO end; writable data follows RELRO in the same page |
| libnapi.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x3e000 % 0x4000 != 0 and LOAD end 0x3d160 != RELRO end; writable data follows RELRO in the same page |
| libnpth.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x2f000 % 0x4000 != 0 and LOAD end 0x2efa8 != RELRO end; writable data follows RELRO in the same page |
| libnpth_repair.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa2d0 != RELRO end; writable data follows RELRO in the same page |
| libquick.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x1a6000 % 0x4000 != 0 and LOAD end 0x1a5230 != RELRO end; writable data follows RELRO in the same page |
| libshadowhook.so | NOT_ALIGNED | (VirtAddr+MemSiz)=0x17000 % 0x4000 != 0 and LOAD end 0x16c68 != RELRO end; writable data follows RELRO in the same page |

## Loaded and RELRO compliant

- libAGFX.so (ALIGNED)
- libByteVC1_dec.so (ALIGNED)
- libCepEngine.so (ALIGNED)
- libEncryptor.so (ALIGNED)
- libTTMachineCore.so (ALIGNED)
- libalog.so (ALIGNED)
- libaudioeffect.so (ALIGNED)
- libavmdlbase.so (ALIGNED)
- libbdhm_native.so (ALIGNED)
- libbvcparser.so (ALIGNED)
- libbyteVC2dec.so (ALIGNED)
- libbytebench.so (ALIGNED)
- libbytemonitor.so (ALIGNED)
- libbytenn.so (ALIGNED)
- libbytevc0.so (ALIGNED)
- libc++_shared.so (ALIGNED)
- libdelta.so (ALIGNED)
- libeffect.so (ALIGNED)
- libfdk-aac.so (ALIGNED)
- libflipped.so (ALIGNED)
- libgaia_lib.so (ALIGNED)
- libgodzilla-sysopt.so (ALIGNED)
- libiesapplogger.so (ALIGNED)
- libjato.so (ALIGNED)
- libjazz.so (ALIGNED)
- libkeva.so (ALIGNED)
- liblens.so (ALIGNED)
- libmetasec_ov.so (ALIGNED)
- libmonitorcollector-lib.so (ALIGNED)
- liboecsec_ov.so (ALIGNED)
- liborbuculum.so (ALIGNED)
- liborbuculumadapter.so (ALIGNED)
- libpns_ttmachine_adapter.so (ALIGNED)
- libsscronet.so (ALIGNED)
- libttboringssl.so (ALIGNED)
- libttcrypto.so (ALIGNED)
- libttdemux.so (ALIGNED)
- libttffmpeg.so (ALIGNED)
- libttheif_dec.so (ALIGNED)
- libttvesdk.so (ALIGNED)
- libvcbasekit.so (ALIGNED)
- libvcn.so (ALIGNED)
- libvcnverify.so (ALIGNED)
- libworker.so (ALIGNED)
- libyuv.so (ALIGNED)

## Non-application libraries observed

- libEGL.so
- libGLESv1_CM.so
- libGLESv1_CM_emulation.so
- libGLESv2.so
- libGLESv2_emulation.so
- libGLESv3.so
- libOpenMAXAL.so
- libOpenSLES.so
- libRS.so
- libaaudio.so
- libamidi.so
- libandroid.so
- libart.so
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
- libopenjdk.so
- libstats_jni.so
- libstdc++.so
- libsync.so
- libvulkan.so
- libwebviewchromium.so
- libwebviewchromium_plat_support.so
- libz.so

