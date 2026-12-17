# Shopee Seller Center — UI/UX and Navigation (Static)

**Research Phase:** PHASE-03 (Seller side)  
**Date:** 2026-12-15  
**Target:** SHP-SELLER 3.62.74 (`com.shopee.shopeeseller`)  
**Evidence:** `09-evidence/class-index/shopee-seller.txt`, `09-evidence/raw/shopee-seller/android-package.json`, `09-evidence/raw/dex-strings/`  
**Evidence IDs:** E-MAN-002, E-NAT-001 (tools-based extraction; see 09-evidence/evidence-ledger.md)

This document is reconstructed from manifest-declared components and DEX class names. No device or runtime was used. Activity names describe likely screen areas; layout, labels, and state transitions are NOT_TESTED.

---

## 1. Launcher and Component Summary

- **Launcher:** `com.shopee.app.ui.home.HomeActivity_`
- **Components:** 395 (activity 314, provider 9, receiver 29, service 43); inventory status `complete`
- **Exported:** 28
- **Deep-link activities:** 3
- **Permissions:** 64 (broad enterprise/location/media permissions)
- **DEX:** 109,158 classes (extracted index); REA manifest reported 55,805

---

## 2. Navigation Map (Static)

### 2.1 Main app UI (`com.shopee.app.ui.*`)
| Area | Activities / classes |
|---|---|
| Home / drawer | `ui.home.HomeActivity`, `HomeActivity2_`, `ui.drawer.DrawerActivity`, `ui.home.native_home.template_fz.RemoteTagSelectionActivity` |
| Product create / edit / search | `ui.product.add.FacebookPageActivity_`, `ui.product.newsearch.SearchTabActivity_`, `ui.product.twitter.TwitterAuthPage_` |
| Customer / order management | `ui.customer.list.MyCustomerActivity_`, `ui.customer.order.CustomerOrdersActivity_` |
| Chat / buy / order selection | `ui.chat.ChatActivity_`, `ui.chat2.search2.ChatGenericSearchActivity_`, `ui.chat2.buy.BuyProductSelectActivity_`, `ui.chat2.order.OrderSelectActivity_`, `ui.chat2.order.singletab.OrderSingleTabActivity_`, `ui.bizchat.NewBizChatActivity`, `chat2.block.BlockedUserActivity_` |
| Sub-account chatrooms | `ui.subaccount.ui.chatroom.order.SAOrderListActivity_`, `ui.subaccount.ui.chatroom.product.SAProductSelectionActivity_` |
| Auth / account | `ui.auth2.login.*`, `ui.auth2.signup.*`, `ui.auth2.biometric.*`, `ui.auth2.captcha.*`, `ui.myaccount.*`, `ui.drawer.*` |
| Notification | `ui.notification.activity.ActivityActivity_`, `ui.notification.actionbox.ActionBoxActivity`, `ui.notification.setting.NotificationBatchActivity_` |
| Settings | `ui.setting.about.*`, `ui.setting.privacy.PrivacyActivity_`, `ui.setting.emailnotification.EmailNotificationActivity_`, `ui.setting.FontSelectionActivity_` |

### 2.2 Tools and utilities
- `ui.proxy.GooglePaymentProxyActivity`, `ui.proxy.ProxyActivity`, `ui.proxy.CustomTabProxyActivity`, `ui.maps.BBMapLocationActivity`, `ui.search.RnImageSearchProxyActivity`
- `ui.bizchat.NewBizChatActivity`, `ui.drawer.DrawerActivity`
- `ui.inspect.TranslationInspectActivity`, `ui.photo.PhotoProxyActivity`, `ui.camera.MakePhotoActivity`
- `ui.bizchat.*`, `ui.chat2.*`
- Safe mode / DRE / code-push utilities: `app.safemode.*`, `app.dre.*`, `app.line.LineAuthProxyActivity`, `addon.commonerrorhandler.*`

### 2.3 Marketing / media / content studios (Android Studio-like media tooling)
- `sz.mediasdk.*` — album/draft/preview/editing; product-clip and media templates
- `sz.luckyvideo.*` — video publish/preview/mention/merge
- `sz.sellersupport.*` — seller-support chat/cart views
- `sz.mediasdk.productclip.*`, `sz.mediasdk.tryon.*`, `sz.mediasdk.aiposter.*`

### 2.4 Payment, ads, and integrations
- `shopeepay.*` / `shopeepaysdk.*` — wallet/password/KYC/anti-scam activities
- `sz.sellersupport.*` — seller support
- `android.pluginchat.*`, `livechat.chatcore.*`
- `react.*` / `facebook.shopee.react.*` — React Native surfaces

---

## 3. Feature Distribution (DEX class keyword matches)

| Group | SHP-SELLER |
|---|---|
| chat | 13,352 |
| search | 11,354 |
| auth | 3,734 |
| order | 647 |
| payment | 30 |
| inventory | 38 |
| address | 66 |
| customer (inferred) | 42 named `customer.*` classes |
| review | 592 |
| shipping | 184 |
| refund | 101 |
| promotion | 106 |
| wallet | 215 |
| notification | 1,656 |

The `search` count (11,354) is dominated by media/search tooling (`sz.mediasdk.*`, `search.*`); it is not proof of a merchant listing search UI. `order` (647) and `payment` (30) counts are smaller than the buyer's because Shopee Seller Center often acts on buyer-visible or legacy order classes indirectly.

---

## 4. Interpretation for Lokara

- **ADAPT:** product creation/editing tooling with media/clip editors and a media album/draft workflow; useful for a seller product-editing experience.
- **ADAPT:** merchant order list + customer/chat-driven order operations (SAR-order, order selection) — a model for seller-order workflows.
- **EXCLUDE:** huge media-clip and theme-editor SDK surface; not necessary for Lokara MVP.
- **DEFER:** advanced try-on/virtual fitting and AI-poster generation.

---

## 5. Limitations and Next Steps

1. Runtime UI: NOT_TESTED — no screenshots or screen captures.
2. Flow reconstruction from class names is INFERRED; methods and dynamic navigation were not traced.
3. Next: use `rea inspect-android-class` / `trace-android-references` on key classes (once the JADX operation budget is raised for MCP) to verify dependencies for order, cart, and product flows.
4. This does not recover source; decompiled output remains static and non-executable.
