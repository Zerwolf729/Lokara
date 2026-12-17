# ELF 16 KB page-size audit

Generated: 2026-12-16T11:38:09.599Z
Library directory: `C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a`
Page size assumed: 16384 bytes (16 KB)

## Summary

| Metric | Value |
|---|---|
| Libraries audited | 192 |
| Libraries with any finding | 179 |
| RELRO status: NO_RELRO_COMPLIANT | 58 |
| RELRO status: ALIGNED | 97 |
| RELRO status: NOT_ALIGNED | 31 |
| RELRO status: ERROR | 5 |
| RELRO status: COVERS_LOAD_REMAINDER | 1 |

RELRO compliance uses the official criteria: compliant when no `GNU_RELRO`
exists, when `(RELRO.VirtAddr + RELRO.MemSiz) % 0x4000 == 0`, or when
`LOAD.VirtAddr + LOAD.MemSiz == RELRO.VirtAddr + RELRO.MemSiz`.

## Libraries with findings

| Library | RELRO status | Checks | Detail |
|---|---|---|---|
| libAGFX.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfb018 not 16 KB aligned; writable LOAD offset 0xf7018 not 16 KB aligned |
| libByteVC1_dec.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x732e0 not 16 KB aligned; writable LOAD offset 0x6f2e0 not 16 KB aligned |
| libCepAST.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x26f30 not 16 KB aligned; writable LOAD offset 0x22f30 not 16 KB aligned |
| libCepAuth.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7ce8 not 16 KB aligned; writable LOAD offset 0x3ce8 not 16 KB aligned |
| libCepEngine.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x81fd8 not 16 KB aligned; writable LOAD offset 0x7dfd8 not 16 KB aligned |
| libEffectEditorABTestJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1f7d8 not 16 KB aligned; writable LOAD offset 0x1b7d8 not 16 KB aligned |
| libEffectEditorJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x525d8 not 16 KB aligned; writable LOAD offset 0x4e5d8 not 16 KB aligned |
| libEncryptor.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x17ce8 not 16 KB aligned; writable LOAD offset 0x13ce8 not 16 KB aligned |
| libNLEEditorJni.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x132468 not 16 KB aligned; writable LOAD offset 0x106468 not 16 KB aligned |
| libNLEMediaJni.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x464f0 not 16 KB aligned; writable LOAD offset 0x364f0 not 16 KB aligned |
| libNLEMediaPublicJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x12fdf8 not 16 KB aligned; writable LOAD offset 0x12bdf8 not 16 KB aligned |
| libNLEMediaRemoteJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x49820 not 16 KB aligned; writable LOAD offset 0x45820 not 16 KB aligned |
| libNLEResourcesDAVJni.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x419f0 not 16 KB aligned; writable LOAD offset 0x319f0 not 16 KB aligned |
| libNLETemplateModelJni.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xc2220 not 16 KB aligned; writable LOAD offset 0xa2220 not 16 KB aligned |
| libTTMStrategyCenter.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7cf98 not 16 KB aligned; writable LOAD offset 0x78f98 not 16 KB aligned |
| libTTMachineCore.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x8d028 not 16 KB aligned; writable LOAD offset 0x89028 not 16 KB aligned |
| libalignpage.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfba8 not 16 KB aligned; writable LOAD offset 0xbba8 not 16 KB aligned |
| libalog.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x138c8 not 16 KB aligned; writable LOAD offset 0xf8c8 not 16 KB aligned |
| libandroidx.graphics.path.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x5c40 not 16 KB aligned; writable LOAD offset 0x1c40 not 16 KB aligned; writable LOAD vaddr 0x9fd0 not 16 KB aligned; writable LOAD offset 0x1fd0 not 16 KB aligned; (VirtAddr+MemSiz)=0x6000 % 0x4000 != 0 and LOAD end 0x5fd0 != RELRO end; writable data follows RELRO in the same page |
| libanimax_bytevc1.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x84d8 != RELRO end; writable data follows RELRO in the same page |
| libanimax_napi.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x11000 % 0x4000 != 0 and LOAD end 0x10928 != RELRO end; writable data follows RELRO in the same page |
| libanimax_textra.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x11000 % 0x4000 != 0 and LOAD end 0x109a0 != RELRO end; writable data follows RELRO in the same page |
| libanrrelief.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x2da20 not 16 KB aligned; writable LOAD offset 0x29a20 not 16 KB aligned |
| libanrthanos.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x139e0 not 16 KB aligned; writable LOAD offset 0xf9e0 not 16 KB aligned |
| libapplog_rust.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x8c370 not 16 KB aligned; writable LOAD offset 0x84370 not 16 KB aligned; writable LOAD vaddr 0x93610 not 16 KB aligned; writable LOAD offset 0x87610 not 16 KB aligned |
| libart_sym.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x2ef90 not 16 KB aligned; writable LOAD offset 0x2af90 not 16 KB aligned; writable LOAD vaddr 0x34820 not 16 KB aligned; writable LOAD offset 0x2c820 not 16 KB aligned |
| libartlog_monitor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbb18 not 16 KB aligned; writable LOAD offset 0x7b18 not 16 KB aligned |
| libartshadowhook.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x139f0 not 16 KB aligned; writable LOAD offset 0xf9f0 not 16 KB aligned |
| libaudio_fingerprint_sdk.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1fb70 not 16 KB aligned; writable LOAD offset 0x1bb70 not 16 KB aligned |
| libaudioeffect.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x42d190 not 16 KB aligned; writable LOAD offset 0x429190 not 16 KB aligned |
| libavmdlbase.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x331338 not 16 KB aligned; writable LOAD offset 0x32d338 not 16 KB aligned |
| libavocadoguard.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x36138 not 16 KB aligned; writable LOAD offset 0x32138 not 16 KB aligned |
| libbach-sdk-jni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1f890 not 16 KB aligned; writable LOAD offset 0x1b890 not 16 KB aligned |
| libbcabridgelibrary.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x6f8b0 not 16 KB aligned; writable LOAD offset 0x6b8b0 not 16 KB aligned |
| libbd-install.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbb80 not 16 KB aligned; writable LOAD offset 0x7b80 not 16 KB aligned |
| libbdheif.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x17ae0 not 16 KB aligned; writable LOAD offset 0x13ae0 not 16 KB aligned |
| libbdhm_native.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x932d0 not 16 KB aligned; writable LOAD offset 0x7b2d0 not 16 KB aligned; writable LOAD vaddr 0x9def8 not 16 KB aligned; writable LOAD offset 0x81ef8 not 16 KB aligned |
| libbdmpg123.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x21000 % 0x4000 != 0 and LOAD end 0x209d8 != RELRO end; writable data follows RELRO in the same page |
| libbdsword.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x23780 not 16 KB aligned; writable LOAD offset 0x1f780 not 16 KB aligned |
| libbdvideouploader.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xdbc90 not 16 KB aligned; writable LOAD offset 0xd7c90 not 16 KB aligned |
| libbdzstd.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3bab8 not 16 KB aligned; writable LOAD offset 0x37ab8 not 16 KB aligned |
| libbuffer.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d48 not 16 KB aligned; writable LOAD offset 0x3d48 not 16 KB aligned |
| libbvcparser.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfc78 not 16 KB aligned; writable LOAD offset 0xbc78 not 16 KB aligned |
| libbyteVC2dec.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7f840 not 16 KB aligned; writable LOAD offset 0x7b840 not 16 KB aligned |
| libbytebench.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xa1238 not 16 KB aligned; writable LOAD offset 0x9d238 not 16 KB aligned |
| libbytedt.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x4e250 not 16 KB aligned; writable LOAD offset 0x4a250 not 16 KB aligned |
| libbytehook.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x117a0 not 16 KB aligned; writable LOAD offset 0xd7a0 not 16 KB aligned; writable LOAD vaddr 0x15dd8 not 16 KB aligned; writable LOAD offset 0xddd8 not 16 KB aligned |
| libbytemonitor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x128f0 not 16 KB aligned; writable LOAD offset 0xe8f0 not 16 KB aligned |
| libbytenn.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x2ec3b0 not 16 KB aligned; writable LOAD offset 0x2e83b0 not 16 KB aligned |
| libbytennwrapper.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfc58 not 16 KB aligned; writable LOAD offset 0xbc58 not 16 KB aligned |
| libbytevc0.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x8a538 not 16 KB aligned; writable LOAD offset 0x86538 not 16 KB aligned |
| libc++_shared.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xdc018 not 16 KB aligned; writable LOAD offset 0xd8018 not 16 KB aligned |
| libclient_ai_impl_jni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x27570 not 16 KB aligned; writable LOAD offset 0x23570 not 16 KB aligned |
| libconfigcenter.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x27470 not 16 KB aligned; writable LOAD offset 0x23470 not 16 KB aligned |
| libcybertron_base.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x687e8 not 16 KB aligned; writable LOAD offset 0x647e8 not 16 KB aligned |
| libdelta.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7c60 not 16 KB aligned; writable LOAD offset 0x3c60 not 16 KB aligned |
| libdex_df_im_enterchat.so | ERROR | - | Command failed: C:\Users\Lenovo\AppData\Local\Android\Sdk\ndk\28.2.13676358\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-readelf.exe -Wl C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libdex_df_im_enterchat.so
C:/Users/Lenovo/AppData/Local/Android/Sdk/ndk/28.2.13676358/toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-readelf.exe: error: 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libdex_df_im_enterchat.so': The file was not recognized as a valid object file
 |
| libdex_df_livesdk_module.so | ERROR | - | Command failed: C:\Users\Lenovo\AppData\Local\Android\Sdk\ndk\28.2.13676358\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-readelf.exe -Wl C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libdex_df_livesdk_module.so
C:/Users/Lenovo/AppData/Local/Android/Sdk/ndk/28.2.13676358/toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-readelf.exe: error: 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libdex_df_livesdk_module.so': The file was not recognized as a valid object file
 |
| libdex_df_social_fi.so | ERROR | - | Command failed: C:\Users\Lenovo\AppData\Local\Android\Sdk\ndk\28.2.13676358\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-readelf.exe -Wl C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libdex_df_social_fi.so
C:/Users/Lenovo/AppData/Local/Android/Sdk/ndk/28.2.13676358/toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-readelf.exe: error: 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libdex_df_social_fi.so': The file was not recognized as a valid object file
 |
| libfast_engine_api.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7db8 not 16 KB aligned; writable LOAD offset 0x3db8 not 16 KB aligned |
| libfast_engine_api_loader.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xf5f8 not 16 KB aligned; writable LOAD offset 0xb5f8 not 16 KB aligned |
| libfastcv.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0xe3000 % 0x4000 != 0 and LOAD end 0xe26c0 != RELRO end; writable data follows RELRO in the same page |
| libfdk-aac.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x99188 not 16 KB aligned; writable LOAD offset 0x85188 not 16 KB aligned |
| libfile_lock.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d90 not 16 KB aligned; writable LOAD offset 0x3d90 not 16 KB aligned |
| libfileprotect.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfc80 not 16 KB aligned; writable LOAD offset 0xbc80 not 16 KB aligned |
| libflipped.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x5280 not 16 KB aligned; writable LOAD offset 0x1280 not 16 KB aligned; writable LOAD vaddr 0x94e8 not 16 KB aligned; writable LOAD offset 0x14e8 not 16 KB aligned |
| libflock-lib.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d68 not 16 KB aligned; writable LOAD offset 0x3d68 not 16 KB aligned |
| libfly-main-color-lib.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfba0 not 16 KB aligned; writable LOAD offset 0xbba0 not 16 KB aligned |
| libforestx_native_buffer.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d98 not 16 KB aligned; writable LOAD offset 0x3d98 not 16 KB aligned |
| libgaia_lib.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x65f50 not 16 KB aligned; writable LOAD offset 0x61f50 not 16 KB aligned |
| libgeckox_bspatch.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1fa40 not 16 KB aligned; writable LOAD offset 0x1ba40 not 16 KB aligned |
| libgifimage.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfb30 not 16 KB aligned; writable LOAD offset 0xbb30 not 16 KB aligned |
| libgodzilla-memsponge.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbce8 not 16 KB aligned; writable LOAD offset 0x7ce8 not 16 KB aligned |
| libgodzilla-sysopt.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbb80 not 16 KB aligned; writable LOAD offset 0x7b80 not 16 KB aligned |
| libhelios_bm.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7ce0 not 16 KB aligned; writable LOAD offset 0x3ce0 not 16 KB aligned |
| libicu.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x16000 % 0x4000 != 0 and LOAD end 0x151d8 != RELRO end; writable data follows RELRO in the same page |
| libiesapplogger.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13ab8 not 16 KB aligned; writable LOAD offset 0xfab8 not 16 KB aligned |
| libimagepipeline.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x43758 not 16 KB aligned; writable LOAD offset 0x3f758 not 16 KB aligned |
| libjarvis-metrics.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbaf0 not 16 KB aligned; writable LOAD offset 0x7af0 not 16 KB aligned |
| libjarvis-trace.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xac740 not 16 KB aligned; writable LOAD offset 0xa8740 not 16 KB aligned |
| libjato.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x9d5a8 not 16 KB aligned; writable LOAD offset 0x995a8 not 16 KB aligned |
| libjazz.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x36338 not 16 KB aligned; writable LOAD offset 0x26338 not 16 KB aligned |
| libjson_opt.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xc7d0 not 16 KB aligned; writable LOAD offset 0x87d0 not 16 KB aligned; writable LOAD vaddr 0x10e48 not 16 KB aligned; writable LOAD offset 0x8e48 not 16 KB aligned |
| libkeva.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x52070 not 16 KB aligned; writable LOAD offset 0x4e070 not 16 KB aligned |
| libkomprese-decompressor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7360 not 16 KB aligned; writable LOAD offset 0x3360 not 16 KB aligned; writable LOAD vaddr 0xb5b8 not 16 KB aligned; writable LOAD offset 0x35b8 not 16 KB aligned |
| libkryptonaurum.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x2e000 % 0x4000 != 0 and LOAD end 0x2d3d8 != RELRO end; writable data follows RELRO in the same page |
| liblink_mic_sdk.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x2e00a0 not 16 KB aligned; writable LOAD offset 0x2d80a0 not 16 KB aligned; writable LOAD vaddr 0x30aab0 not 16 KB aligned; writable LOAD offset 0x2feab0 not 16 KB aligned; (VirtAddr+MemSiz)=0x307000 % 0x4000 != 0 and LOAD end 0x306ab0 != RELRO end; writable data follows RELRO in the same page |
| liblynx_krypton.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8510 != RELRO end; writable data follows RELRO in the same page |
| liblynx_service_api.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8230 != RELRO end; writable data follows RELRO in the same page |
| liblynx_text_service.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x11000 % 0x4000 != 0 and LOAD end 0x108d8 != RELRO end; writable data follows RELRO in the same page |
| liblynxbase.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x36000 % 0x4000 != 0 and LOAD end 0x35078 != RELRO end; writable data follows RELRO in the same page |
| liblynxsecurity.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8388 != RELRO end; writable data follows RELRO in the same page |
| liblynxstarlight.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x2e000 % 0x4000 != 0 and LOAD end 0x2d180 != RELRO end; writable data follows RELRO in the same page |
| liblynxsuit.so | ERROR | - | Command failed: C:\Users\Lenovo\AppData\Local\Android\Sdk\ndk\28.2.13676358\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-readelf.exe -Wl C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\liblynxsuit.so
C:/Users/Lenovo/AppData/Local/Android/Sdk/ndk/28.2.13676358/toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-readelf.exe: error: 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\liblynxsuit.so': The file was not recognized as a valid object file
 |
| libmedia.so | ERROR | - | Command failed: C:\Users\Lenovo\AppData\Local\Android\Sdk\ndk\28.2.13676358\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-readelf.exe -Wl C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libmedia.so
C:/Users/Lenovo/AppData/Local/Android/Sdk/ndk/28.2.13676358/toolchains/llvm/prebuilt/windows-x86_64/bin/llvm-readelf.exe: error: 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-buyer\decoded\config.arm64_v8a\lib\arm64-v8a\libmedia.so': The file was not recognized as a valid object file
 |
| libmemrelief.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x319e8 not 16 KB aligned; writable LOAD offset 0x2d9e8 not 16 KB aligned |
| libmetasec_ov.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1d8f88 not 16 KB aligned; writable LOAD offset 0x1d4f88 not 16 KB aligned |
| libminizip.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x17bf8 not 16 KB aligned; writable LOAD offset 0x13bf8 not 16 KB aligned |
| libmmt.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x139b0 not 16 KB aligned; writable LOAD offset 0xf9b0 not 16 KB aligned |
| libmonitorcollector-lib.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x4d448 not 16 KB aligned; writable LOAD offset 0x49448 not 16 KB aligned |
| libnative-filters.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbd60 not 16 KB aligned; writable LOAD offset 0x7d60 not 16 KB aligned |
| libnativeaudio.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfaf8 not 16 KB aligned; writable LOAD offset 0xbaf8 not 16 KB aligned |
| libnetecho.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d30 not 16 KB aligned; writable LOAD offset 0x3d30 not 16 KB aligned |
| libnpth.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x33ea0 not 16 KB aligned; writable LOAD offset 0x2fea0 not 16 KB aligned; writable LOAD vaddr 0x39c58 not 16 KB aligned; writable LOAD offset 0x31c58 not 16 KB aligned; (VirtAddr+MemSiz)=0x36000 % 0x4000 != 0 and LOAD end 0x35c58 != RELRO end; writable data follows RELRO in the same page |
| libnpth_bt.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x52f0 not 16 KB aligned; writable LOAD offset 0x12f0 not 16 KB aligned; writable LOAD vaddr 0x9548 not 16 KB aligned; writable LOAD offset 0x1548 not 16 KB aligned; (VirtAddr+MemSiz)=0x6000 % 0x4000 != 0 and LOAD end 0x5548 != RELRO end; writable data follows RELRO in the same page |
| libnpth_dl.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x9f70 not 16 KB aligned; writable LOAD offset 0x5f70 not 16 KB aligned; writable LOAD vaddr 0xe320 not 16 KB aligned; writable LOAD offset 0x6320 not 16 KB aligned; (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa320 != RELRO end; writable data follows RELRO in the same page |
| libnpth_dumper.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x189f0 not 16 KB aligned; writable LOAD offset 0x149f0 not 16 KB aligned; writable LOAD vaddr 0x1d708 not 16 KB aligned; writable LOAD offset 0x15708 not 16 KB aligned; (VirtAddr+MemSiz)=0x1a000 % 0x4000 != 0 and LOAD end 0x19708 != RELRO end; writable data follows RELRO in the same page |
| libnpth_fd_tracker.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0xc5a0 not 16 KB aligned; writable LOAD offset 0x85a0 not 16 KB aligned; writable LOAD vaddr 0x10b20 not 16 KB aligned; writable LOAD offset 0x8b20 not 16 KB aligned; (VirtAddr+MemSiz)=0xd000 % 0x4000 != 0 and LOAD end 0xcb20 != RELRO end; writable data follows RELRO in the same page |
| libnpth_fp_unw.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x4e70 not 16 KB aligned; writable LOAD offset 0xe70 not 16 KB aligned; (VirtAddr+MemSiz)=0x6000 % 0x4000 != 0 and LOAD end 0x50b8 != RELRO end; writable data follows RELRO in the same page |
| libnpth_logcat.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7460 not 16 KB aligned; writable LOAD offset 0x3460 not 16 KB aligned; writable LOAD vaddr 0xb810 not 16 KB aligned; writable LOAD offset 0x3810 not 16 KB aligned |
| libnpth_ref_monitor.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x9f90 not 16 KB aligned; writable LOAD offset 0x5f90 not 16 KB aligned; writable LOAD vaddr 0xe578 not 16 KB aligned; writable LOAD offset 0x6578 not 16 KB aligned; (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa578 != RELRO end; writable data follows RELRO in the same page |
| libnpth_repair.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x9d60 not 16 KB aligned; writable LOAD offset 0x5d60 not 16 KB aligned; writable LOAD vaddr 0xe2d0 not 16 KB aligned; writable LOAD offset 0x62d0 not 16 KB aligned; (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa2d0 != RELRO end; writable data follows RELRO in the same page |
| libnpth_tls_monitor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7310 not 16 KB aligned; writable LOAD offset 0x3310 not 16 KB aligned; writable LOAD vaddr 0xb640 not 16 KB aligned; writable LOAD offset 0x3640 not 16 KB aligned |
| libnpth_unw.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xade0 not 16 KB aligned; writable LOAD offset 0x6de0 not 16 KB aligned; writable LOAD vaddr 0xf2d8 not 16 KB aligned; writable LOAD offset 0x72d8 not 16 KB aligned |
| libnpth_unwind.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x38120 not 16 KB aligned; writable LOAD offset 0x34120 not 16 KB aligned; writable LOAD vaddr 0x3dc78 not 16 KB aligned; writable LOAD offset 0x35c78 not 16 KB aligned; (VirtAddr+MemSiz)=0x3a000 % 0x4000 != 0 and LOAD end 0x39c78 != RELRO end; writable data follows RELRO in the same page |
| libnpth_xasan.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0xd1e0 not 16 KB aligned; writable LOAD offset 0x91e0 not 16 KB aligned; writable LOAD vaddr 0x116d8 not 16 KB aligned; writable LOAD offset 0x96d8 not 16 KB aligned; (VirtAddr+MemSiz)=0xe000 % 0x4000 != 0 and LOAD end 0xd6d8 != RELRO end; writable data follows RELRO in the same page |
| libnxreword.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfa80 not 16 KB aligned; writable LOAD offset 0xba80 not 16 KB aligned |
| liboecsec_ov.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x130910 not 16 KB aligned; writable LOAD offset 0x12c910 not 16 KB aligned; writable LOAD vaddr 0x144850 not 16 KB aligned; writable LOAD offset 0x13c850 not 16 KB aligned; (VirtAddr+MemSiz)=0x141000 % 0x4000 != 0 and LOAD end 0x140850 != RELRO end; writable data follows RELRO in the same page |
| libopus.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x67640 not 16 KB aligned; writable LOAD offset 0x63640 not 16 KB aligned |
| liborbuculum.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x661e0 not 16 KB aligned; writable LOAD offset 0x621e0 not 16 KB aligned |
| liborbuculumadapter.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x27638 not 16 KB aligned; writable LOAD offset 0x23638 not 16 KB aligned |
| libotis_attrib.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d08 not 16 KB aligned; writable LOAD offset 0x3d08 not 16 KB aligned |
| libotisopt.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfb20 not 16 KB aligned; writable LOAD offset 0xbb20 not 16 KB aligned |
| libpipo-security-sdk.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbb00 not 16 KB aligned; writable LOAD offset 0x7b00 not 16 KB aligned |
| libpns_crypto.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x11cb0 not 16 KB aligned; writable LOAD offset 0xdcb0 not 16 KB aligned; writable LOAD vaddr 0x16408 not 16 KB aligned; writable LOAD offset 0xe408 not 16 KB aligned |
| libpns_ttmachine_adapter.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x51cd8 not 16 KB aligned; writable LOAD offset 0x4dcd8 not 16 KB aligned |
| libpreload.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x4c5c60 not 16 KB aligned; writable LOAD offset 0x4c1c60 not 16 KB aligned |
| libprofiler.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x71e00 not 16 KB aligned; writable LOAD offset 0x6de00 not 16 KB aligned; writable LOAD vaddr 0x7a830 not 16 KB aligned; writable LOAD offset 0x72830 not 16 KB aligned; (VirtAddr+MemSiz)=0x77000 % 0x4000 != 0 and LOAD end 0x76830 != RELRO end; writable data follows RELRO in the same page |
| libpsiencrypt.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x42f48 not 16 KB aligned; writable LOAD offset 0x3ef48 not 16 KB aligned |
| libpsp_engine.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1f4e0 not 16 KB aligned; writable LOAD offset 0x1b4e0 not 16 KB aligned |
| libptyjemalloc.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x17a70 not 16 KB aligned; writable LOAD offset 0x13a70 not 16 KB aligned |
| libpumbaa-network.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfb68 not 16 KB aligned; writable LOAD offset 0xbb68 not 16 KB aligned |
| libqmiVsyncHook.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbc88 not 16 KB aligned; writable LOAD offset 0x7c88 not 16 KB aligned |
| libres_memory.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbc78 not 16 KB aligned; writable LOAD offset 0x7c78 not 16 KB aligned |
| libresource_monitor.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1f650 not 16 KB aligned; writable LOAD offset 0x1b650 not 16 KB aligned |
| librex.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xef838 not 16 KB aligned; writable LOAD offset 0xeb838 not 16 KB aligned |
| libropaencrypt.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbcb0 not 16 KB aligned; writable LOAD offset 0x7cb0 not 16 KB aligned |
| libserval_svg.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1ee28 not 16 KB aligned; writable LOAD offset 0x1ae28 not 16 KB aligned |
| libshadowhook.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x19f40 not 16 KB aligned; writable LOAD offset 0x15f40 not 16 KB aligned; writable LOAD vaddr 0x1e728 not 16 KB aligned; writable LOAD offset 0x16728 not 16 KB aligned |
| libshadowhook_nothing.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x41d8 not 16 KB aligned; writable LOAD offset 0x1d8 not 16 KB aligned; (VirtAddr+MemSiz)=0x5000 % 0x4000 != 0 and LOAD end 0x4268 != RELRO end; writable data follows RELRO in the same page |
| libsimba.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x175a0 not 16 KB aligned; writable LOAD offset 0x135a0 not 16 KB aligned |
| libskbase.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3ed80 not 16 KB aligned; writable LOAD offset 0x3ad80 not 16 KB aligned |
| libsliver.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x171c0 not 16 KB aligned; writable LOAD offset 0x131c0 not 16 KB aligned |
| libspeechengine.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7c10 not 16 KB aligned; writable LOAD offset 0x3c10 not 16 KB aligned |
| libspeechsdk.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xe8210 not 16 KB aligned; writable LOAD offset 0xe4210 not 16 KB aligned |
| libsscronet.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x4b5ff0 not 16 KB aligned; writable LOAD offset 0x4b1ff0 not 16 KB aligned; writable LOAD vaddr 0x4dfbd0 not 16 KB aligned; writable LOAD offset 0x4d7bd0 not 16 KB aligned |
| libstandalone_fileinfo.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x275a0 not 16 KB aligned; writable LOAD offset 0x235a0 not 16 KB aligned |
| libstarship_sdk.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xaba60 not 16 KB aligned; writable LOAD offset 0xa7a60 not 16 KB aligned |
| libstarship_wrapper.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13628 not 16 KB aligned; writable LOAD offset 0xf628 not 16 KB aligned |
| libstatic-webp.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x63248 not 16 KB aligned; writable LOAD offset 0x5f248 not 16 KB aligned |
| libstorage-hook.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfb40 not 16 KB aligned; writable LOAD offset 0xbb40 not 16 KB aligned |
| libsysoptimizer.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x5f0d0 not 16 KB aligned; writable LOAD offset 0x5b0d0 not 16 KB aligned |
| libtailor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13a70 not 16 KB aligned; writable LOAD offset 0xfa70 not 16 KB aligned |
| libtexturerender_native.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13a48 not 16 KB aligned; writable LOAD offset 0xfa48 not 16 KB aligned |
| libtt_ugen_layout.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x6a140 not 16 KB aligned; writable LOAD offset 0x66140 not 16 KB aligned; writable LOAD vaddr 0x726e8 not 16 KB aligned; writable LOAD offset 0x6a6e8 not 16 KB aligned; (VirtAddr+MemSiz)=0x6f000 % 0x4000 != 0 and LOAD end 0x6e6e8 != RELRO end; writable data follows RELRO in the same page |
| libttboringssl.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x61a28 not 16 KB aligned; writable LOAD offset 0x5da28 not 16 KB aligned |
| libttcrypto.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x122438 not 16 KB aligned; writable LOAD offset 0x11e438 not 16 KB aligned |
| libttdemux.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xf558 not 16 KB aligned; writable LOAD offset 0xb558 not 16 KB aligned |
| libttffmpeg.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x338398 not 16 KB aligned; writable LOAD offset 0x334398 not 16 KB aligned |
| libttheif_dec.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3b988 not 16 KB aligned; writable LOAD offset 0x37988 not 16 KB aligned |
| libttmplayer.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3535b0 not 16 KB aligned; writable LOAD offset 0x34f5b0 not 16 KB aligned |
| libttmverify.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7c70 not 16 KB aligned; writable LOAD offset 0x3c70 not 16 KB aligned |
| libttmverifylite.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbc40 not 16 KB aligned; writable LOAD offset 0x7c40 not 16 KB aligned |
| libttr.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x14baf8 not 16 KB aligned; writable LOAD offset 0x113af8 not 16 KB aligned |
| libtttext_lite.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x4a000 % 0x4000 != 0 and LOAD end 0x49190 != RELRO end; writable data follows RELRO in the same page |
| liburiparser.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1bb78 not 16 KB aligned; writable LOAD offset 0x17b78 not 16 KB aligned |
| libvcbasekit.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3a230 not 16 KB aligned; writable LOAD offset 0x36230 not 16 KB aligned |
| libvcn.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x35728 not 16 KB aligned; writable LOAD offset 0x31728 not 16 KB aligned |
| libvcnverify.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7c78 not 16 KB aligned; writable LOAD offset 0x3c78 not 16 KB aligned |
| libvcnverifylite.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbc90 not 16 KB aligned; writable LOAD offset 0x7c90 not 16 KB aligned |
| libvctfo.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d78 not 16 KB aligned; writable LOAD offset 0x3d78 not 16 KB aligned |
| libvideodec.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfd88 not 16 KB aligned; writable LOAD offset 0xbd88 not 16 KB aligned |
| libwatson.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbcd0 not 16 KB aligned; writable LOAD offset 0x7cd0 not 16 KB aligned |
| libwcdb.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xc8820 not 16 KB aligned; writable LOAD offset 0xc4820 not 16 KB aligned |
| libwhisper.so | COVERS_LOAD_REMAINDER | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x9da0 not 16 KB aligned; writable LOAD offset 0x5da0 not 16 KB aligned |
| libworkerv8.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0xd000 % 0x4000 != 0 and LOAD end 0xc900 != RELRO end; writable data follows RELRO in the same page |
| libyoga.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x41798 not 16 KB aligned; writable LOAD offset 0x3d798 not 16 KB aligned |
| libyuv.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x36ba8 not 16 KB aligned; writable LOAD offset 0x32ba8 not 16 KB aligned |
| libzoin.so | NO_RELRO_COMPLIANT | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x83e0 not 16 KB aligned; writable LOAD offset 0x43e0 not 16 KB aligned; writable LOAD vaddr 0xc7a0 not 16 KB aligned; writable LOAD offset 0x47a0 not 16 KB aligned |
