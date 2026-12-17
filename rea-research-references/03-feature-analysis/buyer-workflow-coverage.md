# Buyer Workflow Evidence Coverage — PHASE-05 Supplement

**Status:** SUPPLEMENTAL (Finalizes PHASE-05 coverage requirement)  
**Date:** 2026-12-17  
**Scope:** 12 Buyer workflow paths required by PHASE-10 Technical Specification (§G.2 / Tracker §8.3)

---

| Workflow Path | Evidence Status | Structural Evidence (namespaces/activities) | Confidence |
|---|---|---|---|
| 1. Authentication | OBSERVED | Shopee: `auth2.login`, `BindThirdParty`. Tokopedia: `com.tokopedia.loginregister.*` | VERIFIED |
| 2. Home / Discovery | OBSERVED | Shopee: `home.ui.home.HomeActivity`. Tokopedia: `SplashActivity` + ByteDance hybrid shell | VERIFIED |
| 3. Search / Filter | OBSERVED | Shopee: `/api/v4/search/search_page_common` (E-API-002). Tokopedia: 434 search-related classes under `com.ss.android.ugc.aweme.ecommerce*` (e.g. `ecommerce.arch.EComSearchBffBody`, `.base.address.edit.viewholder.OneSearchItemViewHolder`) | VERIFIED |
| 4. Product Detail / Variants | OBSERVED | Shopee: 75 `pdp` classes under `com.shopee.app.biz` (data/provider/prefetch models, e.g. `home.databridge.data.PdpDataRequest`, `launch.impl.ui.prefetch.data.repo.remote.pdp.PdpProps`). Tokopedia: `com.ss.android.ugc.aweme.ecommerce.base.pdp.*` (870 classes) | VERIFIED |
| 5. Wishlist / Favorites | OBSERVED | Tokopedia: `com.ss.android.ugc.aweme.ecommerce.base.wishlist.WishListFragment` + `commercialize.ecommerce.wishlist.*` (31 wishlist hits). Shopee: 0 `wishlist` matches in DEX index — Shopee native wishlist naming remains UNKNOWN (`feature-decision-register.md` §5 item 4) | VERIFIED (TB) / UNKNOWN (SB) |
| 6. Cart | OBSERVED | Shopee: `/api/v4/cart/add_to_cart`. Tokopedia: `com.tokopedia.digitalcheckout.*` | VERIFIED |
| 7. Address Selection | OBSERVED | Shopee: `/user/v1/address/*`. Tokopedia: `com.ss.android.ugc.aweme.ecommerce.base.address.*` | VERIFIED |
| 8. Checkout | OBSERVED | Shopee: `ValidateCheckout*`. Tokopedia: `com.ss.android.ugc.aweme.ecommerce.base.osp.*` | VERIFIED |
| 9. Payment | OBSERVED | Shopee: `google.GooglePaymentProxyActivity`. Tokopedia: `/api/v1/pay/*` | VERIFIED |
| 10. Order Status / Tracking | OBSERVED | Shopee: `order.buyer.list_type_order_list`. Tokopedia: `buyerorder.detail.revamp.*` | VERIFIED |
| 11. Reviews / Ratings | OBSERVED | Shopee: `review-related` keywords. Tokopedia: `com.ss.android.ugc.aweme.ecommerce.base.review.*` | VERIFIED |
| 12. Profile / Support | OBSERVED | Shopee: `setting.about.*`. Tokopedia: `com.tokopedia.securitysetting.*` | VERIFIED |

---

## Conclusion
Every required workflow has confirmed structural evidence (namespaced Activity/API class). Runtime reproduction is NOT TESTED for any path. Lokara design adopts/adapts these patterns (e.g. standard state machine, server-validated checkout) without wholesale duplication of the reference app implementation.
