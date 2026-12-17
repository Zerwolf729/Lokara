# ELF 16 KB page-size audit

Generated: 2026-12-16T11:38:15.086Z
Library directory: `C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks\tokopedia-seller\decoded\config.arm64_v8a\lib\arm64-v8a`
Page size assumed: 16384 bytes (16 KB)

## Summary

| Metric | Value |
|---|---|
| Libraries audited | 116 |
| Libraries with any finding | 113 |
| RELRO status: ALIGNED | 87 |
| RELRO status: NOT_ALIGNED | 28 |
| RELRO status: COVERS_LOAD_REMAINDER | 1 |

RELRO compliance uses the official criteria: compliant when no `GNU_RELRO`
exists, when `(RELRO.VirtAddr + RELRO.MemSiz) % 0x4000 == 0`, or when
`LOAD.VirtAddr + LOAD.MemSiz == RELRO.VirtAddr + RELRO.MemSiz`.

## Libraries with findings

| Library | RELRO status | Checks | Detail |
|---|---|---|---|
| libAGFX.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xeb6a0 not 16 KB aligned; writable LOAD offset 0xe76a0 not 16 KB aligned |
| libByteVC1_dec.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x732e0 not 16 KB aligned; writable LOAD offset 0x6f2e0 not 16 KB aligned |
| libCepEngine.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x75a10 not 16 KB aligned; writable LOAD offset 0x71a10 not 16 KB aligned |
| libEncryptor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x17ce8 not 16 KB aligned; writable LOAD offset 0x13ce8 not 16 KB aligned |
| libNLEEditorJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1365e8 not 16 KB aligned; writable LOAD offset 0x1325e8 not 16 KB aligned |
| libNLEMediaJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x424f0 not 16 KB aligned; writable LOAD offset 0x3e4f0 not 16 KB aligned |
| libNLEMediaPublicJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1bed58 not 16 KB aligned; writable LOAD offset 0x1bad58 not 16 KB aligned |
| libNLEMediaRemoteJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x4d620 not 16 KB aligned; writable LOAD offset 0x49620 not 16 KB aligned |
| libNLEResourcesDAVJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x45858 not 16 KB aligned; writable LOAD offset 0x41858 not 16 KB aligned |
| libNLETemplateModelJni.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xcded8 not 16 KB aligned; writable LOAD offset 0xc9ed8 not 16 KB aligned |
| libTTMachineCore.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x6de10 not 16 KB aligned; writable LOAD offset 0x69e10 not 16 KB aligned |
| libalog.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x138c8 not 16 KB aligned; writable LOAD offset 0xf8c8 not 16 KB aligned |
| libapplog_rust.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x80800 not 16 KB aligned; writable LOAD offset 0x78800 not 16 KB aligned; writable LOAD vaddr 0x88e68 not 16 KB aligned; writable LOAD offset 0x7ce68 not 16 KB aligned |
| libart_sym.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x2e770 not 16 KB aligned; writable LOAD offset 0x2a770 not 16 KB aligned |
| libaudioeffect.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x42d198 not 16 KB aligned; writable LOAD offset 0x429198 not 16 KB aligned |
| libavmdlbase.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x2b2e60 not 16 KB aligned; writable LOAD offset 0x2aee60 not 16 KB aligned |
| libavmdlp2pv2.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x267790 not 16 KB aligned; writable LOAD offset 0x263790 not 16 KB aligned |
| libbd-install.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13588 not 16 KB aligned; writable LOAD offset 0xf588 not 16 KB aligned |
| libbdheif.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x17ae0 not 16 KB aligned; writable LOAD offset 0x13ae0 not 16 KB aligned |
| libbdhm_native.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x95d70 not 16 KB aligned; writable LOAD offset 0x8dd70 not 16 KB aligned; writable LOAD vaddr 0xa1350 not 16 KB aligned; writable LOAD offset 0x95350 not 16 KB aligned |
| libbdsword.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x23780 not 16 KB aligned; writable LOAD offset 0x1f780 not 16 KB aligned |
| libbdvideouploader.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xcc248 not 16 KB aligned; writable LOAD offset 0xc8248 not 16 KB aligned |
| libbdzstd.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3bab8 not 16 KB aligned; writable LOAD offset 0x37ab8 not 16 KB aligned |
| libbuffer.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d48 not 16 KB aligned; writable LOAD offset 0x3d48 not 16 KB aligned |
| libbvcparser.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfc78 not 16 KB aligned; writable LOAD offset 0xbc78 not 16 KB aligned |
| libbyteVC2dec.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7f840 not 16 KB aligned; writable LOAD offset 0x7b840 not 16 KB aligned |
| libbytebench.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xa1238 not 16 KB aligned; writable LOAD offset 0x9d238 not 16 KB aligned |
| libbytehook.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x11770 not 16 KB aligned; writable LOAD offset 0xd770 not 16 KB aligned; writable LOAD vaddr 0x15da8 not 16 KB aligned; writable LOAD offset 0xdda8 not 16 KB aligned; (VirtAddr+MemSiz)=0x12000 % 0x4000 != 0 and LOAD end 0x11da8 != RELRO end; writable data follows RELRO in the same page |
| libbytemonitor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x128f0 not 16 KB aligned; writable LOAD offset 0xe8f0 not 16 KB aligned |
| libbytenn.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x2e0408 not 16 KB aligned; writable LOAD offset 0x2dc408 not 16 KB aligned |
| libbytevc0.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x86590 not 16 KB aligned; writable LOAD offset 0x82590 not 16 KB aligned |
| libc++_shared.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xdc018 not 16 KB aligned; writable LOAD offset 0xd8018 not 16 KB aligned |
| libconfigcenter.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xf8c0 not 16 KB aligned; writable LOAD offset 0xb8c0 not 16 KB aligned |
| libcybertron_base.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x688a0 not 16 KB aligned; writable LOAD offset 0x648a0 not 16 KB aligned |
| libdelta.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7c60 not 16 KB aligned; writable LOAD offset 0x3c60 not 16 KB aligned |
| libeffect.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1ac64e8 not 16 KB aligned; writable LOAD offset 0x1ac24e8 not 16 KB aligned |
| libfastcv.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0xe3000 % 0x4000 != 0 and LOAD end 0xe26c0 != RELRO end; writable data follows RELRO in the same page |
| libfdk-aac.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x99188 not 16 KB aligned; writable LOAD offset 0x95188 not 16 KB aligned |
| libfile_lock.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7d90 not 16 KB aligned; writable LOAD offset 0x3d90 not 16 KB aligned |
| libflipped.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x5280 not 16 KB aligned; writable LOAD offset 0x1280 not 16 KB aligned; writable LOAD vaddr 0x94e8 not 16 KB aligned; writable LOAD offset 0x14e8 not 16 KB aligned |
| libgaia_lib.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x61fb0 not 16 KB aligned; writable LOAD offset 0x5dfb0 not 16 KB aligned |
| libgeckox_bspatch.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1fa40 not 16 KB aligned; writable LOAD offset 0x1ba40 not 16 KB aligned |
| libgifimage.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfb30 not 16 KB aligned; writable LOAD offset 0xbb30 not 16 KB aligned |
| libgodzilla-sysopt.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbb80 not 16 KB aligned; writable LOAD offset 0x7b80 not 16 KB aligned |
| libhelios_bm.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7ce0 not 16 KB aligned; writable LOAD offset 0x3ce0 not 16 KB aligned |
| libicu.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x16000 % 0x4000 != 0 and LOAD end 0x151d8 != RELRO end; writable data follows RELRO in the same page |
| libiesapplogger.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13ab8 not 16 KB aligned; writable LOAD offset 0xfab8 not 16 KB aligned |
| libimage_processing_util_jni.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0xa5c0 not 16 KB aligned; writable LOAD offset 0x65c0 not 16 KB aligned; writable LOAD vaddr 0xe968 not 16 KB aligned; writable LOAD offset 0x6968 not 16 KB aligned; (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa968 != RELRO end; writable data follows RELRO in the same page |
| libimagepipeline.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x43758 not 16 KB aligned; writable LOAD offset 0x3f758 not 16 KB aligned |
| libjato.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x72180 not 16 KB aligned; writable LOAD offset 0x6e180 not 16 KB aligned |
| libjazz.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x36340 not 16 KB aligned; writable LOAD offset 0x32340 not 16 KB aligned |
| libkeva.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x4e368 not 16 KB aligned; writable LOAD offset 0x4a368 not 16 KB aligned |
| libkrypton.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x183000 % 0x4000 != 0 and LOAD end 0x1821e0 != RELRO end; writable data follows RELRO in the same page |
| liblynx.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x34a000 % 0x4000 != 0 and LOAD end 0x3498d8 != RELRO end; writable data follows RELRO in the same page |
| liblynx_krypton.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8500 != RELRO end; writable data follows RELRO in the same page |
| liblynx_v8_bridge.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x1a000 % 0x4000 != 0 and LOAD end 0x19050 != RELRO end; writable data follows RELRO in the same page |
| liblynxsecurity.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8338 != RELRO end; writable data follows RELRO in the same page |
| liblynxtrace.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x9000 % 0x4000 != 0 and LOAD end 0x8528 != RELRO end; writable data follows RELRO in the same page |
| libmetasec_ov.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1de7b8 not 16 KB aligned; writable LOAD offset 0x1da7b8 not 16 KB aligned |
| libmonitorcollector-lib.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x4d448 not 16 KB aligned; writable LOAD offset 0x49448 not 16 KB aligned |
| libnapi.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x3e000 % 0x4000 != 0 and LOAD end 0x3d160 != RELRO end; writable data follows RELRO in the same page |
| libnative-filters.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbd60 not 16 KB aligned; writable LOAD offset 0x7d60 not 16 KB aligned |
| libnewep.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfbd8 not 16 KB aligned; writable LOAD offset 0xbbd8 not 16 KB aligned |
| libnpth.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x2d960 not 16 KB aligned; writable LOAD offset 0x29960 not 16 KB aligned; writable LOAD vaddr 0x32fa8 not 16 KB aligned; writable LOAD offset 0x2afa8 not 16 KB aligned; (VirtAddr+MemSiz)=0x2f000 % 0x4000 != 0 and LOAD end 0x2efa8 != RELRO end; writable data follows RELRO in the same page |
| libnpth_bt.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x52f0 not 16 KB aligned; writable LOAD offset 0x12f0 not 16 KB aligned; writable LOAD vaddr 0x9548 not 16 KB aligned; writable LOAD offset 0x1548 not 16 KB aligned; (VirtAddr+MemSiz)=0x6000 % 0x4000 != 0 and LOAD end 0x5548 != RELRO end; writable data follows RELRO in the same page |
| libnpth_dl.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x9f70 not 16 KB aligned; writable LOAD offset 0x5f70 not 16 KB aligned; writable LOAD vaddr 0xe320 not 16 KB aligned; writable LOAD offset 0x6320 not 16 KB aligned; (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa320 != RELRO end; writable data follows RELRO in the same page |
| libnpth_dumper.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x188b0 not 16 KB aligned; writable LOAD offset 0x148b0 not 16 KB aligned; writable LOAD vaddr 0x1d5c8 not 16 KB aligned; writable LOAD offset 0x155c8 not 16 KB aligned; (VirtAddr+MemSiz)=0x1a000 % 0x4000 != 0 and LOAD end 0x195c8 != RELRO end; writable data follows RELRO in the same page |
| libnpth_fd_tracker.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0xc9f0 not 16 KB aligned; writable LOAD offset 0x89f0 not 16 KB aligned; writable LOAD vaddr 0x10f90 not 16 KB aligned; writable LOAD offset 0x8f90 not 16 KB aligned; (VirtAddr+MemSiz)=0xd000 % 0x4000 != 0 and LOAD end 0xcf90 != RELRO end; writable data follows RELRO in the same page |
| libnpth_fp_unw.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x4e70 not 16 KB aligned; writable LOAD offset 0xe70 not 16 KB aligned; (VirtAddr+MemSiz)=0x6000 % 0x4000 != 0 and LOAD end 0x50b8 != RELRO end; writable data follows RELRO in the same page |
| libnpth_heap_tracker.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0xdb30 not 16 KB aligned; writable LOAD offset 0x9b30 not 16 KB aligned; writable LOAD vaddr 0x12008 not 16 KB aligned; writable LOAD offset 0xa008 not 16 KB aligned; (VirtAddr+MemSiz)=0xf000 % 0x4000 != 0 and LOAD end 0xe008 != RELRO end; writable data follows RELRO in the same page |
| libnpth_logcat.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7460 not 16 KB aligned; writable LOAD offset 0x3460 not 16 KB aligned; writable LOAD vaddr 0xb810 not 16 KB aligned; writable LOAD offset 0x3810 not 16 KB aligned |
| libnpth_ref_monitor.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x9f90 not 16 KB aligned; writable LOAD offset 0x5f90 not 16 KB aligned; writable LOAD vaddr 0xe578 not 16 KB aligned; writable LOAD offset 0x6578 not 16 KB aligned; (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa578 != RELRO end; writable data follows RELRO in the same page |
| libnpth_repair.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x9d60 not 16 KB aligned; writable LOAD offset 0x5d60 not 16 KB aligned; writable LOAD vaddr 0xe2d0 not 16 KB aligned; writable LOAD offset 0x62d0 not 16 KB aligned; (VirtAddr+MemSiz)=0xb000 % 0x4000 != 0 and LOAD end 0xa2d0 != RELRO end; writable data follows RELRO in the same page |
| libnpth_tls_monitor.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7330 not 16 KB aligned; writable LOAD offset 0x3330 not 16 KB aligned; writable LOAD vaddr 0xb660 not 16 KB aligned; writable LOAD offset 0x3660 not 16 KB aligned |
| libnpth_unw.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x98f0 not 16 KB aligned; writable LOAD offset 0x58f0 not 16 KB aligned; writable LOAD vaddr 0xdda8 not 16 KB aligned; writable LOAD offset 0x5da8 not 16 KB aligned; (VirtAddr+MemSiz)=0xa000 % 0x4000 != 0 and LOAD end 0x9da8 != RELRO end; writable data follows RELRO in the same page |
| libnpth_unwind.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x37f70 not 16 KB aligned; writable LOAD offset 0x33f70 not 16 KB aligned; writable LOAD vaddr 0x3dae0 not 16 KB aligned; writable LOAD offset 0x35ae0 not 16 KB aligned; (VirtAddr+MemSiz)=0x3a000 % 0x4000 != 0 and LOAD end 0x39ae0 != RELRO end; writable data follows RELRO in the same page |
| libnpth_vm_monitor.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x10bc0 not 16 KB aligned; writable LOAD offset 0xcbc0 not 16 KB aligned; writable LOAD vaddr 0x15290 not 16 KB aligned; writable LOAD offset 0xd290 not 16 KB aligned; (VirtAddr+MemSiz)=0x12000 % 0x4000 != 0 and LOAD end 0x11290 != RELRO end; writable data follows RELRO in the same page |
| libnpth_xasan.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0xd2f0 not 16 KB aligned; writable LOAD offset 0x92f0 not 16 KB aligned; writable LOAD vaddr 0x11800 not 16 KB aligned; writable LOAD offset 0x9800 not 16 KB aligned; (VirtAddr+MemSiz)=0xe000 % 0x4000 != 0 and LOAD end 0xd800 != RELRO end; writable data follows RELRO in the same page |
| liboecsec_ov.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13c1e0 not 16 KB aligned; writable LOAD offset 0x1381e0 not 16 KB aligned; writable LOAD vaddr 0x14fec0 not 16 KB aligned; writable LOAD offset 0x147ec0 not 16 KB aligned |
| libopus.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x67640 not 16 KB aligned; writable LOAD offset 0x63640 not 16 KB aligned |
| liborbuculum.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x62200 not 16 KB aligned; writable LOAD offset 0x5e200 not 16 KB aligned |
| liborbuculumadapter.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x236e8 not 16 KB aligned; writable LOAD offset 0x1f6e8 not 16 KB aligned |
| libpns_ttmachine_adapter.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x61f38 not 16 KB aligned; writable LOAD offset 0x5df38 not 16 KB aligned |
| libpreload.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x462bb8 not 16 KB aligned; writable LOAD offset 0x45ebb8 not 16 KB aligned |
| libprofiler.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x71d50 not 16 KB aligned; writable LOAD offset 0x6dd50 not 16 KB aligned; writable LOAD vaddr 0x7a780 not 16 KB aligned; writable LOAD offset 0x72780 not 16 KB aligned; (VirtAddr+MemSiz)=0x77000 % 0x4000 != 0 and LOAD end 0x76780 != RELRO end; writable data follows RELRO in the same page |
| libpumbaa-network.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfc08 not 16 KB aligned; writable LOAD offset 0xbc08 not 16 KB aligned |
| libquick.so | NOT_ALIGNED | RELRO_ALIGN | (VirtAddr+MemSiz)=0x1a6000 % 0x4000 != 0 and LOAD end 0x1a5230 != RELRO end; writable data follows RELRO in the same page |
| libserval_svg.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x44d98 not 16 KB aligned; writable LOAD offset 0x40d98 not 16 KB aligned |
| libshadowhook.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x16510 not 16 KB aligned; writable LOAD offset 0x12510 not 16 KB aligned; writable LOAD vaddr 0x1ac68 not 16 KB aligned; writable LOAD offset 0x12c68 not 16 KB aligned; (VirtAddr+MemSiz)=0x17000 % 0x4000 != 0 and LOAD end 0x16c68 != RELRO end; writable data follows RELRO in the same page |
| libshadowhook_nothing.so | NOT_ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, RELRO_ALIGN | writable LOAD vaddr 0x41d8 not 16 KB aligned; writable LOAD offset 0x1d8 not 16 KB aligned; (VirtAddr+MemSiz)=0x5000 % 0x4000 != 0 and LOAD end 0x4268 != RELRO end; writable data follows RELRO in the same page |
| libsscronet.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN, LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x570500 not 16 KB aligned; writable LOAD offset 0x56c500 not 16 KB aligned; writable LOAD vaddr 0x59a700 not 16 KB aligned; writable LOAD offset 0x592700 not 16 KB aligned |
| libstatic-webp.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x63248 not 16 KB aligned; writable LOAD offset 0x5f248 not 16 KB aligned |
| libsysoptimizer.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x57130 not 16 KB aligned; writable LOAD offset 0x53130 not 16 KB aligned |
| libtexturerender_native.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x13a48 not 16 KB aligned; writable LOAD offset 0xfa48 not 16 KB aligned |
| libttboringssl.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x61a28 not 16 KB aligned; writable LOAD offset 0x5da28 not 16 KB aligned |
| libttcrypto.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x122438 not 16 KB aligned; writable LOAD offset 0x11e438 not 16 KB aligned |
| libttdemux.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xf590 not 16 KB aligned; writable LOAD offset 0xb590 not 16 KB aligned |
| libttffmpeg.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x33c518 not 16 KB aligned; writable LOAD offset 0x338518 not 16 KB aligned |
| libttheif_dec.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3b988 not 16 KB aligned; writable LOAD offset 0x37988 not 16 KB aligned |
| libttmplayer.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3808c0 not 16 KB aligned; writable LOAD offset 0x37c8c0 not 16 KB aligned |
| libttmverify.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7c70 not 16 KB aligned; writable LOAD offset 0x3c70 not 16 KB aligned |
| libttmverifylite.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbc40 not 16 KB aligned; writable LOAD offset 0x7c40 not 16 KB aligned |
| libttr.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xef208 not 16 KB aligned; writable LOAD offset 0xeb208 not 16 KB aligned |
| libttvesdk.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xc5fd80 not 16 KB aligned; writable LOAD offset 0xc5bd80 not 16 KB aligned |
| liburiparser.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x1bb78 not 16 KB aligned; writable LOAD offset 0x17b78 not 16 KB aligned |
| libvcbasekit.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x3a3b8 not 16 KB aligned; writable LOAD offset 0x363b8 not 16 KB aligned |
| libvcn.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x35728 not 16 KB aligned; writable LOAD offset 0x31728 not 16 KB aligned |
| libvcnverify.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x7c78 not 16 KB aligned; writable LOAD offset 0x3c78 not 16 KB aligned |
| libvcnverifylite.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xbc90 not 16 KB aligned; writable LOAD offset 0x7c90 not 16 KB aligned |
| libvideodec.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xfd88 not 16 KB aligned; writable LOAD offset 0xbd88 not 16 KB aligned |
| libwcdb.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0xc8820 not 16 KB aligned; writable LOAD offset 0xc4820 not 16 KB aligned |
| libwhisper.so | COVERS_LOAD_REMAINDER | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x9da0 not 16 KB aligned; writable LOAD offset 0x5da0 not 16 KB aligned |
| libyuv.so | ALIGNED | LOAD_VADDR_ALIGN, LOAD_OFFSET_ALIGN | writable LOAD vaddr 0x36ba8 not 16 KB aligned; writable LOAD offset 0x32ba8 not 16 KB aligned |
