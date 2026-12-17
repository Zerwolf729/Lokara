# Native symbol survey — tokopedia-seller

Generated: 2026-12-16T14:56:32.932Z
Library dir: `00-reference-apks/tokopedia-seller/decoded/config.arm64_v8a/lib/arm64-v8a`
Method: `llvm-readelf -h` for architecture, `llvm-readelf --dyn-syms -W` for dynamic symbols.
A `Java_*` or `JNI_OnLoad` export proves a JNI entry point exists in the binary.
It does not prove the entry point was invoked at runtime.

## Summary

| Metric | Value |
|---|---:|
| Entries in lib dir | 116 |
| ELF libraries | 116 |
| Non-ELF entries | 0 |
| Architectures | ELF64/AArch64 |
| Libraries exporting JNI symbols | 79 |
| Total JNI exports | 5836 |
| Total exported functions | 30581 |

## Libraries with JNI exports

| Library | JNI exports | Exported funcs | Machine | Sample exports |
|---|---:|---:|---|---|
| libNLEEditorJni.so | 3233 | 3451 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEEditorJniJNI_NLETimeSpaceNode_1getRelativeHeight<br>Java_com_bytedance_ies_nle_editor_1jni_NLEEditorJniJNI_delete_1PairUIntUInt<br>Java_com_bytedance_ies_nle_editor_1jni_NLEEditorJniJNI_NLEMattingStroke_1getParams |
| libNLEMediaJni.so | 816 | 816 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEMediaJniJNI_NLEVideoSWEncodeSettings_1mGop_1set<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaJniJNI_NLEVQScoreResult_1processedFrames_1get<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaJniJNI_NLEResourceManager_1director_1connect |
| libNLEMediaPublicJni.so | 475 | 1653 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEMediaPublicJniJNI_NLEMediaSettingsController_1setForceDetectForFirstFrameByClip<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaPublicJniJNI_NLEBrushStateCallbackWrapper_1onStateChangeSwigExplicitNLEBrushStateCallbackWrapper<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaPublicJniJNI_new_1INLEApplyPatchCallback |
| libNLETemplateModelJni.so | 312 | 859 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLETemplateJNI_INLETemplateMattingService_1change_1ownership<br>Java_com_bytedance_ies_nle_editor_1jni_NLETemplateJNI_NLEMappingNode_1getKeyClassName<br>Java_com_bytedance_ies_nle_editor_1jni_NLETemplateJNI_TemplateInfo_1getParentTemplateId |
| libjato.so | 164 | 164 | AArch64 | Java_com_bytedance_common_jato_gfx_GLBoost_nativePromote<br>Java_com_bytedance_common_jato_memory_NonMovingSpaceOpt_printHeapStatus<br>Java_com_bytedance_common_jato_jit_JitCodeCacheExpand_enableSmallPattern |
| libsysoptimizer.so | 145 | 162 | AArch64 | Java_com_bytedance_sysoptimizer_BLASTBufferFix_nStart<br>Java_com_bytedance_sysoptimizer_JemallocAllocatorOptimizer_do_1arena_1retain_1grow_1limit<br>Java_com_bytedance_sysoptimizer_HeapGCOptimizer_getCurrentRegionSpaceSize |
| libNLEResourcesDAVJni.so | 121 | 180 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEResourcesDAVJNI_NLEModelDownloaderParams_1lokiAppId_1set<br>Java_com_bytedance_ies_nle_editor_1jni_NLEResourcesDAVJNI_NLEModelDownloaderParams_1getAppID<br>Java_com_bytedance_ies_nle_editor_1jni_NLEResourcesDAVJNI_NLEResourceDownloadCallback_1onSuccess |
| libNLEMediaRemoteJni.so | 84 | 102 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEMediaRemoteJniJNI_NLEMediaRemoteConfig_1service_1get<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaRemoteJniJNI_NLEMediaRemoteConfig_1uploader_1set<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaRemoteJniJNI_NLEModelExportListenerWrapper_1onCompileDoneSwigExplicitNLEModelExportListenerWrapper |
| libeffect.so | 74 | 947 | AArch64 | Java_com_bef_effectsdk_BEFEffectNative_nativeSetCameraPosition<br>Java_com_bef_effectsdk_algorithm_GeneralObjDetector_nativeCreate<br>Java_com_bef_effectsdk_ImgporcUtils_nativeCorrectPerspective |
| libbytebench.so | 73 | 442 | AArch64 | Java_com_benchmark_strategy_nativePort_ByteBenchStrategyPort_native_1obtainStrStrategy<br>Java_com_benchmark_runtime_nativePort_ByteBenchContextPort_native_1init<br>Java_com_benchmark_ByteBenchBundle_nativeCreate |
| libbdzstd.so | 53 | 69 | AArch64 | Java_com_bytedance_compression_zstd_ZstdCompress_defaultCompressionLevel<br>Java_com_bytedance_compression_zstd_ZstdOutputStreamNoFinalizer_flushStream<br>Java_com_bytedance_compression_zstd_ZstdCompressCtx_free |
| libaudioeffect.so | 37 | 550 | AArch64 | Java_com_mammon_audiosdk_bridge_SAMICoreHostBridge_VopEngine_1native_1getCurrentState@@MAMMON<br>Java_com_mammon_audiosdk_bridge_SAMICoreHostBridge_Native_1SAMICoreUnregisterLogger@@MAMMON<br>Java_com_mammon_audiosdk_bridge_SAMICoreHostBridge_VopEngine_1native_1getSpeakerInfo@@MAMMON |
| libapplog_rust.so | 27 | 27 | AArch64 | Java_com_bytedance_applog_params_CommonParamsWrapper_nativeBizSetCacheCapability<br>Java_com_bytedance_applog_priority_NativeRunnable_nativeRun<br>Java_com_bytedance_applog_priority_PriorityWrapper_isEmpty |
| libbdhm_native.so | 27 | 28 | AArch64 | Java_com_bytedance_android_monitorV2_spark_1tracing_gen_JNIReachabilityFence_reachabilityFence1<br>Java_com_bytedance_android_monitorV2_spark_1tracing_gen_JNIReachabilityFence_reachabilityFence8<br>Java_com_bytedance_android_monitorV2_spark_1tracing_gen_SparkTracingNative_do_1compute |
| libcybertron_base.so | 26 | 387 | AArch64 | Java_com_ttkmedia_datacenter_api_DataCenter__1businessEvent__JIII<br>Java_com_ttkmedia_datacenter_api_DataCenter__1businessEvent__JIILjava_lang_String_2<br>Java_com_ttkmedia_datacenter_api_DataCenter__1getFloatValue |
| libdelta.so | 19 | 19 | AArch64 | Java_net_bytedance_zdplib_Delta_initPubKey<br>Java_net_bytedance_zdplib_Delta_getPublicKey<br>Java_net_bytedance_zdplib_DeltaSignerVerifier_generatePrivateKey |
| libCepEngine.so | 13 | 363 | AArch64 | Java_com_bytedance_pitaya_cep_1engine_CepEngineManager_nativeRegisterCallback<br>Java_com_bytedance_pitaya_cep_1engine_CepEngineManager_nativeConfigEngine<br>Java_com_bytedance_pitaya_cep_1engine_inner_JniCaller_init |
| liborbuculum.so | 12 | 455 | AArch64 | Java_ttp_orbu_sdk_netnative_TTPOrbuNetworkCaller_setExtraInfo<br>Java_ttp_orbu_sdk_netnative_TTPOrbuNetworkCaller_unlockPredefinedDataFlowLock<br>JNI_OnLoad |
| libtexturerender_native.so | 12 | 12 | AArch64 | Java_com_ss_texturerender_NativeWindow_nativeSetSurface<br>Java_com_ss_texturerender_NativeWindow_nativeGetHeight<br>Java_com_ss_texturerender_NativeWindow_nativeGetSurfaceFormat |
| libbuffer.so | 11 | 12 | AArch64 | Java_com_bytedance_geckox_buffer_impl_MemoryBuffer_nWrite<br>Java_com_bytedance_geckox_buffer_impl_MMapBuffer_nRelease<br>Java_com_bytedance_geckox_buffer_impl_MMapBuffer_nFlush |
| libmonitorcollector-lib.so | 9 | 405 | AArch64 | JNI_OnLoad<br>Java_com_qiyi_xhook_NativeHandler_refresh<br>Java_com_qiyi_xhook_NativeHandler_enableDebug |
| libgodzilla-sysopt.so | 8 | 34 | AArch64 | Java_com_bytedance_platform_godzilla_sysopt_ThreadHook_end<br>Java_com_bytedance_platform_godzilla_sysopt_PthreadCreateHook_start<br>Java_com_bytedance_platform_godzilla_sysopt_UbsanOpt_start |
| libpns_ttmachine_adapter.so | 8 | 28 | AArch64 | Java_com_bytedance_pns_pns_1ttmachine_1adapter_TTMAdapter_init<br>JNI_OnLoad<br>Java_com_bytedance_pns_pns_1ttmachine_1adapter_TTMAdapter_bloomFilterInsert |
| libfile_lock.so | 6 | 6 | AArch64 | Java_com_bytedance_geckox_utils_FileLock_nRelease<br>Java_com_bytedance_geckox_utils_FileLock_nGetFD<br>Java_com_bytedance_geckox_utils_FileLock_nLockFile |
| libimage_processing_util_jni.so | 6 | 6 | AArch64 | Java_androidx_camera_core_ImageProcessingUtil_nativeCopyBetweenByteBufferAndBitmap@@VERS_1.0<br>Java_androidx_camera_core_ImageProcessingUtil_nativeShiftPixel@@VERS_1.0<br>Java_androidx_camera_core_ImageProcessingUtil_nativeWriteJpegToSurface@@VERS_1.0 |
| libttmplayer.so | 4 | 127 | AArch64 | Java_com_ss_ttm_player_NativeObject_nativeRelease<br>Java_com_ss_ttm_player_MediaTransport_nativeSetFilterType<br>JNI_OnLoad |
| libttvesdk.so | 4 | 2921 | AArch64 | JNI_OnLoad<br>Java_com_ss_android_ttve_common_TESharedContext_unrefEGLDisplay<br>Java_com_ss_android_ttve_mediacodec_TEMediaCodecDecoder_nativeOnFrameAvailable |
| libnewep.so | 3 | 16 | AArch64 | Java_com_ss_ugc_effectplatform_util_EffectUtilKt_nativeCheckEffectChildrenFile<br>JNI_OnLoad<br>Java_com_ss_ugc_effectplatform_algorithm_AlgorithmModelResourceFinder_nativeCreateResourceFinder |
| libbytemonitor.so | 2 | 23 | AArch64 | Java_com_benchmark_bytemonitor_nativePort_ByteMonitorPort_nativeInit<br>JNI_OnLoad |
| libiesapplogger.so | 2 | 67 | AArch64 | JNI_OnLoad<br>Java_com_bytedance_ies_common_IESAppLogger_nativeSetSampler |
| liblynxsecurity.so | 2 | 2 | AArch64 | Java_com_bytedance_lynx_service_security_LynxSecurityService_nativeVerifySignBlock<br>Java_com_bytedance_lynx_service_security_LynxSecurityService_nativeUpdateRsaPublicKeys |
| libEncryptor.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libTTMachineCore.so | 1 | 701 | AArch64 | JNI_OnLoad |
| libalog.so | 1 | 14 | AArch64 | JNI_OnLoad |
| libavmdlbase.so | 1 | 538 | AArch64 | JNI_OnLoad |
| libavmdlp2pv2.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libbd-install.so | 1 | 1 | AArch64 | Java_com_bytedance_bdinstall_util_JNIUtils_getInInfos |
| libbdheif.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libbdsword.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libbdvideouploader.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libbytehook.so | 1 | 20 | AArch64 | JNI_OnLoad |
| libconfigcenter.so | 1 | 12 | AArch64 | JNI_OnLoad |
| libflipped.so | 1 | 8 | AArch64 | JNI_OnLoad |
| libgeckox_bspatch.so | 1 | 36 | AArch64 | Java_com_bytedance_geckox_utils_BsPatch_patch |
| libgifimage.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libhelios_bm.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libicu.so | 1 | 21 | AArch64 | JNI_OnLoad |
| libimagepipeline.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libkeva.so | 1 | 527 | AArch64 | JNI_OnLoad |
| libkrypton.so | 1 | 307 | AArch64 | JNI_OnLoad |
| liblens.so | 1 | 21 | AArch64 | JNI_OnLoad |
| liblynx.so | 1 | 565 | AArch64 | JNI_OnLoad |
| liblynx_krypton.so | 1 | 1 | AArch64 | JNI_OnLoad |
| liblynx_v8_bridge.so | 1 | 4 | AArch64 | JNI_OnLoad |
| liblynxtrace.so | 1 | 33 | AArch64 | JNI_OnLoad |
| libmetasec_ov.so | 1 | 91 | AArch64 | JNI_OnLoad |
| libnapi.so | 1 | 293 | AArch64 | JNI_OnLoad |
| libnative-filters.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libnpth.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libnpth_repair.so | 1 | 30 | AArch64 | JNI_OnLoad |
| liboecsec_ov.so | 1 | 3 | AArch64 | JNI_OnLoad |
| liborbuculumadapter.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libpreload.so | 1 | 35 | AArch64 | JNI_OnLoad |
| libprofiler.so | 1 | 7 | AArch64 | JNI_OnLoad |
| libpumbaa-network.so | 1 | 19 | AArch64 | JNI_OnLoad |
| libquick.so | 1 | 674 | AArch64 | JNI_OnLoad |
| libserval_svg.so | 1 | 32 | AArch64 | JNI_OnLoad |
| libshadowhook.so | 1 | 31 | AArch64 | JNI_OnLoad |
| libsscronet.so | 1 | 1179 | AArch64 | JNI_OnLoad |
| libstatic-webp.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libttmverify.so | 1 | 3 | AArch64 | JNI_OnLoad |
| libttmverifylite.so | 1 | 10 | AArch64 | JNI_OnLoad |
| libttr.so | 1 | 218 | AArch64 | JNI_OnLoad |
| libvcbasekit.so | 1 | 399 | AArch64 | JNI_OnLoad |
| libvcnverify.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libvcnverifylite.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libvideodec.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libwcdb.so | 1 | 289 | AArch64 | JNI_OnLoad |
| libworker.so | 1 | 36 | AArch64 | JNI_OnLoad |

## Non-ELF entries

None.

