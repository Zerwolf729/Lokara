# Native symbol survey — tokopedia-buyer

Generated: 2026-12-16T14:56:06.428Z
Library dir: `00-reference-apks/tokopedia-buyer/decoded/config.arm64_v8a/lib/arm64-v8a`
Method: `llvm-readelf -h` for architecture, `llvm-readelf --dyn-syms -W` for dynamic symbols.
A `Java_*` or `JNI_OnLoad` export proves a JNI entry point exists in the binary.
It does not prove the entry point was invoked at runtime.

## Summary

| Metric | Value |
|---|---:|
| Entries in lib dir | 192 |
| ELF libraries | 187 |
| Non-ELF entries | 5 |
| Architectures | ELF64/AArch64 |
| Libraries exporting JNI symbols | 141 |
| Total JNI exports | 8564 |
| Total exported functions | 35201 |

## Libraries with JNI exports

| Library | JNI exports | Exported funcs | Machine | Sample exports |
|---|---:|---:|---|---|
| libNLEEditorJni.so | 3319 | 3538 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEEditorJniJNI_NLEStyText_1setFloatFontSize<br>Java_com_bytedance_ies_nle_editor_1jni_NLEEditorJniJNI_NLETimeSpaceNode_1getRelativeHeight<br>Java_com_bytedance_ies_nle_editor_1jni_NLEEditorJniJNI_delete_1PairUIntUInt |
| libvolcenginertc.so | 1426 | 1573 | AArch64 | Java_com_ss_pusher_core_base_TEBundle_nativeRemove<br>Java_com_ss_ttlivestreamer_core_effect_EffectWrapper_nativeProcessTouchDownEvent<br>Java_com_ss_bytertc_engine_NativeRTCVideoFunctions_nativeSetScreenAudioStreamIndex |
| libNLEMediaJni.so | 871 | 871 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEMediaJniJNI_NLEVideoSWEncodeSettings_1mGop_1set<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaJniJNI_NLEVQScoreResult_1processedFrames_1get<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaJniJNI_NLEResourceManager_1director_1connect |
| libNLEMediaPublicJni.so | 518 | 1355 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEMediaPublicJniJNI_NLEMediaSettingsController_1setForceDetectForFirstFrameByClip<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaPublicJniJNI_NLEBrushStateCallbackWrapper_1onStateChangeSwigExplicitNLEBrushStateCallbackWrapper<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaPublicJniJNI_new_1INLEApplyPatchCallback |
| libEffectEditorJni.so | 404 | 404 | AArch64 | Java_com_bytedance_ies_effecteditor_swig_EffectEditorJniJNI_UIAnnotationOptionItem_1iconPath_1set<br>Java_com_bytedance_ies_effecteditor_swig_EffectEditorJniJNI_UIAnnotationAssetUIMore_1getSuffixes<br>Java_com_bytedance_ies_effecteditor_swig_EffectEditorJniJNI_EEStdStringToStringUnorderedMapList_1doRemove |
| liblink_mic_sdk.so | 368 | 373 | AArch64 | Java_com_bytedance_android_livesdk_comp_linkcore_link_1mic_1sdk_1android_LinkMicCrossLinker_MoltenFfiNativeGetRtcDispatcherX786990414821054195<br>Java_com_bytedance_android_livesdk_comp_linkcore_link_1mic_1sdk_1android_LinkMicCrossLinker_MoltenFfiNativeInnerWaitingListX8083002811418236441<br>Java_com_bytedance_android_livesdk_comp_linkcore_link_1mic_1sdk_1android_LinkMicLayoutLayer_MoltenFfiNativeHasRtcViewX8400931359110438457 |
| libNLETemplateModelJni.so | 312 | 775 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLETemplateJNI_INLETemplateMattingService_1change_1ownership<br>Java_com_bytedance_ies_nle_editor_1jni_NLETemplateJNI_NLEMappingNode_1getKeyClassName<br>Java_com_bytedance_ies_nle_editor_1jni_NLETemplateJNI_TemplateInfo_1getParentTemplateId |
| libjato.so | 194 | 194 | AArch64 | Java_com_bytedance_common_jato_gfx_GLBoost_nativePromote<br>Java_com_bytedance_common_jato_memory_NonMovingSpaceOpt_printHeapStatus<br>Java_com_bytedance_common_jato_jit_JitCodeCacheExpand_enableSmallPattern |
| libsysoptimizer.so | 156 | 173 | AArch64 | Java_com_bytedance_sysoptimizer_FdSanFatalSwitch_openAndroidQFdsan<br>Java_com_bytedance_sysoptimizer_HeapGCOptimizer_reuse_1partial_1tlab<br>Java_com_bytedance_sysoptimizer_FindCatchBlockOpt_nStartV2 |
| libNLEResourcesDAVJni.so | 125 | 184 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEResourcesDAVJNI_NLEModelDownloaderParams_1materialResourceStatus_1set<br>Java_com_bytedance_ies_nle_editor_1jni_NLEResourcesDAVJNI_NLEModelDownloaderParams_1channel_1set<br>Java_com_bytedance_ies_nle_editor_1jni_NLEResourcesDAVJNI_NLESingleResourceDownloadCallback_1onProgressSwigExplicitNLESingleResourceDownloadCallback |
| libNLEMediaRemoteJni.so | 84 | 102 | AArch64 | Java_com_bytedance_ies_nle_editor_1jni_NLEMediaRemoteJniJNI_NLEMediaRemoteConfig_1service_1get<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaRemoteJniJNI_NLEMediaRemoteConfig_1uploader_1set<br>Java_com_bytedance_ies_nle_editor_1jni_NLEMediaRemoteJniJNI_NLEModelExportListenerWrapper_1onCompileDoneSwigExplicitNLEModelExportListenerWrapper |
| libbytebench.so | 73 | 442 | AArch64 | Java_com_benchmark_strategy_nativePort_ByteBenchStrategyPort_native_1obtainStrStrategy<br>Java_com_benchmark_runtime_nativePort_ByteBenchContextPort_native_1init<br>Java_com_benchmark_ByteBenchBundle_nativeCreate |
| libbdzstd.so | 53 | 69 | AArch64 | Java_com_bytedance_compression_zstd_ZstdCompress_defaultCompressionLevel<br>Java_com_bytedance_compression_zstd_ZstdOutputStreamNoFinalizer_flushStream<br>Java_com_bytedance_compression_zstd_ZstdCompressCtx_free |
| liblynx_markdown.so | 39 | 39 | AArch64 | Java_com_bytedance_xelement_markdown_MarkdownDocument_nativeGetContentByCharRange<br>Java_com_bytedance_xelement_markdown_MarkdownDocument_nativeGetSelectionRectByCharPos<br>Java_com_bytedance_xelement_markdown_MarkdownDocument_nativeGetLinks |
| libaudioeffect.so | 38 | 551 | AArch64 | Java_com_mammon_audiosdk_bridge_SAMICoreHostBridge_VopEngine_1native_1getCurrentState@@MAMMON<br>Java_com_mammon_audiosdk_bridge_SAMICoreHostBridge_Native_1SAMICoreUnregisterLogger@@MAMMON<br>Java_com_mammon_audiosdk_bridge_SAMICoreHostBridge_VopEngine_1native_1getSpeakerInfo@@MAMMON |
| libapplog_rust.so | 30 | 30 | AArch64 | Java_com_bytedance_applog_filter_NativeFilterJNI_nativeIsEventAllowed<br>Java_com_bytedance_applog_params_CommonParamsWrapper_nativeHandleEvent<br>Java_com_bytedance_applog_priority_PriorityWrapper_nativeAddSessionDuration |
| libbdhm_native.so | 28 | 29 | AArch64 | Java_com_bytedance_android_monitorV2_spark_1tracing_gen_JNIReachabilityFence_reachabilityFence1<br>Java_com_bytedance_android_monitorV2_spark_1tracing_gen_JNIReachabilityFence_reachabilityFence8<br>Java_com_bytedance_android_monitorV2_spark_1tracing_gen_SparkTracingNative_do_1compute |
| libartlog_monitor.so | 26 | 26 | AArch64 | Java_com_bytedance_otis_art_ArtLogVerbosity_enableCompilerLog<br>Java_com_bytedance_otis_art_ArtLogVerbosity_enableJitLog<br>Java_com_bytedance_otis_art_ArtLogVerbosity_dumpLastLoadedClassInApk |
| libcybertron_base.so | 26 | 392 | AArch64 | Java_com_ttkmedia_datacenter_api_DataCenter__1businessEvent__JIII<br>Java_com_ttkmedia_datacenter_api_DataCenter__1businessEvent__JIILjava_lang_String_2<br>Java_com_ttkmedia_datacenter_api_DataCenter__1getFloatValue |
| libresource_monitor.so | 24 | 24 | AArch64 | Java_com_bytedance_otis_resource_thread_ThreadDetectNative_config<br>Java_com_bytedance_otis_resource_cpu_CpuNative_getDeviceCpuTime<br>Java_com_bytedance_otis_resource_lock_PriorityNative_start |
| libmemrelief.so | 21 | 21 | AArch64 | Java_com_bytedance_memrelief_mock_MemoryMock_crash<br>Java_com_bytedance_memrelief_monitor_JniPageFault_getCurrentThreadMajorFaults<br>Java_com_bytedance_memrelief_mock_MemoryMock_startMunmap |
| libdelta.so | 19 | 19 | AArch64 | Java_net_bytedance_zdplib_Delta_initPubKey<br>Java_net_bytedance_zdplib_Delta_getPublicKey<br>Java_net_bytedance_zdplib_DeltaSignerVerifier_generatePrivateKey |
| libpsiencrypt.so | 19 | 20 | AArch64 | Java_com_bytedance_pns_psi_PsiEncrypt_00024Companion_unBlindPsi<br>Java_com_bytedance_pns_psi_PsiEncrypt_00024Companion_encryptKeyValuePairs_long<br>Java_com_bytedance_pns_psi_PsiEncrypt_00024Companion_encryptPsi |
| libbytennwrapper.so | 18 | 18 | AArch64 | Java_com_ss_bytenn_API_nativeGetEngineGradient<br>Java_com_ss_bytenn_API_nativeGetEngineOutputs<br>Java_com_ss_bytenn_API_nativeGetInputConfig |
| libspeechengine.so | 18 | 18 | AArch64 | Java_com_bytedance_speech_speechengine_bridge_SpeechEngineBridge_getVersionToNative<br>Java_com_bytedance_speech_speechengine_bridge_SpeechEngineBridge_feedAudioToNative<br>Java_com_bytedance_speech_speechengine_bridge_SpeechEngineBridge_setOptionIntToNative |
| libbach-sdk-jni.so | 17 | 17 | AArch64 | Java_com_bytedance_byted_1bach_1sdk_BachAlgorithmSystem_nativeSetEnable<br>Java_com_bytedance_byted_1bach_1sdk_finder_EPResourceFinder_nativeCreate<br>Java_com_bytedance_byted_1bach_1sdk_BachAlgorithmSystem_nativeCreate |
| libEffectEditorABTestJni.so | 15 | 190 | AArch64 | Java_com_bytedance_ies_effecteditor_abtest_swig_EffectEditorABTestJniJNI_EEABTestGetter_1ameEnableEditMode<br>Java_com_bytedance_ies_effecteditor_abtest_swig_EffectEditorABTestJniJNI_new_1EEABTestGetter<br>Java_com_bytedance_ies_effecteditor_abtest_swig_EffectEditorABTestJniJNI_EEABTestGetter_1ameSupportDynamicAsset |
| libstarship_sdk.so | 14 | 44 | AArch64 | Java_com_bytedance_android_starship_StarshipCxxContainerImpl_initStrategies<br>Java_com_bytedance_android_starship_StarshipBridge_onStrategyConfigUpdate<br>JNI_OnLoad |
| libCepEngine.so | 13 | 441 | AArch64 | Java_com_bytedance_pitaya_cep_1engine_CepEngineManager_nativeRegisterCallback<br>Java_com_bytedance_pitaya_cep_1engine_CepEngineManager_nativeConfigEngine<br>Java_com_bytedance_pitaya_cep_1engine_inner_JniCaller_init |
| libbcabridgelibrary.so | 12 | 16 | AArch64 | Java_com_tokopedia_emoney_integration_BCALibrary_C_1BCAdataSession_11<br>Java_com_tokopedia_emoney_integration_BCALibrary_C_1BCAdataSession_12<br>Java_com_tokopedia_emoney_integration_BCALibrary_BCAdataCardInfo |
| libclient_ai_impl_jni.so | 12 | 135 | AArch64 | Java_com_tiktok_clientai_android_bytenn_bridge_TokenizerNative_nativeTokenize<br>Java_com_tiktok_clientai_android_bitmap_BitmapNative_releaseNativeBuffer<br>Java_com_tiktok_clientai_android_bitmap_BitmapNative_preprocessImagePixelsNative |
| liborbuculum.so | 12 | 459 | AArch64 | Java_ttp_orbu_sdk_netnative_TTPOrbuNetworkCaller_setExtraInfo<br>Java_ttp_orbu_sdk_netnative_TTPOrbuNetworkCaller_unlockPredefinedDataFlowLock<br>JNI_OnLoad |
| libres_memory.so | 12 | 12 | AArch64 | Java_com_bytedance_otis_memory_OtisMemoryOpt_readString<br>Java_com_bytedance_otis_memory_OtisGson_release<br>Java_com_bytedance_otis_memory_OtisGson_writeCharArray |
| libtexturerender_native.so | 12 | 12 | AArch64 | Java_com_ss_texturerender_NativeWindow_nativeSetSurface<br>Java_com_ss_texturerender_NativeWindow_nativeGetHeight<br>Java_com_ss_texturerender_NativeWindow_nativeGetSurfaceFormat |
| libbuffer.so | 11 | 12 | AArch64 | Java_com_bytedance_geckox_buffer_impl_MemoryBuffer_nWrite<br>Java_com_bytedance_geckox_buffer_impl_MMapBuffer_nRelease<br>Java_com_bytedance_geckox_buffer_impl_MMapBuffer_nFlush |
| liblynx_text_service.so | 11 | 11 | AArch64 | Java_com_bytedance_lynx_service_text_LynxTextService_nativeCreateTextLayoutAPI<br>Java_com_bytedance_lynx_service_text_TextResourceLoader_onFontLoaded<br>Java_com_bytedance_lynx_service_text_TextResourceLoader_onImageError |
| libotisopt.so | 10 | 19 | AArch64 | Java_com_bytedance_otis_optimise_system_so_SoPreloader_nativeLoadSoByDlOpen<br>Java_com_bytedance_otis_optimise_system_doframe_MethodDeOptimize_deOptimizeNative<br>Java_com_bytedance_otis_optimise_system_doframe_MethodDeOptimize_reOptimizeNative |
| librex.so | 10 | 10 | AArch64 | Java_com_bytedance_bddatefmt_BDDateFormat_nFormatTimeRange<br>Java_com_bytedance_bddatefmt_BDDateFormat_nFormatRelativeLong<br>Java_com_bytedance_bddatefmt_BDDateFormat_nFormatRangeV2 |
| libanrthanos.so | 9 | 9 | AArch64 | Java_com_bytedance_sysoptimizer_SysOptimizer_reservedForJniOffset<br>Java_com_bytedance_anrthanos_tracker_BinderTracker_nativeStartBinderTrack<br>Java_com_bytedance_anrthanos_optimization_LogcatDowngradeOpt_log_1print |
| libjson_opt.so | 9 | 9 | AArch64 | Java_com_tiktok_json_gson_cpp_GsonNative_readCharArray<br>Java_com_tiktok_json_gson_cpp_GsonNative_readString<br>Java_com_tiktok_json_gson_cpp_GsonNative_release |
| libmonitorcollector-lib.so | 9 | 405 | AArch64 | JNI_OnLoad<br>Java_com_qiyi_xhook_NativeHandler_refresh<br>Java_com_qiyi_xhook_NativeHandler_enableDebug |
| libgodzilla-sysopt.so | 8 | 34 | AArch64 | Java_com_bytedance_platform_godzilla_sysopt_ThreadHook_end<br>Java_com_bytedance_platform_godzilla_sysopt_PthreadCreateHook_start<br>Java_com_bytedance_platform_godzilla_sysopt_UbsanOpt_start |
| libwatson.so | 8 | 22 | AArch64 | Java_com_bytedance_watson_assist_utils_FileUtils_parseTidFileWithExtra<br>Java_com_bytedance_watson_assist_utils_FileUtils_alog<br>JNI_OnLoad |
| libfile_lock.so | 6 | 6 | AArch64 | Java_com_bytedance_geckox_utils_FileLock_nRelease<br>Java_com_bytedance_geckox_utils_FileLock_nGetFD<br>Java_com_bytedance_geckox_utils_FileLock_nLockFile |
| libavocadoguard.so | 5 | 109 | AArch64 | Java_com_tiktok_avocadoguard_AvocadoGuard_StopTrace<br>Java_com_tiktok_avocadoguard_AvocadoGuard_nativeInit<br>Java_com_tiktok_avocadoguard_AvocadoGuard_StartTrace |
| libfly-main-color-lib.so | 5 | 70 | AArch64 | Java_com_bytedance_fly_1main_1color_FlyMainColor_nGetColorDifference<br>Java_com_bytedance_fly_1main_1color_FlyMainColor_nRGB2OKLCH<br>Java_com_bytedance_fly_1main_1color_FlyMainColor_nSolveMainColor |
| libgodzilla-memsponge.so | 5 | 37 | AArch64 | Java_com_bytedance_platform_godzilla_memopt_MemSpongeHelper_debug<br>Java_com_bytedance_platform_godzilla_memopt_MemSpongeHelper_setHideLargeObjectMaxBytes<br>Java_com_bytedance_platform_godzilla_memopt_MemSpongeHelper_stop |
| libnetecho.so | 5 | 5 | AArch64 | Java_com_bytedance_netecho_Netecho_nativeDetectTcpV6<br>Java_com_bytedance_netecho_Netecho_nativeDetectTcp<br>Java_com_bytedance_netecho_Netecho_nativeDetectIcmpV6 |
| libpns_ttmachine_adapter.so | 5 | 26 | AArch64 | Java_com_bytedance_pns_pns_1ttmachine_1adapter_TTMAdapter_init<br>JNI_OnLoad<br>Java_com_bytedance_pns_pns_1ttmachine_1adapter_TTMAdapter_validate3 |
| libotis_attrib.so | 4 | 4 | AArch64 | Java_com_bytedance_otis_attribution_collector_ThreadMonitor_nStartMonitor<br>Java_com_bytedance_otis_attribution_collector_ThreadMonitor_nRefresh<br>JNI_OnLoad |
| libsimba.so | 4 | 88 | AArch64 | Java_com_bytedance_simba_Simba_nInit<br>Java_com_bytedance_simba_Simba_nDynamicTryCatch<br>Java_com_bytedance_simba_Simba_nEnableDebuggable |
| libstarship_wrapper.so | 4 | 110 | AArch64 | Java_com_bytedance_android_starship_wrapper_MultiThreadStrategyRun_runMultiThreadStrategy<br>Java_com_bytedance_android_starship_wrapper_StarshipWrapper_onStrategyResult<br>JNI_OnLoad |
| libstorage-hook.so | 4 | 31 | AArch64 | Java_com_bytedance_storage_StorageHook_nativeSetFileOpenAtimeSkipThresholdSec<br>Java_com_bytedance_storage_StorageHook_nativeRegisterFileOpenPathCallback<br>Java_com_bytedance_storage_StorageHook_nativeStart |
| libttmplayer.so | 4 | 129 | AArch64 | Java_com_ss_ttm_player_NativeObject_nativeRelease<br>Java_com_ss_ttm_player_MediaTransport_nativeSetFilterType<br>JNI_OnLoad |
| libalignpage.so | 3 | 3 | AArch64 | Java_com_bytedance_alignpage_AlignPageOpt_nTest<br>Java_com_bytedance_alignpage_AlignPageOpt_n16kbcheck<br>Java_com_bytedance_alignpage_AlignPageOpt_nStart |
| libjarvis-trace.so | 3 | 137 | AArch64 | Java_com_bytedance_jarvis_trace_util_JNIHook_nativeInit<br>JNI_OnLoad<br>Java_com_bytedance_jarvis_trace_util_JNIHook_nativePlaceHolder |
| libpipo-security-sdk.so | 3 | 14 | AArch64 | Java_com_bytedance_pipo_piposecuritysdk_Signature_nativeGenerateSignature<br>Java_com_bytedance_pipo_piposecuritysdk_Signature_nativeVerifySignature<br>Java_com_bytedance_pipo_piposecuritysdk_Signature_nativeGenerateKeyPairAndCSR |
| libanrrelief.so | 2 | 2 | AArch64 | Java_com_bytedance_anr_boost_CpuSetManager_resetCpuSetTid<br>Java_com_bytedance_anr_boost_CpuSetManager_setCpuSetTid |
| libbytemonitor.so | 2 | 23 | AArch64 | Java_com_benchmark_bytemonitor_nativePort_ByteMonitorPort_nativeInit<br>JNI_OnLoad |
| libforestx_native_buffer.so | 2 | 2 | AArch64 | Java_com_tiktok_forestx_builtin_processor_File2BufferProcessor_freeMemory<br>Java_com_tiktok_forestx_builtin_processor_File2BufferProcessor_readFileToNativeMemory |
| libiesapplogger.so | 2 | 68 | AArch64 | JNI_OnLoad<br>Java_com_bytedance_ies_common_IESAppLogger_nativeSetSampler |
| liblynxsecurity.so | 2 | 2 | AArch64 | Java_com_bytedance_lynx_service_security_LynxSecurityService_nativeVerifySignBlock<br>Java_com_bytedance_lynx_service_security_LynxSecurityService_nativeUpdateRsaPublicKeys |
| libqmiVsyncHook.so | 2 | 10 | AArch64 | Java_com_bytedance_qmi_vsync_jni_MethodDeOptimize_searchEndMark<br>Java_com_bytedance_qmi_vsync_jni_MethodDeOptimize_deOptimizeNative |
| libtttext_lite.so | 2 | 417 | AArch64 | JNI_OnLoad<br>Java_com_lynx_textra_TTText_nativeInitialCache |
| libCepAuth.so | 1 | 1 | AArch64 | Java_com_bytedance_pitaya_cep_1auth_CepAuthenticator_nativeInit |
| libEncryptor.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libTTMStrategyCenter.so | 1 | 702 | AArch64 | JNI_OnLoad |
| libTTMachineCore.so | 1 | 1009 | AArch64 | JNI_OnLoad |
| libalog.so | 1 | 14 | AArch64 | JNI_OnLoad |
| libandroidx.graphics.path.so | 1 | 1 | AArch64 | JNI_OnLoad@@LIBANDROIDX.GRAPHICS.PATH |
| libanimax.so | 1 | 307 | AArch64 | JNI_OnLoad |
| libanimax_bytevc1.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libanimax_textra.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libavmdlbase.so | 1 | 531 | AArch64 | JNI_OnLoad |
| libbd-install.so | 1 | 1 | AArch64 | Java_com_bytedance_bdinstall_util_JNIUtils_getInInfos |
| libbdheif.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libbdsword.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libbdvideouploader.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libbytehook.so | 1 | 20 | AArch64 | JNI_OnLoad |
| libconfigcenter.so | 1 | 79 | AArch64 | JNI_OnLoad |
| libfast_engine_api.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libfast_engine_api_loader.so | 1 | 1 | AArch64 | Java_com_bytedance_fastengine_api_FastEngineManager_nativeInit |
| libfileprotect.so | 1 | 8 | AArch64 | JNI_OnLoad |
| libflipped.so | 1 | 8 | AArch64 | JNI_OnLoad |
| libflock-lib.so | 1 | 5 | AArch64 | JNI_OnLoad |
| libgeckox_bspatch.so | 1 | 36 | AArch64 | Java_com_bytedance_geckox_utils_BsPatch_patch |
| libgifimage.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libhelios_bm.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libicu.so | 1 | 21 | AArch64 | JNI_OnLoad |
| libimagepipeline.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libjarvis-metrics.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libkeva.so | 1 | 573 | AArch64 | JNI_OnLoad |
| libkrypton.so | 1 | 328 | AArch64 | JNI_OnLoad |
| libkryptonaurum.so | 1 | 5 | AArch64 | JNI_OnLoad |
| liblens.so | 1 | 21 | AArch64 | JNI_OnLoad |
| liblynx.so | 1 | 623 | AArch64 | JNI_OnLoad |
| liblynx_krypton.so | 1 | 1 | AArch64 | JNI_OnLoad |
| liblynx_v8_bridge.so | 1 | 4 | AArch64 | JNI_OnLoad |
| liblynxbase.so | 1 | 326 | AArch64 | JNI_OnLoad |
| liblynxstarlight.so | 1 | 51 | AArch64 | JNI_OnLoad |
| liblynxtrace.so | 1 | 34 | AArch64 | JNI_OnLoad |
| libmetasec_ov.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libminizip.so | 1 | 32 | AArch64 | Java_com_bytedance_minizip_MiniZip_doExtractZip |
| libmmt.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libnapi.so | 1 | 295 | AArch64 | JNI_OnLoad |
| libnative-filters.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libnativeaudio.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libnpth.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libnpth_repair.so | 1 | 30 | AArch64 | JNI_OnLoad |
| libnxreword.so | 1 | 33 | AArch64 | JNI_OnLoad |
| liboecsec_ov.so | 1 | 3 | AArch64 | JNI_OnLoad |
| liborbuculumadapter.so | 1 | 3 | AArch64 | JNI_OnLoad |
| libpns_crypto.so | 1 | 103 | AArch64 | JNI_OnLoad |
| libpreload.so | 1 | 37 | AArch64 | JNI_OnLoad |
| libprofiler.so | 1 | 7 | AArch64 | JNI_OnLoad |
| libpsp_engine.so | 1 | 110 | AArch64 | JNI_OnLoad |
| libpumbaa-network.so | 1 | 21 | AArch64 | JNI_OnLoad |
| libquick.so | 1 | 760 | AArch64 | JNI_OnLoad |
| libropaencrypt.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libserval_svg.so | 1 | 32 | AArch64 | JNI_OnLoad |
| libshadowhook.so | 1 | 47 | AArch64 | JNI_OnLoad |
| libskbase.so | 1 | 3 | AArch64 | JNI_OnLoad |
| libsliver.so | 1 | 7 | AArch64 | JNI_OnLoad |
| libsscronet.so | 1 | 1225 | AArch64 | JNI_OnLoad |
| libstandalone_fileinfo.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libstatic-webp.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libtailor.so | 1 | 51 | AArch64 | JNI_OnLoad |
| libtt_ugen_layout.so | 1 | 464 | AArch64 | JNI_OnLoad |
| libttmverify.so | 1 | 3 | AArch64 | JNI_OnLoad |
| libttmverifylite.so | 1 | 10 | AArch64 | JNI_OnLoad |
| libttr.so | 1 | 281 | AArch64 | JNI_OnLoad |
| libvcbasekit.so | 1 | 404 | AArch64 | JNI_OnLoad |
| libvcnverify.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libvcnverifylite.so | 1 | 2 | AArch64 | JNI_OnLoad |
| libvctfo.so | 1 | 1 | AArch64 | Java_com_ss_optimizer_live_sdk_dns_NativeConnect_connect |
| libvideodec.so | 1 | 1 | AArch64 | JNI_OnLoad |
| libwasm.so | 1 | 2 | AArch64 | Java_com_bytedance_vmsdk_wasm_RegisterWebAssembly_loadWasmFactory |
| libwcdb.so | 1 | 289 | AArch64 | JNI_OnLoad |
| libworker.so | 1 | 36 | AArch64 | JNI_OnLoad |
| libyoga.so | 1 | 131 | AArch64 | JNI_OnLoad |
| libzoin.so | 1 | 1 | AArch64 | JNI_OnLoad |

## Non-ELF entries

- libdex_df_im_enterchat.so (not-elf)
- libdex_df_livesdk_module.so (not-elf)
- libdex_df_social_fi.so (not-elf)
- liblynxsuit.so (not-elf)
- libmedia.so (not-elf)

