# Buyer UI/UX and Navigation Research — Phase 3

**Research Phase:** PHASE-03 — UI/UX and Navigation  
**Date:** 2026-12-15  
**Targets:** SHP-BUYER 3.87.12 (`com.shopee.id`), TKP-BUYER 45.4.5 (`com.tokopedia.tkpd`)  
**Evidence:** E-MAN-001, E-MAN-003, raw REA outputs in `09-evidence/raw/`, `01-reconnaissance/buyer-component-inventory.md`

This document reconstructs buyer navigation, screen areas, and entry points from static manifest and component evidence. No device, emulator, or runtime was used. Screen composition (layout, colors, typography) was not observed.

---

## 1. Shopee Buyer — Navigation Surface

**Launcher:** `com.shopee.app.biz.home.ui.home.HomeActivity`  
**Deep-link schemes:** `shopeesdk://`, `shopeeauth://`, `fbconnect://`, `tagmanager.c.com.shopee.id://`, `lineauth://`, `shopeebeeai://`, `shopeemigooai://`, `https://id.shp.ee`, `https://lite.shopee.co.id`, `https://shopee.co.id`, `https://www.shopee.co.id`

### 1.1 Home and discovery
- `com.shopee.app.biz.home.ui.home.HomeActivity` — launcher; main marketplace home.
- `HomeActivity2` — secondary home surface (likely variant A/B or campaign shell).
- `com.shopee.app.biz.home.ui.tutorial.TutorialActivity` — first-run/tutorial screen.
- `com.shopee.app.biz.deeplink.impl.proxy.google.GooglePaymentProxyActivity` — deeplink proxy for Google payments.
- `com.shopee.app.biz.deeplink.impl.proxy.WebAuthnProxyActivity` — WebAuthn authentication deeplink.

### 1.2 Notifications and engagement
- `com.shopee.app.biz.noti.impl.ui.notification.activity.ActivityActivity` — activity feed.
- `com.shopee.app.biz.noti.impl.ui.notification.actionbox.ActionBoxActivity` — action box / promotion surface.
- `com.shopee.app.biz.noti.impl.ui.notification.setting.NotificationBatchActivity` — batch notification settings.
- `com.shopee.app.biz.noti.impl.ui.notification.setting.notificationsound.NotificationSoundsActivity` — notification sound settings.
- `com.shopee.app.biz.noti.impl.ui.notification.setting.EmailNotificationActivity` — email notification toggle.
- `com.shopee.app.biz.noti.impl.ui.fz.NotiForbiddenZoneActivity` / `NotiFzConfigActivity` — "forbidden zone" (notification suppression) settings.

### 1.3 Chat and social commerce
- `com.shopee.chat.sdk.ui.chatroom.minichat.MiniBizChatActivity` — buyer-seller minichat.
- `com.shopee.chat.sdk.ui.image.ImageBrowserActivity` — chat image viewer.

### 1.4 Settings and trust
- `com.shopee.app.biz.shopeecommonbiz.ui.setting.deviceinfo.DeviceInfoActivity` — device info screen.
- `com.shopee.app.biz.shopeecommonbiz.ui.setting.about.dynamictranslation.DynamicTranslationResourceVersionsActivity` — translation resources.
- `com.shopee.app.biz.shopeecommonbiz.ui.setting.about.sharelog.ShareLogActivity` — share log.
- `com.shopee.app.biz.shopeecommonbiz.ui.setting.about.pfb.DREPFBInfoActivity` / `DREAssetsInfoActivity` — performance/assets info.

### 1.5 Media and file previews
- `com.shopee.app.biz.shopeecommonbiz.ui.image.IcImagePreviewActivity` — image preview.
- `com.shopee.app.biz.shopeecommonbiz.ui.filepreview.FilePreviewActivity` — generic file preview.

**Deep-link route summary:** Shopee exposes public web short-links (`shp.ee`) and native schemes (`shopeesdk`, `shopeeauth`) plus third-party OAuth (Facebook, LINE). Navigation into payment/auth flows is handled by proxy activities rather than main screens.

---

## 2. Tokopedia Buyer — Navigation Surface

**Launcher:** `com.ss.android.ugc.aweme.splash.SplashActivity`  
**Deep-link schemes:** `tokopedia://`, `snssdk0://`, `snssdk573733://`, `fbconnect://`, `kakao462f5e1bc6e5e64e36f3a2b30908e2a9-com.tokopedia.tokopro://oauth`, Google App-Link redirect schemes (`com.googleusercontent.apps.*://`)

The launcher class lives under `com.ss.android.ugc.aweme`, confirming the app shell is the TikTok Shop/ByteDance "aweme" code base, with Tokopedia feature packages layered on top.

### 2.1 Login and registration
- `com.tokopedia.loginregister.login.view.activity.LoginActivity`
- `com.tokopedia.loginregister.login.view.activity.LoginEmailActivity`
- `com.tokopedia.loginregister.registerinitial.view.activity.RegisterInitialActivity`
- `com.tokopedia.loginregister.registerinitial.view.activity.RegisterEmailActivity`
- `com.tokopedia.loginregister.redefineregisteremail.view.RedefineRegisterEmailActivity`
- `com.tokopedia.loginregister.termprivacy.TermPrivacyActivity`
- `com.tokopedia.loginregister.forbidden.ForbiddenActivity`
- `com.tokopedia.loginregister.managename.view.activity.AddNameActivity`
- TikTok-linked: `TikTokLoginActivity`, `TikTokBindingActivity`, `TikTokBindingBottomSheetActivity`, `TikTokRedirectLoginActivity`, `BindingRegisterPhoneNumberActivity`

### 2.2 Security settings
- `com.tokopedia.securitysetting.addphone.view.activity.AddPhoneActivity` / `NewAddPhoneActivity`
- `com.tokopedia.securitysetting.addpin.view.activity.PinOnboardingActivity` / `AddPinActivity` / `AddPinFrom2FAActivity` / `PinCompleteActivity`
- `com.tokopedia.securitysetting.changepin.view.activity.ChangePinActivity`

### 2.3 Digital products (pulsa, data, vouchers, e-money)
- `com.tokopedia.digitalcheckout.presentation.activity.DigitalCartActivity`
- `com.tokopedia.digitalproductdetail.presentation.activity.DigitalPDPDataPlanActivity`
- `com.tokopedia.digitalproductdetail.presentation.activity.DigitalPDPPulsaActivity`
- `com.tokopedia.digital.home.presentation.activity.RechargeHomepageActivity`
- `com.tokopedia.digital.home.presentation.activity.DigitalHomePageSearchActivity`
- `com.tokopedia.digitaldynamicproductdetail.DigitalDynamicProductDetailActivity`
- `com.tokopedia.vouchergame.list.view.activity.VoucherGameListActivity`
- `com.tokopedia.vouchergame.detail.view.activity.VoucherGameDetailActivity`
- `com.tokopedia.emoney.view.activity.EmoneyCheckBalanceActivity`
- `com.tokopedia.topupbills.telco.postpaid.activity.TelcoPostpaidActivity`
- `com.tokopedia.topupbills.postpaid.TelcoPostpaidActivityStub`
- `com.tokopedia.common.topupbills.view.activity.TopupBillsSearchNumberActivity`
- `com.tokopedia.common.topupbills.favoritepage.view.activity.TopupBillsPersoSavedNumberActivity`
- `com.tokopedia.common.topupbills.favoritepage.view.activity.TopupBillsPersoFavoriteNumberActivity`

### 2.4 Orders and payments
- `com.tokopedia.payment.activity.TopPayActivity`
- `com.tokopedia.buyerorder.detail.revamp.activity.SeeInvoiceActivity`
- `com.tokopedia.buyerorder.recharge.presentation.activity.RechargeOrderDetailActivity`

### 2.5 ByteDance/TikTok Shop commerce screens present in the buyer app
- `com.ss.android.ugc.aweme.ecommerce.base.osp.page.OrderSubmitActivity`
- `...CombinedSkuOrderSubmitActivity`
- `...PaymentFinishPollingActivity`, `...PaymentTransitionActivity`, `...SubPaymentListActivity`, `...BnplMiddleActivity`
- `...address.list.AddressListActivity`, `...address.edit.AddressEditActivity`, `...AddressEditDetailActivity`, `...map.AddressMapDetailActivity`
- Tokopedia address variants: `...tokopro.address.list.TokoAddressListActivity`, `TokoAddressMapActivity`, `TokoAddressEditActivity`
- `...review.gallery.ReviewGalleryActivity`
- `com.ss.android.ugc.aweme.ecommerce.showcase.mix.view.StoreMixActivity` — seller showcase store page
- `com.ss.android.ugc.profile.business.ur.ui.ProfileEditActivity` / `HeaderDetailActivity` / `CropActivity` / `AvatarChooseActivity` / `AvatarCutActivity`

### 2.6 Notifications
- `com.ss.android.ugc.aweme.notification.UserListActivity`
- `com.ss.android.ugc.aweme.notification.MusNotificationDetailActivity`
- `com.ss.android.ugc.trill.setting.PushSettingActivity`
- `com.ss.android.ugc.aweme.app.PushLoginActivity`

### 2.7 Account/media settings
- `com.ss.android.ugc.aweme.setting.ui.AdSettingsActivity`
- `com.ss.android.ugc.aweme.setting.ui.VideoAuthorizationActivity`
- `com.ss.android.ugc.aweme.creatortools.videogift.VideoGiftSettingActivity`
- `com.ss.android.ugc.aweme.livewallpaper.ui.LiveWallPaperPreviewActivity`
- `com.ss.android.ugc.aweme.music.search.SearchMusicActivity`
- `com.ss.android.ugc.aweme.notification.UserListActivity`

**Deep-link route summary:** `tokopedia://` is the native deep-link scheme. ByteDance schemes `snssdk0://`/`snssdk573733://` and Google app-link redirects point into TikTok account flows. Checkout, payment, address, review, and store-showcase screens share the ByteDance e-commerce (`...aweme.ecommerce.*`) code path with Tokopedia-specific `Toko*` address variants.

---

## 3. Comparative Navigation Observations (Buyer)

| Aspect | Shopee Buyer | Tokopedia Buyer |
|---|---|---|
| Launcher | `com.shopee.app.biz.home.ui.home.HomeActivity` | `com.ss.android.ugc.aweme.splash.SplashActivity` (ByteDance shell) |
| Native scheme | `shopeesdk://`, `shopeeauth://` | `tokopedia://`, `snssdk0://`, `snssdk573733://` |
| Web short links | `shp.ee` | none observed |
| Social login | Facebook (`fbconnect`), LINE (`lineauth`) | Facebook (`fbconnect`), Kakao, TikTok (`snssdk*`) |
| Chat screens | `MiniBizChatActivity`, `ImageBrowserActivity` | none observed in inventory |
| Digital products | none observed | Extensive (pulsa, data, voucher, e-money, bill payment) |
| Order screens | `CustomerOrdersActivity_` (seller ref); buyer ref unknown | `SeeInvoiceActivity`, `RechargeOrderDetailActivity`, digital cart |
| Address screens | none observed | `AddressListActivity`, `AddressEditActivity`, `TokoAddress*` variants |
| Review screens | none observed | `ReviewGalleryActivity` |
| Store pages | `RnImageSearchProxyActivity` (image search proxy) | `StoreMixActivity` |

**Confidence:** OBSERVED for component names and schemes.  
**Limitations:** No runtime navigation graph; no layout, color, typography, or screen-state evidence. Component names do not prove reachability. TKP-BUYER component list truncated at 512; additional screens may exist outside the inventory.

---

## 4. Next Actions (Phase 3 continuation)

1. Inspect Shopee buyer string resources and layout XML for screen titles and navigation labels (requires apktool; not installed — blocker BLK-007 remains).
2. Search DEX strings for "Cart", "Checkout", "Wishlist", "Search" labels on both buyers.
3. Attempt runtime observation if ADB/device becomes available (BLK-007).
4. Proceed to Phase 4 feature/workflow analysis using static class names as hypotheses.
