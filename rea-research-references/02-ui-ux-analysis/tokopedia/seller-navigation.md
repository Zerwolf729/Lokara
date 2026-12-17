# TikTok Shop Seller Center — UI/UX and Navigation (Static)

**Research Phase:** PHASE-03 (Seller side, TKP-SELLER)  
**Date:** 2026-12-15  
**Target:** TKP-SELLER 11.3.1 (`com.tiktokshop.seller`)  
**Evidence:** `09-evidence/class-index/tokopedia-seller.txt`, `09-evidence/raw/tokopedia-seller/android-package.json`, `09-evidence/raw/dex-strings/`  
**Evidence IDs:** E-MAN-004

Reconstructed from manifest and DEX class names. No device/runtime. Screen and workflow attributions are OBSERVED (names) and INFERRED (behavior).

---

## 1. Launcher and Component Summary

- **Launcher:** `com.tiktokshop.seller.AppLauncher` + aliases `AppLauncher.ID`, `AppLauncher.Default`
- **Components:** 192 (activity 141, activity-alias 3, provider 13, receiver 9, service 26); status `complete`
- **Exported:** 15 (fewest of the four targets)
- **Deep-link activities:** 5 (`ttseller://`, `ttselleroauth://response`, `fbconnect://`, `lineauth://`, `https://tiktokseller.onelink.me`)
- **Permissions:** 22 (smallest; no location, no broad media access)
- **DEX:** 69,032 classes; REA manifest reported 31,201
- **Signer:** ByteDance (CN)

---

## 2. Navigation Map (Static)

All major seller business screens live under `com.tiktokshop.seller.business.*` (7,233 classes in the `com.tiktokshop.seller` namespace).

### 2.1 Core business modules (`business.*`)

| Area | Activities / namespaces |
|---|---|
| Main / home | `business.main.MainActivity` |
| Account linkage (TikTok ↔ seller ↔ marketing/official accounts) | `business.linkaccount.*` — `OfficialAccountActivity`, `OfficialAccountPageV3Activity`, `OfficialVerifyActivity`, `MarketingAccountDetailActivity`, `LinkedAccountActivity`, `NewOfficialAccountActivity`, `AccountEntranceActivity`, `OfficialRenameActivity`, `OfficialUpdateActivity` |
| Message center | `business.message.view.MessageActivity`, `MessageCategoryActivity` |
| Missions / onboarding tasks | `business.missions.MissionsActivity` |
| Order tasks ("Sell on TikTok" entry + detail) | `business.ordertask.SellOnTikTokActivity`, `SellOnTikTokEntranceActivity` |
| Seller info | `business.sellerinfo.accountinfo.AccountInfoActivity`, `address.AddressActivity`, `address.edit.NewAddressActivity`, `address.recommend.AddressRecommendActivity`, `business_info.BusinessInfoActivity`, `business_info.ConfirmAddressActivity` |
| Settings | `business.setting.*` — `shop.ShopActivity`, `delivery.DeliveryActivity`, `delivery.provider.DeliveryProviderActivity`, `notification.NotificationActivity`, `language.LanguageActivity`, `timezone.TimeZoneActivity`, `holidaymode.HolidayModeActivity`, `about.AboutInformationActivity`, `errorpage.ExceptionPageActivity`, `upgrade.AppUpgradeDialogActivity` |
| Rewards / missions | `business.reward.RewardActivity`, `business.missions.MissionsActivity` |
| FAQ / feedback | `business.feedback.list.FAQListActivity`, `feedback.search.FAQSearchActivity` |
| Scan / QR | `business.scancode.impl.activity.ScanCodeActivity`, `ScanCodeTriggerActivity` |
| Video / live commerce | `business.player.VideoPlayerFeedActivity`, `business.live.*` (16.9k "live" string matches in buyer; seller has 524 `live` classes), `seller.view.TemplateActivity`, `NewVideoPlayerTemplateActivity`, `VideoPlayerTemplateActivity` |
| Push / deep link | `business.push.PushActivity`, `business.onelink.EmptyActivity` |
| Onboarding / exceptions | `business.user.impl.business.welcome.WelcomeActivity`, `exception.ExceptionActivity` |

### 2.2 Support namespaces

- `seller.data.*` — account/campaign/growth data models (602 classes)
- `im.cs.*` — customer-service chat (561 classes), e.g. `AssignCustomerServiceInfo`
- `com.ss.android` — shared shell classes (3,120)

### 2.3 Product, order, fulfillment, and returns data layers (CORRECTED 2026-12-15)

An earlier version of this document stated product/order logic was not present in the class index. That was wrong: these modules exist in the default package (not `com.tiktokshop.seller.*`). They are data/API layers rather than Activities — the UI is likely Lynx/hybrid or generated, but the domain model is in-package.

| Domain | Namespace | Classes | Representative models |
|---|---|---|---|
| Product management | `product.*` | 141 | `ProductApiClient`, `GetProductDetailReq/Resp`, `CreateLocalProductData`, `EditLocalProductData`, `PreloadProductCreationData`, `PriceStocksData`, `PriceStocksEditData`, `MActivateProductsData`, `MDeactivateProductsData`, `MRecoverProductsData`, `ListWebLocalProductsData`, `GetAuditProductData`, `SearchCategoriesData`, `GetProductTabCountData` |
| Product model | `product.data.*` | — | `Product`, `SKU`, `Price`, `SalePriceRange`, `KeyProperty`, `ProductProperty`, `SaleProperty`, `ProductQualification`, `ProductSuspendReason`, `ProductVisibleStatus`, `ProductWebOverview`, `PromotionInfo`, `HolidayModeStatus`, `LatestDraft`, `Category`, `Brand`, `Region` |
| Orders | `order.*` | 12 | `GetOrderDetailReq/Resp`, `OrderInfo`, `UserOrderOuterUrl` |
| Trade | `trade.data.*` | 32 | `Buyer`, `PayOrder`, `PackedOrder`, `Payment`, `TradePaymentMethod`, `LogisticInfo`, `ShipmentProvider`, `Sku`, `OrderDetailResponse`, `ListOrderResponse`, `CancelReasonModel`, `OrderPrintStatus` |
| Fulfillment | `fulfillment.*` | 47 | `MainOrder`, `LogisticsApiClient`, `data.Package`, `data.PackageUpdateInfo`, `data.LogisticDetail`, `data.LogisticsServiceOptions`, `data.ShippingOptions`, `data.PayMethod`, `data.Provider`, `data.ProductItem`, `data.Track`, `data.SplitCombineConf`, `data.SellerOwnFleetConfig`, `data.VirtualProductConf`, `data.BatchShipmentConf`, `data.PartnerChannelInfo` |
| Returns / refunds | `reverse.*` | 155 | `ReverseSubmitDetail`, `ReverseOrderMetaInfo`, `ReturnActionHistoryItem`, `RetryRefundDetail`, `LogisticsQCInfo`, `PackageItemQCInfo`, `CancelOrderResponse`, `ActionReturnApplyAcceptData`, `ActionReturnApplyRejectData`, `ActionReturnParcelAcceptData` |
| Buyer/customer service | `buyer.*` | 100 | `BuyerGetCustomerInfoReq/Resp`, `BuyerGetShopInfoByOrderIdReq`, `BuyerGetUserConversationsReq`, `BuyerAddCommentReq`, `BuyerPreCheckCommentReq` |
| Tokopedia-specific product | `tokopedia.data.*` | 28 | `MergingProductDetailRequest`, `MergingProductResponseData`, `ProductListRequestHeader`, `ProductListProductData`, `ProductListVariantData`, `ProductListVariantOption`, `ShopMergeInfoResponseData`, `ExportMergingProductResponseData` |

**Tokopedia-specific confirmation:** `com.tiktokshop.seller.business.account.impl.business.seller_plus.*` contains `TokoBindingActivity`, `TokoBindingLoginRegisterActivity`, and `TokoFastOnboardingActivity`. These are explicitly Tokopedia ("Toko") seller flows inside this app. `tokopedia.data.*` adds product merging and shop-merge models, which are Tokopedia-specific concepts.

---

## 3. Observations

- **TikTok Shop–centric core with Tokopedia seller flows:** `linkaccount` connects TikTok content accounts; `seller_plus.*` and `tokopedia.data.*` embed Tokopedia seller onboarding and product merging.
- **Product/order/fulfillment/returns are present in-package:** 141 product classes, 47 fulfillment classes, 155 reverse/return classes, 32 trade classes. Absence of matching Activities suggests Lynx/hybrid UI rendering rather than native Activities.
- **Address + delivery settings are prominent** (`AddressRecommendActivity`, `DeliveryProviderActivity`) — a structured shipping-setup surface useful as a reference for Lokara.
- **Fewer exports/permissions** than buyer apps: the app is focused on seller ops (chat, orders, products, delivery), not on buyer discovery.

**Confidence:** OBSERVED for namespace/activity inventory; INFERRED for feature purpose and UI hosting; NOT_TESTED for runtime behavior.  
**Limitations:** Component inventory complete but no method-level tracing; no runtime; UI rendering (native vs Lynx) not confirmed; data model fields not enumerated beyond class names.

---

## 4. Items for Lokara

- **ADAPT:** `linkaccount` pattern (separate marketing/official content accounts tied to one seller) and `ordertask` entry pattern (a "sell on [channel]" task queue).
- **ADAPT:** address-recommendation and delivery-provider settings.
- **DEFER:** live/video commerce and reward/mission mechanics.

---

## 5. Next Steps

1. Enumerate fields of `product.data.SKU`, `product.data.Price`, `product.data.KeyProperty`, `trade.data.OrderDetailResponse`, and `fulfillment.data.Package` from DEX metadata (field-level extraction, not decompilation).
2. Decompile selected methods in `product.ProductApiClient` / `order.GetOrderDetail*` / `fulfillment.LogisticsApiClient` if JADX budget allows — to identify request/response fields and endpoint paths.
3. Confirm UI hosting: native Activity vs Lynx/hybrid for product and order screens.
4. Verify whether Shopee Seller Center has similarly-named domain models under obfuscated class names (currently `product.*`, `order.*` resolve to 0 in the Shopee seller index).
