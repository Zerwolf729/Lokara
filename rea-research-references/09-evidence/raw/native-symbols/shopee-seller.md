# Native symbol survey — shopee-seller

Generated: 2026-12-16T14:55:32.358Z
Library dir: `00-reference-apks/shopee-seller/decoded/config.arm64_v8a/lib/arm64-v8a`
Method: `llvm-readelf -h` for architecture, `llvm-readelf --dyn-syms -W` for dynamic symbols.
A `Java_*` or `JNI_OnLoad` export proves a JNI entry point exists in the binary.
It does not prove the entry point was invoked at runtime.

## Summary

| Metric | Value |
|---|---:|
| Entries in lib dir | 159 |
| ELF libraries | 159 |
| Non-ELF entries | 0 |
| Architectures | ELF64/AArch64 |
| Libraries exporting JNI symbols | 95 |
| Total JNI exports | 834 |
| Total exported functions | 65282 |

## Libraries with JNI exports

| Library | JNI exports | Exported funcs | Machine | Sample exports |
|---|---:|---:|---|---|
| libzstd-jni-1.5.7-4.so | 148 | 719 | AArch64 | Java_com_github_luben_zstd_ZstdDirectBufferCompressingStreamNoFinalizer_initCStream<br>Java_com_github_luben_zstd_ZstdInputStreamNoFinalizer_decompressStream<br>Java_com_github_luben_zstd_Zstd_chainLogMin |
| librtc_voice_engine.so | 130 | 503 | AArch64 | Java_com_rtc_voiceengine_api_setUserRole<br>Java_com_rtc_voiceengine_NativeEngine_setServerMode<br>Java_com_rtc_voiceengine_api_kickOtherFromChannel |
| libsszrtmp.so | 112 | 459 | AArch64 | Java_com_shopee_sz_yasea_szlibrtmp_SZRtmpFlvMuxerV2_writeVideoWithSei2<br>Java_com_shopee_sz_yasea_szlibrtmp_SSZRtmpClient_nativeClose<br>Java_com_shopee_sz_yasea_szlibrtmp_SZRtmpFlvMuxerV2_read |
| libzbar.so | 48 | 288 | AArch64 | Java_com_yanzhenjie_zbar_Symbol_getType<br>Java_com_yanzhenjie_zbar_Image_setCrop__IIII<br>Java_com_yanzhenjie_zbar_SymbolSet_destroy |
| libmedia_sdk.so | 42 | 82 | AArch64 | Java_com_shopee_sz_mediasdk_medianative_sdk_gif_GifInfoHandle_restoreSavedState<br>Java_com_shopee_sz_mediasdk_medianative_sdk_gif_GifInfoHandle_extractNativeFileDescriptor<br>Java_com_shopee_sz_mediasdk_medianative_sdk_gif_GifInfoHandle_initTexImageDescriptor |
| libeuler_engine_jni.so | 34 | 1375 | AArch64 | Java_com_shopee_sz_mmusdk_EulerEngine_getStringArrayResult<br>Java_com_shopee_sz_mmusdk_EulerEngine_algorithmReset<br>Java_com_shopee_sz_mmusdk_EulerEngine_getPoint3Result |
| libhummer-hermes_new.so | 30 | 249 | AArch64 | Java_com_shopee_leego_js_core_engine_jsc_jni_JavaScriptRuntime_dumpRN<br>Java_com_shopee_leego_js_core_engine_jsc_jni_JavaScriptRuntime_evaluateJavaScriptFileNative<br>Java_com_shopee_leego_js_core_engine_jsc_jni_JavaScriptRuntime_dump |
| libsszffmpegdec.so | 26 | 92 | AArch64 | Java_com_shopee_sz_ffmpeg_FfmpegLibrary_ffmpegHasDecoder<br>Java_com_shopee_sz_ffmpeg_SZFfmpegVideo_nativeStop<br>Java_com_shopee_sz_ffmpeg_FfmpegExoVideoDecoder_flushing |
| libspxlog.so | 16 | 48 | AArch64 | Java_com_shopee_mars_xlog_Xlog_setAppenderMode<br>Java_com_shopee_mars_xlog_Xlog_setMaxAliveTime<br>Java_com_shopee_mars_xlog_Xlog_getXlogInstance |
| libkef.so | 13 | 132 | AArch64 | Java_com_shopee_huatuo_kef_log_DisableLog_hookDisableLog<br>Java_com_shopee_huatuo_kef_verify_DisableVerifyClass_disableVerifyClass<br>Java_com_shopee_huatuo_kef_memory_ExcludeLargeObject_excludeLargeObjectOOM |
| libnative-ic-auto-capture.so | 13 | 1099 | AArch64 | Java_com_shopee_iv_icautocapture_AutoCaptureProcessor_nativeReceiveDetection<br>Java_com_shopee_iv_icautocapture_AutoCaptureProcessor_nativeCreateInstance<br>Java_com_shopee_iv_icautocapture_AutoCaptureProcessor_00024Companion_nativeGetDefaultConfig |
| libavif_android.so | 12 | 1117 | AArch64 | Java_org_aomedia_avif_android_AvifDecoder_createDecoder<br>Java_org_aomedia_avif_android_AvifDecoder_nextFrame<br>Java_org_aomedia_avif_android_AvifDecoder_decode |
| libmarsxlog.so | 12 | 58 | AArch64 | Java_com_tencent_mars_xlog_Xlog_setLogLevel<br>Java_com_tencent_mars_xlog_Xlog_appenderOpen<br>JNI_OnLoad |
| libfaststack.so | 11 | 1300 | AArch64 | Java_com_shopee_luban_faststack_FastStack_nativeMonitoringBlockingGc<br>Java_com_shopee_luban_faststack_FastStack_nativeDumpMethod<br>Java_com_shopee_luban_faststack_FastStack_nativeFastJavaStacktrace1 |
| libifd-native-lib.so | 11 | 79 | AArch64 | Java_com_shopee_iv_inhousefacedetection_LogToFile_setFilePath<br>Java_com_shopee_iv_inhousefacedetection_IVInhouseFaceDetection_nativeReleaseFeedImage<br>Java_com_shopee_iv_inhousefacedetection_LogToFile_log |
| libcpu.so | 10 | 46 | AArch64 | Java_com_shopee_luban_cpu_CpuNativeImpl_nFixStackTraceTimeout<br>Java_com_shopee_luban_cpu_CpuNativeImpl_nGetStackTraceByTid<br>Java_com_shopee_luban_cpu_CpuNativeImpl_nGetTidFromThread |
| libscannative.so | 9 | 3631 | AArch64 | Java_com_huawei_hms_scankit_util_OpencvJNI_sharpen<br>Java_com_huawei_hms_scankit_util_OpencvJNI_removeMoirePattern<br>Java_com_huawei_hms_scankit_util_OpencvJNI_imageRotate |
| libmessagedigestwrapper.so | 8 | 1355 | AArch64 | Java_com_shopee_messagedigestwrapper_SHPMSGDIG_nativeDigestTitaniumStream<br>Java_com_shopee_messagedigestwrapper_SHPMSGDIG_nativeDigestDiamondStream<br>Java_com_shopee_messagedigestwrapper_SHPMSGDIG_nativeCreateDiamondStream |
| libshook.so | 8 | 344 | AArch64 | Java_com_shopee_shook_opt_ShookJNI_stopGcSuppression<br>Java_com_shopee_shook_opt_ShookJNI_unHookSetStopped<br>JNI_OnLoad |
| libfastjsstack.so | 7 | 388 | AArch64 | Java_com_shopee_luban_fastjsstack_FastJSStack_init<br>Java_com_shopee_luban_fastjsstack_FastJSStack_nativeStartSampling<br>Java_com_shopee_luban_fastjsstack_FastJSStack_nativeGetJSStack |
| libkoom-java.so | 7 | 209 | AArch64 | Java_com_shopee_luban_module_koom_business_dump_ForkJvmHeapDumper_exitProcess<br>Java_com_shopee_luban_module_koom_business_dump_StripHprofHeapDumper_hprofName<br>Java_com_shopee_luban_module_koom_business_dump_ForkJvmHeapDumper_suspendAndFork |
| libvad-native-lib.so | 7 | 51 | AArch64 | Java_com_shopee_mpidspeechtotext_audio_VADNativeBridge_release<br>Java_com_shopee_mpidspeechtotext_audio_VADNativeBridge_initialize<br>Java_com_shopee_mpidspeechtotext_audio_VADNativeBridge_isInitialized |
| libanr.so | 6 | 418 | AArch64 | Java_com_shopee_luban_module_anr_business_AnrModule_dumpForSigQuit<br>Java_com_shopee_luban_module_anr_business_AnrCommon_getBuildId<br>Java_com_shopee_luban_module_anr_business_AnrCommon_getHookStatus |
| libjsijniprofiler.so | 6 | 23 | AArch64 | Java_com_facebook_hermes_instrumentation_HermesRuntimeInstrumentation_dumpHermesHeapNative<br>JNI_OnLoad<br>Java_com_facebook_hermes_instrumentation_HermesRuntimeInstrumentation_stopTrackingHeapObjectStackTracesNative |
| libnative-silent-pw.so | 6 | 282 | AArch64 | Java_com_shopee_silentlivenesscheckpw_core_LivenessCheckProcessor_nativeDestroyInstance<br>Java_com_shopee_silentlivenesscheckpw_core_LivenessCheckProcessor_nativeReceiveDetection<br>Java_com_shopee_silentlivenesscheckpw_core_LivenessCheckProcessor_nativeGetFaceFilePath |
| libtracker-mmap.so | 6 | 155 | AArch64 | Java_com_shopee_shopeetracker_data_mmap_MMAPProcessor_nativeClearData<br>Java_com_shopee_shopeetracker_data_mmap_MMAPProcessor_nativeCheckAvailable<br>Java_com_shopee_shopeetracker_data_mmap_MMAPProcessor_nativeInitSuccess |
| libalc_minimp4_muxer.so | 4 | 4 | AArch64 | Java_com_shopee_livenesscheckaurora_video_MiniMp4BitmapEncoder_nativeFinish<br>Java_com_shopee_livenesscheckaurora_video_MiniMp4BitmapEncoder_nativeWriteH264<br>Java_com_shopee_livenesscheckaurora_video_MiniMp4BitmapEncoder_nativeRelease |
| libfeniks.so | 4 | 607 | AArch64 | Java_com_shopee_feniks_module_feniks_FeniksBridge_childDirectStartMonitor<br>Java_com_shopee_feniks_module_feniks_FeniksBridge_childIndirectStartMonitor<br>Java_com_shopee_feniks_module_feniks_FeniksBridge_setCode |
| liblooper.so | 4 | 142 | AArch64 | JNI_OnLoad<br>Java_com_shopee_luban_module_looper_business_monitor_TouchEventMonitor_startInputProtectorV3<br>Java_com_shopee_luban_module_looper_business_monitor_TouchEventMonitor_installTouchEventMonitor |
| libnative-crash.so | 4 | 165 | AArch64 | Java_com_shopee_luban_module_nativecrash_business_NativeCrashCommon_testNativeCrash<br>JNI_OnLoad<br>Java_com_shopee_luban_module_nativecrash_business_NativeCrashCommon_installNativeCrashMonitor |
| libaffinity.so | 3 | 4 | AArch64 | Java_com_shopee_affinity_SocAffinity_getAffinity<br>Java_com_shopee_affinity_SocAffinity_getCores<br>Java_com_shopee_affinity_SocAffinity_setAffinity |
| libjnihook.so | 3 | 1412 | AArch64 | Java_com_shopee_hook_jnihook_NativeLib_printReferenceTables<br>JNI_OnLoad<br>Java_com_shopee_hook_jnihook_NativeLib_safeStackTrace |
| libjsiexecutor.so | 3 | 36 | AArch64 | Java_com_shopee_sz_reactnative_SSZJSIExecutor_nativeCleanup<br>Java_com_shopee_sz_reactnative_SSZJSIExecutor_nativeEvaluateScript<br>Java_com_shopee_sz_reactnative_SSZJSIExecutor_nativeInitialize |
| libnative-aurora.so | 3 | 506 | AArch64 | Java_com_shopee_livenesscheckaurora_core_LivenessCheckProcessor_nativeReceiveDetection<br>Java_com_shopee_livenesscheckaurora_core_LivenessCheckProcessor_nativeDestroyInstance<br>Java_com_shopee_livenesscheckaurora_core_LivenessCheckProcessor_nativeCreateInstance |
| libun7zip.so | 3 | 113 | AArch64 | Java_com_hzy_lib7z_Z7Extractor_nGetLzmaVersion<br>Java_com_hzy_lib7z_Z7Extractor_nExtractFile<br>Java_com_hzy_lib7z_Z7Extractor_nExtractAsset |
| libNornTarget.so | 2 | 3 | AArch64 | JNI_OnLoad<br>Java_com_shopee_norns_sample_target_SoTarget_getTargetString |
| libPNCT.so | 2 | 6 | AArch64 | Java_com_shopee_demoluban_portal_PortalTestDemo_testMMap<br>Java_com_shopee_demoluban_portal_PortalTestDemo_triggerNativeCrash |
| libfork_unwind.so | 2 | 57 | AArch64 | Java_com_shopee_luban_module_nativecrash_business_NativeCrashForkMain_dump<br>Java_com_shopee_luban_module_nativecrash_business_NativeCrashModule_realGetinaryArch |
| libreflect.so | 2 | 10 | AArch64 | Java_com_shopee_luban_base_reflect_BootstrapClass_invoke<br>JNI_OnLoad |
| libtoolChecker.so | 2 | 3 | AArch64 | Java_com_scottyab_rootbeer_RootBeerNative_setLogDebugMessages<br>Java_com_scottyab_rootbeer_RootBeerNative_checkForRoot |
| libGXAnalyzeAndroid.so | 1 | 60 | AArch64 | JNI_OnLoad |
| libSargeras.so | 1 | 36 | AArch64 | JNI_OnLoad |
| libSulfuras.so | 1 | 26 | AArch64 | JNI_OnLoad |
| libbinder_call.so | 1 | 442 | AArch64 | Java_com_shopee_luban_base_bindercall_BinderCall_init |
| libbsdiff-lib.so | 1 | 35 | AArch64 | Java_com_shopee_bsdiff_BSDiff_bsPatch |
| libbytehook.so | 1 | 20 | AArch64 | JNI_OnLoad |
| libfabricjni.so | 1 | 4045 | AArch64 | JNI_OnLoad |
| libfbjni.so | 1 | 237 | AArch64 | JNI_OnLoad |
| libfbjni_v2.so | 1 | 239 | AArch64 | JNI_OnLoad |
| libffmpegsztool.so | 1 | 81 | AArch64 | JNI_OnLoad |
| libhermes-executor-release.so | 1 | 370 | AArch64 | JNI_OnLoad |
| libhermes_executor_v2.so | 1 | 230 | AArch64 | JNI_OnLoad |
| libhermesinstancejni.so | 1 | 26 | AArch64 | JNI_OnLoad |
| libimagepipeline.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libio.so | 1 | 19 | AArch64 | Java_com_shopee_luban_module_io_business_IOTask_installIOMonitor |
| libjscexecutor_v2.so | 1 | 219 | AArch64 | JNI_OnLoad |
| libjscinstance.so | 1 | 128 | AArch64 | JNI_OnLoad |
| libjsijniprofiler_v2.so | 1 | 9 | AArch64 | JNI_OnLoad |
| liblivpo.so | 1 | 151 | AArch64 | JNI_OnLoad |
| liblogger.so | 1 | 2 | AArch64 | Java_com_shopee_luban_base_logger_LLog_nativePrintCompleteLog |
| libluban-nativeleak.so | 1 | 5796 | AArch64 | JNI_OnLoad |
| libmapbufferjni.so | 1 | 44 | AArch64 | JNI_OnLoad |
| libmedia_common.so | 1 | 63 | AArch64 | JNI_OnLoad |
| libmedia_mmc.so | 1 | 44 | AArch64 | JNI_OnLoad |
| libmedia_mmu.so | 1 | 67 | AArch64 | JNI_OnLoad |
| libmmcxlog.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libmmkv.so | 1 | 318 | AArch64 | JNI_OnLoad |
| libnative-filters.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libnative-imagetranscoder.so | 1 | 134 | AArch64 | JNI_OnLoad |
| libnorn.so | 1 | 2 | AArch64 | Java_com_appsflyer_internal_AFz1zSDK_merge |
| libreact_newarchdefaults.so | 1 | 162 | AArch64 | JNI_OnLoad |
| libreactnativeblob.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libreactnativeblob_v2.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libreactnativejni.so | 1 | 892 | AArch64 | JNI_OnLoad |
| libreactnativejni_v2.so | 1 | 1010 | AArch64 | JNI_OnLoad |
| libreactperfloggerjni.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libreflect_v2.so | 1 | 3 | AArch64 | JNI_OnLoad |
| librninstance.so | 1 | 327 | AArch64 | JNI_OnLoad |
| libshadowhook.so | 1 | 31 | AArch64 | JNI_OnLoad |
| libshopee_rn_jsi.so | 1 | 438 | AArch64 | JNI_OnLoad |
| libshopeeaegis.so | 1 | 179 | AArch64 | JNI_OnLoad |
| libshp_weaknetwork.so | 1 | 1404 | AArch64 | JNI_OnLoad |
| libshpssdk.so | 1 | 1 | AArch64 | JNI_OnLoad@@VERS_1.0 |
| libsszenc.so | 1 | 106 | AArch64 | JNI_OnLoad |
| libsszgraphicbuffer.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libsszhardwarebuffer.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libsszmediasdk.so | 1 | 280 | AArch64 | JNI_OnLoad |
| libstacklens.so | 1 | 1454 | AArch64 | JNI_OnLoad |
| libturbomodulejsijni.so | 1 | 123 | AArch64 | JNI_OnLoad |
| libuimanagerjni.so | 1 | 57 | AArch64 | JNI_OnLoad |
| libvideoperf-trace-jsi.so | 1 | 121 | AArch64 | JNI_OnLoad |
| libvideoperf-trace.so | 1 | 70 | AArch64 | JNI_OnLoad@@LIBAPP |
| libvideoperf.so | 1 | 4 | AArch64 | JNI_OnLoad |
| libyoga.so | 1 | 229 | AArch64 | JNI_OnLoad |
| libyoga_v2.so | 1 | 231 | AArch64 | JNI_OnLoad |

## Non-ELF entries

None.

