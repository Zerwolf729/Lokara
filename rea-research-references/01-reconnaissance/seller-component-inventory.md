# Component Inventory — Seller Applications

**Research Phase:** PHASE-02 — Application Reconnaissance  
**Date:** 2026-12-15  
**Targets:** SHP-SELLER 3.62.74, TKP-SELLER 11.3.1  
**Evidence:** E-MAN-002, E-MAN-004, raw files in `09-evidence/raw/`

This document inventories manifest-declared components of the two seller applications. Component names are observations, not proof that a feature is reachable at runtime.

---

## 1. Shopee Seller Center — Application Structure

**Package:** `com.shopee.shopeeseller` | **Launcher:** `com.shopee.app.ui.home.HomeActivity_`  
**Component counts:** activity 314, activity-alias 3, provider 9, receiver 29, service 43  
**Inventory status:** complete (capacity limit not reached)

### 1.1 Buyer-to-seller feature areas observed

| Area | Observed activities (representative) |
|---|---|
| Home | `com.shopee.app.ui.home.HomeActivity_`, `HomeActivity2_` |
| Product creation | `com.shopee.app.ui.product.add.FacebookPageActivity_` |
| Product search | `com.shopee.app.ui.product.newsearch.SearchTabActivity_` |
| Chat | `com.shopee.app.ui.chat.ChatActivity_`, `com.shopee.app.ui.chat2.search2.ChatGenericSearchActivity_`, `chat2.block.BlockedUserActivity_` |
| Orders | `com.shopee.app.ui.customer.order.CustomerOrdersActivity_` |
| Notifications | `com.shopee.app.ui.notification.actionbox.ActionBoxActivity_`, `ActionBoxActivity`, `activity.ActivityActivity_`, `notification.setting.NotificationBatchActivity_` |
| Authentication | `com.shopee.app.ui.auth2.signup.BindThirdPartyAccountActivity_`, `auth2.login.loginaccount.LoginAccountActivity_` |
| Social login | `com.shopee.app.instagram.InstagramAuthPage_`, `com.shopee.app.ui.product.twitter.TwitterAuthPage_` |
| Account settings | `com.shopee.app.ui.myaccount.PhoneSettings.PhoneSettingsActivity_`, `setting.FontSelectionActivity_`, `setting.emailnotification.EmailNotificationActivity_`, `setting.privacy.PrivacyActivity_` |
| My account | `myaccount.*` namespace |

Seller Center component set is richer in chat/order/profile modules and smaller in pure marketplace discovery modules than the buyer app. Only one launcher activity.

### 1.2 Native library inventory (arm64-v8a)

158 `.so` files. Mostly identical framework groups as Shopee Buyer (Hermes, folly, cronet, audio/video muxers), plus:

| Group | Libraries | Notes |
|---|---|---|
| Framework | `libhermes*`, `libfb*`, `libfolly*`, `libfastjsstack`, `libfbjni*`, `libcronet*` | React Native / native Android hybrid |
| Media | `libffmpegsz*`, `libalc_minimp4_muxer`, `libavif_android` | Video / image |
| Protection | `libSargeras`, `libSulfuras`, `libNornTarget`, `libPNCT`, `libGXAnalyzeAndroid` | Integrity / anti-tamper / analytics |
| Font | `libiconv` | Text processing |

Shopee Seller Center is not Flutter or Unity; it is a native Android app with React Native bridge modules.

---

## 2. TikTok Shop Seller Center — Application Structure

**Package:** `com.tiktokshop.seller` | **Launcher:** `com.tiktokshop.seller.AppLauncher` (aliases `AppLauncher.ID`, `AppLauncher.Default`)  
**Component counts:** activity 141, activity-alias 3, provider 13, receiver 9, service 26  
**Inventory status:** complete

This package is TikTok Shop Seller Center, the integrated TikTok Shop seller application. It is the TKP-SELLER reference. Any Tokopedia-specific seller workflows found inside must be distinguished from TikTok Shop workflows (README §3.3 / Master Guide §3.3).

### 2.1 Seller feature areas observed

| Area | Observed activities (representative) |
|---|---|
| Login/register | `com.tiktokshop.seller.business.account.impl.business.AccountLoginRegisterActivity`, `CreatePasswordActivity`, `ResetAccountPasswordActivity`, `ResetPinPasswordActivity` |
| Shop settings | `business.setting.shop.ShopActivity`, `setting.language.LanguageActivity`, `setting.delivery.DeliveryActivity`, `setting.delivery.provider.DeliveryProviderActivity`, `setting.notification.NotificationActivity`, `setting.about.AboutInformationActivity`, `setting.upgrade.AppUpgradeDialogActivity`, `setting.timezone.TimeZoneActivity`, `setting.errorpage.ExceptionPageActivity`, `setting.holidaymode.HolidayModeActivity` |
| Seller info | `business.sellerinfo.accountinfo.AccountInfoActivity`, `sellerinfo.address.AddressActivity`, `sellerinfo.address.edit.NewAddressActivity`, `sellerinfo.business_info.BusinessInfoActivity`, `sellerinfo.business_info.ConfirmAddressActivity`, `sellerinfo.address.recommend.AddressRecommendActivity` |

Observed component surface covers account management, shop settings, delivery settings, address management, and business info. No product creation, order management, inventory, or chat activities appeared in the manifest component inventory.

### 2.2 Framework indicators

| Indicator | Observation | Interpretation |
|---|---|---|
| ByteDance / TikTok | 210 matches (`com.tiktokshop.*`, `com.bytedance.*`, `com.ss.android.*`) | TikTok Shop code base |
| React Native | 0 | Not RN-based |
| Flutter | 0 | Not Flutter |
| Unity | 0 | Not Unity |

### 2.3 Native library inventory (arm64-v8a)

115 `.so` files in `config.arm64_v8a.apk`. Also `config.armeabi_v7a.apk` (114 `.so`), so this app supports two ABIs while the others provide only arm64_v8a.

| Group | Libraries |
|---|---|
| Security / protection | `libEncryptor`, `libavocadoguard`, `libbdsword`, `libartshadowhook` |
| Media / video | `libAGFX`, `libByteVC1_dec`, `libEffect*`, `libNLEEditorJni`, `libNLEMediaJni`, `libByteVC2dec` |
| ByteDance service layer | `libTTMachineCore`, `libconfigcenter`, `libcybertron_base`, `libdelta` |
| Analytics | `libapplog_rust`, `libalog`, `libbytenn` |

---

## 3. Comparative Observations (Seller)

| Aspect | Shopee Seller | TikTok Shop Seller Center |
|---|---|---|
| Package | `com.shopee.shopeeseller` | `com.tiktokshop.seller` |
| Shell | `com.shopee.app` native + RN | TikTok / ByteDance `aweme` stack |
| Launcher | `com.shopee.app.ui.home.HomeActivity_` | `com.tiktokshop.seller.AppLauncher` (+ 2 aliases) |
| ABIs supported | arm64-v8a | arm64-v8a + armeabi-v7a |
| Permissions | 64 | 22 |
| Chat / orders observed | Yes (ChatActivity_, CustomerOrdersActivity_) | Not observed in manifest inventory |
| Product creation | `product.add.FacebookPageActivity_` | Not observed |
| Protection | Sargeras, Sulfuras, NornTarget, PNCT | avocadoguard, bdsword, artshadowhook |
| Media libs | ffmpegsz, muxer | NLEEditor, ByteVC1_dec, ByteVC2dec |

**Observation:** Seller Center apps expose far fewer manifest components than buyer apps. Seller component inventories were complete (no capacity truncation). TikTok Shop Seller Center declares the fewest permissions (22) and the fewest exported activities (15), consistent with a more locked-down seller operations app.

**Confidence:** OBSERVED. Framework identification is based on class names and native library names, not runtime confirmation.  
**Limitations:** Component inventory counts manifest declarations only. Absence of product/order/chat activities does not prove absence of those features — they may be implemented as WebView content, deep-link targets in dynamic modules, or features loaded after login. TKP-SELLER's Tokopedia-specific vs TikTok Shop-specific split is undetermined at static level; requires deeper class inspection or runtime observation.
