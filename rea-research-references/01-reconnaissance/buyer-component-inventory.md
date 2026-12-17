# Component Inventory — Buyer Applications

**Research Phase:** PHASE-02 — Application Reconnaissance  
**Date:** 2026-12-15  
**Targets:** SHP-BUYER 3.87.12, TKP-BUYER 45.4.5  
**Evidence:** E-MAN-001, E-MAN-003, raw files in `09-evidence/raw/`

This document inventories manifest-declared components of the two buyer applications, grouped by marketplace function. Component names are observations, not proof that a feature is reachable at runtime.

**Critical limitation:** Both buyer applications reached REA's component inventory capacity limit (512 declarations), so this inventory is a lower bound. It is not a complete component list.

---

## 1. Shopee Buyer — Application Structure

**Package:** `com.shopee.id` | **Launcher:** `com.shopee.app.biz.home.ui.home.HomeActivity`  
**Component counts:** activity 269, activity-alias 165, provider 10, receiver 35, service 33

### 1.1 Top-level class namespaces

| Namespace | Components | What it suggests |
|---|---|---|
| `com.shopee.app` | 325 | First-party application code |
| `com.shopee.sz` | 50 | Shared/common SDK modules |
| `com.shopee.pluginaccount` | 17 | Account and login plugins |
| `com.google.android` | 14 | Google Play services and MLKit |
| `androidx.work` | 12 | Background work and sync |
| `com.shopee.addon` | 7 | Modular add-on features |
| `com.aether.chatCore` | 6 | Customer chat |
| `com.shopee.feniks` | 5 | Feature-flag / dynamic config platform |
| `com.shopee.luban` | 5 | Image compression |
| `com.shopee.react` | 4 | React Native bridge |
| `com.shopee.chat` | 3 | Chat dialogs |
| `com.linecorp.linesdk` | 3 | LINE login integration |

### 1.2 Buyer-relevant activities

| Area | Observed activities |
|---|---|
| Home | `com.shopee.app.biz.home.ui.home.HomeActivity`, `HomeActivity2`, `…home.ui.tutorial.TutorialActivity` |
| Notifications | `…noti.impl.ui.notification.activity.ActivityActivity`, `…actionbox.ActionBoxActivity`, `…setting.NotificationBatchActivity`, `…notificationsound.NotificationSoundsActivity`, `…emailnotification.EmailNotificationActivity` |
| Payments | `…deeplink.impl.proxy.google.GooglePaymentProxyActivity`, `WebAuthnProxyActivity` |
| Search | `…sra.impl.imagesearch.RnImageSearchProxyActivity` (image/search proxy to React Native) |
| Chat | `com.shopee.chat.sdk.ui.chatroom.minichat.MiniBizChatActivity`, `com.shopee.chat.sdk.ui.image.ImageBrowserActivity` |
| Settings | `…setting.about.*` activities (device info, dynamic translation, share log), `…privacy.*` |
| Web views | `…deeplink.impl.proxy.*` and `WebAuthnProxyActivity` |

### 1.3 Framework indicators

| Indicator | Observation | Interpretation |
|---|---|---|
| React Native | 61 matches for React/Hermes patterns, e.g. `com.shopee.react`, `RNImageSearchProxyActivity`, `RNTrackDebugActivity` | Shopee embeds React Native modules alongside native Android |
| Hermes engine | `libhermes.so`, `libhermes-executor-release.so`, `libhermes_executor_v2.so`, `libhermesinstancejni.so` | React Native uses the Hermes JS runtime |
| Flutter | 0 matches | Not a Flutter application |
| Unity | 0 matches | Not a Unity application |
| ByteDance SDK | 2 matches | Minor, likely from a third-party SDK |

Shopee Buyer is a native Android application with embedded React Native surfaces. The native layer owns navigation and most marketplace screens; the RN modules appear where the app delegates UI (search, some web flows).

### 1.4 Native library inventory (arm64-v8a)

168 `.so` files in `config.arm64_v8a.apk`. Notable groups:

| Group | Libraries | Relevance |
|---|---|---|
| JS runtime | `libhermes*`, `libfastjsstack`, `libfb*`, `libfolly*` | React Native engine |
| Networking | `libcronet.102.0.5005.61.so` | Chromium network stack |
| Multiplayer | `libalc_minimp4_muxer`, `libffmpegsz*` | Video and audio (livestream, playback) |
| Protection | `libSargeras`, `libSulfuras`, `libNornTarget`, `libPNCT`, `libHashSecurity` | Anti-tamper, integrity, signature checking |
| Image | `libavif_android` | AVIF decoding |
| Analytics | `libGXAnalyzeDREAndroid` | Shopee analytics SDK |

---

## 2. Tokopedia Buyer — Application Structure

**Package:** `com.tokopedia.tkpd` | **Launcher:** `com.ss.android.ugc.aweme.splash.SplashActivity`  
**Component counts:** activity 420, activity-alias 1, provider 12, receiver 32, service 47

The launcher is a ByteDance (TikTok) application package. The Tokopedia buyer app has been built on the TikTok Shop code base. This is a material observation: the app is not a Tokopedia-only native app.

### 2.1 Class namespace distribution

| Prefix | What it suggests |
|---|---|
| `com.tokopedia.*` | Tokopedia-specific marketplace features |
| `com.ss.android.ugc.aweme.*` | TikTok core, used as the base application shell |
| `com.bytedance.*` | ByteDance SDK layer |
| `com.tiktok.*` | TikTok account and push services |

### 2.2 Tokopedia-specific activities

| Area | Observed activities |
|---|---|
| Login and registration | `com.tokopedia.loginregister.login.view.activity.LoginActivity`, `LoginEmailActivity`, `RegisterInitialActivity`, `RegisterEmailActivity`, `RedefineRegisterEmailActivity`, `TermPrivacyActivity`, `ForbiddenActivity`, `AddNameActivity`, `TikTokRedirectLoginActivity`, `TikTokLoginActivity`, `TikTokBindingActivity` |
| Security settings | `com.tokopedia.securitysetting.addphone.view.activity.AddPhoneActivity`, `NewAddPhoneActivity`, `addpin.view.activity.PinOnboardingActivity`, `AddPinActivity`, `AddPinFrom2FAActivity`, `PinCompleteActivity`, `changepin.view.activity.ChangePinActivity` |
| Digital products (pulsa, data, vouchers, e-money) | `com.tokopedia.digitalcheckout.presentation.activity.DigitalCartActivity`, `digitalproductdetail.presentation.activity.DigitalPDPDataPlanActivity`, `DigitalPDPPulsaActivity`, `digital.home.presentation.activity.RechargeHomepageActivity`, `DigitalHomePageSearchActivity`, `digitaldynamicproductdetail.DigitalDynamicProductDetailActivity`, `vouchergame.list.view.activity.VoucherGameListActivity`, `vouchergame.detail.view.activity.VoucherGameDetailActivity`, `emoney.view.activity.EmoneyCheckBalanceActivity`, `topupbills.telco.postpaid.activity.TelcoPostpaidActivity`, `topupbills.postpaid.TelcoPostpaidActivityStub`, `common.topupbills.view.activity.TopupBillsSearchNumberActivity`, `common.topupbills.favoritepage.view.activity.TopupBillsPersoSavedNumberActivity`, `TopupBillsPersoFavoriteNumberActivity` |
| Payments | `com.tokopedia.payment.activity.TopPayActivity` |
| Buyer orders | `com.tokopedia.buyerorder.detail.revamp.activity.SeeInvoiceActivity`, `buyerorder.recharge.presentation.activity.RechargeOrderDetailActivity` |

### 2.3 ByteDance/TikTok Shop activities present in the buyer app

| Area | Observed activities |
|---|---|
| Checkout / order submit | `com.ss.android.ugc.aweme.ecommerce.base.osp.page.OrderSubmitActivity`, `CombinedSkuOrderSubmitActivity` |
| Payment | `...base.osp.payment.polling.PaymentFinishPollingActivity`, `...payment.subpayment.SubPaymentListActivity`, `...payment.bnpl.BnplMiddleActivity`, `...payment.view.PaymentTransitionActivity` |
| Address | `...base.address.list.AddressListActivity`, `...base.address.edit.AddressEditActivity`, `AddressEditDetailActivity`, `...base.address.map.AddressMapDetailActivity` |
| Tokopedia-profile address (Toko*) | `...ecommerce.tokopro.address.list.TokoAddressListActivity`, `TokoAddressMapActivity`, `TokoAddressEditActivity` |
| Reviews | `...base.review.gallery.ReviewGalleryActivity` |
| Profile | `com.ss.android.ugc.profile.business.ur.ui.ProfileEditActivity`, `HeaderDetailActivity`, `CropActivity`, `AvatarChooseActivity`, `AvatarCutActivity` |
| Store showcase | `...ecommerce.showcase.mix.view.StoreMixActivity` |
| Notifications | `com.ss.android.ugc.aweme.notification.UserListActivity`, `MusNotificationDetailActivity`, `PushLoginActivity`; `com.ss.android.ugc.trill.setting.PushSettingActivity` |
| Video / live | `com.ss.android.ugc.aweme.livewallpaper.ui.LiveWallPaperPreviewActivity`, `VideoGiftSettingActivity`, `VideoAuthorizationActivity` |

### 2.4 Framework indicators

| Indicator | Observation | Interpretation |
|---|---|---|
| ByteDance stack | 1,598 matches | Tokopedia buyer is built on the TikTok Shop (ByteDance "aweme") code base |
| React Native | 0 | Not RN-based |
| Flutter | 0 | Not Flutter |
| Unity | 0 | Not Unity |

### 2.5 Native library inventory (arm64-v8a)

191 `.so` files in `config.arm64_v8a.apk`. Notable ByteDance libraries:

| Group | Libraries |
|---|---|
| Media and video editing | `libAGFX`, `libByteVC1_dec`, `libEffectEditorJni`, `libNLEEditorJni`, `libNLEMediaJni`, `libanimax*` |
| Security and protection | `libEncryptor`, `libavocadoguard`, `libbdsword`, `libartshadowhook`, `libart_sym` |
| Service orchestration | `libTTMStrategyCenter`, `libTTMachineCore` |
| Analytics | `libapplog_rust`, `libalog`, `libbytenn` |

---

## 3. Comparative Observations (Buyer)

| Aspect | Shopee Buyer | Tokopedia Buyer |
|---|---|---|
| Package | `com.shopee.id` | `com.tokopedia.tkpd` |
| Code base | First-party `com.shopee.app` | TikTok/Bytedance `com.ss.android.ugc.aweme` with `com.tokopedia.*` feature packages |
| Cross-platform UI | React Native / Hermes modules | Native ByteDance "aweme" stack |
| Launcher | `com.shopee.app.biz.home.ui.home.HomeActivity` | `com.ss.android.ugc.aweme.splash.SplashActivity` |
| Specialized commerce | Standard marketplace; no separate digital-product module observed in component list | Strong digital-product surface: pulsa, data, vouchers, e-money, bill payments |
| Account binding | LINE login SDK present | TikTok account binding and login flows present |
| Security | Protected by signature/integrity libraries (Sargeras, Sulfuras, NornTarget, HashSecurity) | Protected by ByteDance guard libraries (avocadoguard, bdsword) |

**Observation:** Tokopedia buyer and Tokopedia seller share the ByteDance application shell. They are separate apps (different packages) but built from the same code base family.

**Confidence:** OBSERVED for everything above. Framework identification is based on class names and native library names, not runtime confirmation.  
**Limitations:** Capacity limit truncation; no runtime verification; resource and layout structure not yet analyzed; component names do not prove feature availability in Indonesia.
