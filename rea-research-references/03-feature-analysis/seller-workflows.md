# Seller Workflows — Shopee Seller Center & TikTok Shop Seller Center

**Research Phase:** PHASE-04 — Feature and User Workflow Analysis  
**Date:** 2026-12-15  
**Evidence:** `09-evidence/class-index/shopee-seller.txt`, `09-evidence/class-index/tokopedia-seller.txt`, `09-evidence/raw/*/android-package.json`, `02-ui-ux-analysis/*/seller-navigation.md`  
**Evidence IDs:** E-MAN-002, E-MAN-004, E-FT-001

This document reconstructs seller-side workflow stages from static class and activity evidence. Behaviors are INFERRED from structure; runtime was not observed.

---

## 1. Shopee Seller Center — Workflow Stages

### 1.1 Onboarding / authentication
- `com.shopee.app.ui.auth2.seller.signuplogin.SellerSignUpLoginActivity_`
- `auth2.login.loginaccount.LoginAccountActivity_`, `auth2.signup.BindThirdPartyAccountActivity_`
- Sub-account model: `subaccount.ui.*` (e.g., `SAOrderListActivity_`, `SAProductSelectionActivity_`)

**Inference:** Seller Center supports seller sign-up, social account binding (Facebook, Instagram, Twitter), and sub-account scoping for staff.

### 1.2 Product management
- `ui.product.add.*` — product creation flow (93 classes)
- `ui.product.newsearch.SearchTabActivity_` — product search for selection
- `sz.mediasdk.*` — image/video media tooling used for product media
- `sz.mediasdk.productclip.*` — product clip creation

**Inference:** product creation is photo/video-heavy, with integrated media editing and clip-based product presentation.

### 1.3 Order management
- `ui.customer.order.CustomerOrdersActivity_` — seller view of customer orders
- `ui.customer.list.MyCustomerActivity_`
- `chat2.order.OrderSelectActivity_`, `chat2.order.singletab.OrderSingleTabActivity_` — order selection within chat
- `chat2.rrorder.RREligibleOrdersActivity_` — "RR" (return/refund) eligible orders
- `subaccount.ui.chatroom.order.SAOrderListActivity_` — sub-account order list

**Inference:** orders are managed both from a dedicated order screen and through chat-driven order selection. Return/refund eligibility is a distinct view.

### 1.4 Fulfillment / shipping
- Shipping classes: 184 matches; `ui.maps.BBMapLocationActivity` for address/map
- Delivery-related tooling appears within chat order flows, not a separate obvious fulfillment Activity

**Inference:** fulfillment is likely integrated into order detail rather than a separate top-level screen.

### 1.5 Chat / customer communication
- `ui.chat.ChatActivity_`, `chat2.*`, `bizchat.NewBizChatActivity`, `livechat.chatcore.*`, `android.pluginchat.*`
- Auto-reply support: `ui.setting.shopsetting.SetAutoReplyActivity`

**Inference:** chat is a first-class seller tool with auto-reply configuration.

### 1.6 Notifications and engagement
- `ui.notification.activity.ActivityActivity_`, `actionbox.ActionBoxActivity`, `setting.NotificationBatchActivity_`

### 1.7 Returns / refunds
- `chat2.rrorder.RREligibleOrdersActivity_` and refund classes (`refund` 101 matches)
- `chat.impl.data.viewmodel.order.ReturnItem`

**Inference:** returns are modeled explicitly, with eligibility and item-level data.

---

## 2. TikTok Shop Seller Center — Workflow Stages

### 2.1 Onboarding / account linking
- `business.linkaccount.*` — official account, marketing account, linking, verification
- `business.account.impl.business.AccountLoginRegisterActivity`, password create/reset classes
- `business.user.impl.business.welcome.WelcomeActivity`

**Inference:** seller onboarding is account-link-centric: bind a TikTok account, verify official status, then operate.

### 2.2 Seller/business profile
- `business.sellerinfo.accountinfo.AccountInfoActivity`
- `business.sellerinfo.business_info.BusinessInfoActivity`, `ConfirmAddressActivity`
- `business.sellerinfo.address.AddressActivity`, `AddressRecommendActivity`

**Inference:** seller identity/business verification with address recommendation is a required step.

### 2.3 Order tasks and selling
- `business.ordertask.SellOnTikTokEntranceActivity`, `SellOnTikTokActivity`
- Order classes: 104 matches; `seller.data.*` 602 classes (account/order data models)

### 2.3 Product management (CORRECTED 2026-12-15)

Earlier text said no product classes were visible. That was wrong — they exist in default-package namespaces.

- `product.ProductApiClient`, `product.GetProductDetailReq/Resp`, `product.CreateLocalProductData`, `product.EditLocalProductData`, `product.PreloadProductCreationData`, `product.GetAuditProductData`, `product.SearchCategoriesData`, `product.GetProductTabCountData`
- `product.data.*` — `Product`, `SKU`, `Price`, `SalePriceRange`, `KeyProperty`, `ProductProperty`, `SaleProperty` (+Creation variants), `ProductQualification`, `ProductSuspendReason`, `ProductVisibleStatus`, `PromotionInfo`, `Category`, `Brand`, `Region`, `LatestDraft`, `ProductWebOverview`
- `product.PriceStocksData`, `product.PriceStocksEditData` — price + stock editing
- `product.MActivateProductsData`, `MDeactivateProductsData`, `MRecoverProductsData`, `ListWebLocalProductsData` — batch activation/deactivation/recovery and web-listed products
- `tokopedia.data.*` (28 classes) — `MergingProductDetailRequest`, `MergingProductResponseData`, `ProductListRequestHeader`, `ProductListVariantData`, `ShopMergeInfoResponseData`

### 2.3b Order, fulfillment, and returns

- `order.*` — `GetOrderDetailReq/Resp`, `OrderInfo`, `UserOrderOuterUrl`
- `trade.data.*` — `Buyer`, `PayOrder`, `PackedOrder`, `Payment`, `TradePaymentMethod`, `LogisticInfo`, `ShipmentProvider`, `Sku`, `ListOrderResponse`
- `fulfillment.*` — `MainOrder`, `LogisticsApiClient`, `Package`, `PackageUpdateInfo`, `LogisticDetail`, `LogisticsServiceOptions`, `ShippingOptions`, `PayMethod`, `ProductItem`, `Track`, `SplitCombineConf`, `SellerOwnFleetConfig`, `VirtualProductConf`, `BatchShipmentConf`
- `reverse.*` (155 classes) — `ReverseSubmitDetail`, `ReturnActionHistoryItem`, `RetryRefundDetail`, `PackageItemQCInfo`, `CancelReasonModel`, `ActionReturnApplyAccept/RejectData`, `ActionReturnParcelAcceptData`

**Inference:** Seller product, order, fulfillment, and returns domain models are implemented in-package; UI is likely Lynx/hybrid since few matching Activities exist. Selling entry is task-driven ("Sell on TikTok"), with Tokopedia seller onboarding (`seller_plus.TokoBindingActivity`, `TokoFastOnboardingActivity`) alongside TikTok account linking.

### 2.4 Settings
- `business.setting.shop.ShopActivity` — store settings
- `business.setting.delivery.DeliveryActivity` + `DeliveryProviderActivity` — shipping provider config
- `business.setting.notification.NotificationActivity`, `language.LanguageActivity`, `timezone.TimeZoneActivity`, `holidaymode.HolidayModeActivity`
- `business.setting.errorpage.ExceptionPageActivity`

### 2.5 Message center / chat
- `business.message.view.MessageActivity`, `MessageCategoryActivity`
- `im.cs.*` — customer-service chat (561 classes)

### 2.6 Growth / content commerce
- `business.missions.MissionsActivity`, `business.reward.RewardActivity`
- `business.player.VideoPlayerFeedActivity` and video template activities

**Inference:** growth mechanics (missions, rewards) and content-driven selling are core to this seller app, unlike Shopee Seller Center.

---

## 3. Cross-Seller Observations

| Stage | Shopee Seller Center | TikTok Shop Seller |
|---|---|---|
| Sign-up | `auth2.seller.signuplogin` | `linkaccount.*` (TikTok account binding) |
| Store identity | `myaccount.*`, `setting.*` | `sellerinfo.business_info.*` |
| Product create | `ui.product.add.*` (native) | `product.*` + `product.data.*` (141 classes, hybrid UI) |
| Order view | `customer.order.CustomerOrdersActivity_` | `order.*` + `trade.data.*` (44 classes) |
| Fulfillment | address/map tooling | `fulfillment.*` (47 classes: package, shipping, tracking) |
| Returns | `chat2.rrorder.RREligibleOrdersActivity_`, `ReturnItem` | `reverse.*` (155 classes: submit, QC, refund retry) |
| Shipping config | address/map tooling | `setting.delivery.provider.DeliveryProviderActivity` |
| Chat | `chat2.*`, `bizchat`, `livechat` | `im.cs.*`, `message.*` |
| Growth | voucher/live ads | `missions.*`, `reward.*` |

**Confidence:** OBSERVED for class/activity presence; INFERRED for workflow ordering; NOT_TESTED for runtime behavior.  
**Limitations:** Absent classes are not proof of absent features (WebView/dynamic modules). No seller account or live session was used.

---

## 4. Lokara Implications

- **ADOPT:** native seller product creation flow with integrated image upload and variant editing.
- **ADAPT:** order management with a dedicated order list plus explicit return/refund eligibility view.
- **ADAPT:** delivery provider/settings configuration as a store-level setting.
- **ADAPT:** explicit product price/stock editing model (`PriceStocksData`/`PriceStocksEditData` — one edit surface for both) and product suspend/deactivate/recover states (`ProductSuspendReason`, `ProductVisibleStatus`, `MActivate/MDeactivate/MRecover`).
- **ADAPT:** return/refund domain split (reverse submit → QC → refund retry → action accept/reject) as a reference state machine.
- **EXCLUDE:** missions/rewards and account-link growth loops.
- **DEFER:** seller chat and customer service.
