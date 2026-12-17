# Tokopedia Buyer — Navigation and Screen Surface

**Research Phase:** PHASE-03 — UI/UX and Navigation  
**Date:** 2026-12-15  
**Target:** TKP-BUYER 45.4.5 (`com.tokopedia.tkpd`)  
**Evidence:** E-MAN-003, `09-evidence/raw/tokopedia-buyer/android-package.json`, `01-reconnaissance/buyer-component-inventory.md`

Static reconstruction from manifest-declared activities and deep-link schemes. No runtime observation; no layout, typography, color, or state evidence.

---

## 1. Launcher and Shell

- **Launcher:** `com.ss.android.ugc.aweme.splash.SplashActivity`
- The launcher lives under the ByteDance "aweme" namespace. The Tokopedia buyer application is built on the TikTok Shop application shell, with Tokopedia feature packages (`com.tokopedia.*`) layered on top.
- **Deep-link schemes:** `tokopedia://`, `snssdk0://`, `snssdk573733://`, `fbconnect://`, `kakao…://oauth`, Google app-link redirects (`com.googleusercontent.apps.<id>://`)

---

## 2. Screen Areas

### 2.1 Onboarding and account
| Area | Activities |
|---|---|
| Login | `com.tokopedia.loginregister.login.view.activity.LoginActivity`, `LoginEmailActivity` |
| Registration | `RegisterInitialActivity`, `RegisterEmailActivity`, `RedefineRegisterEmailActivity` |
| Terms | `com.tokopedia.loginregister.termprivacy.TermPrivacyActivity` |
| Name entry | `com.tokopedia.loginregister.managename.view.activity.AddNameActivity` |
| Access denied | `com.tokopedia.loginregister.forbidden.ForbiddenActivity` |
| TikTok binding | `TikTokLoginActivity`, `TikTokBindingActivity`, `TikTokBindingBottomSheetActivity`, `TikTokRedirectLoginActivity`, `BindingRegisterPhoneNumberActivity` |

### 2.2 Security
| Area | Activities |
|---|---|
| Phone number | `com.tokopedia.securitysetting.addphone.view.activity.AddPhoneActivity`, `NewAddPhoneActivity` |
| PIN setup | `addpin.view.activity.PinOnboardingActivity`, `AddPinActivity`, `AddPinFrom2FAActivity`, `PinCompleteActivity` |
| PIN change | `changepin.view.activity.ChangePinActivity` |

### 2.3 Discovery and storefront
| Area | Activities |
|---|---|
| Store showcase | `com.ss.android.ugc.aweme.ecommerce.showcase.mix.view.StoreMixActivity` |
| Reviews | `...ecommerce.base.review.gallery.ReviewGalleryActivity` |
| Profile | `com.ss.android.ugc.profile.business.ur.ui.ProfileEditActivity`, `HeaderDetailActivity`, `CropActivity`, `AvatarChooseActivity`, `AvatarCutActivity` |

### 2.4 Cart, checkout, payment
| Area | Activities |
|---|---|
| Order submit | `...ecommerce.base.osp.page.OrderSubmitActivity`, `CombinedSkuOrderSubmitActivity` |
| Payment | `...payment.polling.PaymentFinishPollingActivity`, `...payment.view.PaymentTransitionActivity`, `...payment.subpayment.SubPaymentListActivity`, `...payment.bnpl.BnplMiddleActivity` |
| Tokopedia pay | `com.tokopedia.payment.activity.TopPayActivity` |
| Digital cart | `com.tokopedia.digitalcheckout.presentation.activity.DigitalCartActivity` |

### 2.5 Address
| Area | Activities |
|---|---|
| Address list | `...ecommerce.base.address.list.AddressListActivity` |
| Address edit | `...address.edit.AddressEditActivity`, `AddressEditDetailActivity` |
| Address map | `...address.map.AddressMapDetailActivity` |
| Tokopedia-profile address | `...ecommerce.tokopro.address.list.TokoAddressListActivity`, `TokoAddressMapActivity`, `TokoAddressEditActivity` |

### 2.6 Orders
| Area | Activities |
|---|---|
| Invoice | `com.tokopedia.buyerorder.detail.revamp.activity.SeeInvoiceActivity` |
| Recharge order | `com.tokopedia.buyerorder.recharge.presentation.activity.RechargeOrderDetailActivity` |

### 2.7 Digital products (pulsa, data, vouchers, e-money, bills)
| Area | Activities |
|---|---|
| Recharge home | `com.tokopedia.digital.home.presentation.activity.RechargeHomepageActivity`, `DigitalHomePageSearchActivity` |
| Product detail | `com.tokopedia.digitalproductdetail.presentation.activity.DigitalPDPDataPlanActivity`, `DigitalPDPPulsaActivity` |
| Dynamic product | `com.tokopedia.digitaldynamicproductdetail.DigitalDynamicProductDetailActivity` |
| Voucher game | `com.tokopedia.vouchergame.list.view.activity.VoucherGameListActivity`, `VoucherGameDetailActivity` |
| E-money | `com.tokopedia.emoney.view.activity.EmoneyCheckBalanceActivity` |
| Postpaid bills | `com.tokopedia.topupbills.telco.postpaid.activity.TelcoPostpaidActivity`, `com.tokopedia.topupbills.postpaid.TelcoPostpaidActivityStub` |
| Bill lookup | `com.tokopedia.common.topupbills.view.activity.TopupBillsSearchNumberActivity`, `...favoritepage.view.activity.TopupBillsPersoSavedNumberActivity`, `TopupBillsPersoFavoriteNumberActivity` |

### 2.8 Wishlist and cart surface (DEX-confirmed)

| Area | Classes / endpoints |
|---|---|
| Wishlist UI | `com.ss.android.ugc.aweme.ecommerce.base.wishlist.WishListFragment`, `com.ss.android.ugc.aweme.commercialize.ecommerce.wishlist.ui.WishListFragment` (Lynx-backed: `wishlist.jsb.*`, `LynxSchema`, `WishListGeckoResponse`) |
| Cart domain | `com.ss.android.ugc.aweme.ecommerce.base.cart.cache.*` (`CartCache`, `ShopCard`, `Item`, `DiffCartParams`), `...base.cart.repository.dto.*` (`AddItemToCartRequest`, `BundleAddItemsToCartRequest`, `GetCartPreloadRequest`, `RecommendAfterAddRequest`) |
| Cart API | `/api/v1/shop/cart/{add_item_to_cart,madd_items_to_cart,preload_cart_info,recommend_after_add}` |
| Address | `com.ss.android.ugc.aweme.ecommerce.base.address.*` (`AddressApi`, `AddressPageStarter`, `dto.Address`, `associate.*`) |
| Payment | `com.ss.android.ugc.aweme.ecommerce.base.osp.module.payment.*`, `com.ss.android.ugc.aweme.pipo.cashier.refund.*` |

**Observation:** Tokopedia Buyer cart/wishlist/address/payment are ByteDance e-commerce base components shared with TikTok Shop, not Tokopedia-only implementations.

### 2.8 Notifications and settings
| Area | Activities |
|---|---|
| Notifications | `com.ss.android.ugc.aweme.notification.UserListActivity`, `MusNotificationDetailActivity`; `com.ss.android.ugc.trill.setting.PushSettingActivity`; `com.ss.android.ugc.aweme.app.PushLoginActivity` |
| Ads | `com.ss.android.ugc.aweme.setting.ui.AdSettingsActivity` |
| Video authorization | `com.ss.android.ugc.aweme.setting.ui.VideoAuthorizationActivity` |
| Creator tools | `com.ss.android.ugc.aweme.creatortools.videogift.VideoGiftSettingActivity` |
| Music search | `com.ss.android.ugc.aweme.music.search.SearchMusicActivity` |
| Live wallpaper | `com.ss.android.ugc.aweme.livewallpaper.ui.LiveWallPaperPreviewActivity` |

---

## 3. Observations

- The Tokopedia buyer screen set is dominated by ByteDance e-commerce screens (`...aweme.ecommerce.*`) for checkout, payment, address, reviews, and store pages. Tokopedia-specific screens cover login, security PIN, digital products, and Tokopedia Pay.
- The digital-product surface (pulsa, data, vouchers, e-money, bill payments) is extensive and has its own cart, checkout, and order-detail flow — a distinct marketplace vertical from physical goods.
- Payment includes a BNPL entry point (`BnplMiddleActivity`) and a polling/finish screen, consistent with asynchronous payment confirmation.
- Two address systems coexist: ByteDance generic address screens and Tokopedia "Toko*" profile address screens.

**Confidence:** OBSERVED (component declarations).  
**Limitations:** Manifest inventory truncated at 512 declarations; additional activities may exist. No runtime navigation graph. Screen composition unobserved.
