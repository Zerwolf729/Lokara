# 03 — Entity Catalog

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §3–§17
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

Covers every conceptual entity and value object in Lokara's domain model with: identity, purpose, owning aggregate, key attributes, relationships, lifecycle, invariants, and related Phase 01 requirements. Physical PostgreSQL types belong to Phase 03.

## 2. Identity and Access

| Entity | Type | Owning Aggregate | Purpose | Key Attributes | Requirements |
|---|---|---|---|---|---|
| User | Entity | User | Authenticated account; multi-role capable | id, auth_subject, account_status, created_at, updated_at, deleted_at | FR-AUTH-01..04, §3.1 |
| UserProfile | Entity | User | User-facing profile, separated from auth | user_id, display_name, avatar_path, phone_number, preferred_locale | FR-AUTH-04, §3.2 |
| RoleAssignment | Entity | User (trusted update) | Granted capability (buyer/seller/admin) | user_id, role, granted_by, granted_at, revoked_at | FR-AUTH-05, §3.3 |

States: User `active / suspended / deletion_pending / deleted`.

## 3. Store Management

| Entity | Type | Owning Aggregate | Purpose | Key Attributes | Requirements |
|---|---|---|---|---|---|
| Store | Entity | Store | Seller business presence | id, owner_id, name, slug, store_status, verification_status, timezone, holiday_mode, business_hours | F-SEL-01, §4.1 |
| StoreMember | Entity | Store | User membership + operational role | store_id, user_id, member_role, membership_status | §4.2 |
| StoreVerification | Entity | Store | Verification submission + decision | id, store_id, submitted_by, verification_status, reviewer_id, rejection_reason | F-SEL-04, OQ-10, §4.3 |
| StoreOperatingSchedule | Value Object / Entity | Store | Business hours + temporary closures | store_id, weekday, opening/closing, is_closed, timezone; closure(starts_at, ends_at, reason) | §4.4 |

Store states: `draft / pending_verification / active / suspended / closed`.

## 4. Catalog

| Entity | Type | Owning Aggregate | Purpose | Key Attributes | Requirements |
|---|---|---|---|---|---|
| Category | Entity | Platform/Catalog | Two-level taxonomy | id, parent_id, name, slug, display_order, is_active | F-CAT-03, §5.1 |
| Product | Entity | Product | Seller catalog listing | id, store_id, category_id, name, slug, product_status, moderation_status | F-CAT-01..04, F-SEL-02, §5.2 |
| ProductVariant | Entity | Product | Purchasable configuration | id, product_id, sku, price_amount, currency, variant_status | DM-DEC-04, §5.3 |
| ProductOption | Entity | Product | Variant dimension | id, product_id, name, display_order | §5.4 |
| ProductOptionValue | Entity | Product | Option value | id, option_id, value, display_order | §5.4 |
| ProductImage | Entity | Product | Product media | id, product_id, storage_path, image_type, display_order, is_primary, alt_text | §5.5 |
| ProductModeration | Entity | Product | Moderation decision | id, product_id, reviewer_id, moderation_status, reason | §5.6 |
| ProductVariantAttributes | Value Object | Product | Structured selected option values | attributes JSON-like | DM-DEC-05, §5.3 |

Product states: `draft / active / inactive / out_of_stock / suspended / archived`. Moderation separate: `pending / approved / rejected / suspended`.

## 5. Inventory

| Entity | Type | Owning Aggregate | Purpose | Key Attributes | Requirements |
|---|---|---|---|---|---|
| InventoryBalance | Entity | Inventory | Current stock per variant | variant_id, on_hand_quantity, reserved_quantity, updated_at | DM-DEC-06, §6.1 |
| InventoryReservation | Entity | Inventory | Stock held for checkout/order | id, variant_id, order_id/checkout_ref, quantity, reservation_status, expires_at | BR-17, §6.2 |
| StockMovement | Entity | Inventory | Auditable stock change ledger | id, variant_id, movement_type, quantity_delta, reference_type/id, actor_id, reason | §6.3 |

Reservation states: `active / consumed / released / expired`. available = on_hand − reserved.

## 6. Location, Favorites, Cart, Checkout

| Entity | Type | Owning Aggregate | Purpose | Key Attributes | Requirements |
|---|---|---|---|---|---|
| Address | Entity | User | Saved address, multiple purposes | id, user_id, label, recipient_name, phone, address_line, province/city/district/subdistrict, postal_code, lat/lng, is_default | Spec 02 §7.1 (not cataloged as an independent Phase 01 feature) |
| AddressSnapshot | Value Object | Order | Immutable delivery address copy | recipient, contact, address, region, postal, coordinates, instructions | DM-DEC-10, §7.2 |
| ServiceArea | Entity | Store | Delivery/pickup coverage | id, store_id, region_code/location_ref, service_area_type, is_active | OQ-08, §7.3 |
| Wishlist | Entity | User | Buyer favorites | id, user_id, name, created_at | F-WISH-01, §8.1 |
| WishlistItem | Entity | Wishlist | Favorite product | id, wishlist_id, product_id, added_at | §8.2 |
| Cart | Entity | Cart | Temporary selection, one Store in MVP | id, user_id, store_id, cart_status | BR-06, §9.1 |
| CartItem | Entity | Cart | Variant + quantity | id, cart_id, variant_id, quantity | §9.2 |
| CheckoutSession | Entity | Checkout | Validated checkout attempt | id, user_id, cart_id, checkout_status, idempotency_key, calculated_*, expires_at | §9.3 |
| CheckoutItem | Value Object | Checkout | Validated item at checkout | variant_id, product_id, quantity, validated_unit_price, validated_store_id, availability_result | §9.4 |

Checkout states: `initiated / validating / validated / order_created / failed / expired`.

## 7. Order, Payment, Fulfillment, Returns

| Entity | Type | Owning Aggregate | Purpose | Key Attributes | Requirements |
|---|---|---|---|---|---|
| Order | Entity | Order | Confirmed commercial transaction | id, order_number, buyer_id, store_id, order_status, currency, subtotal/shipping/discount/total_amount, idempotency_key, address_snapshot, shipping_snapshot, buyer_note | F-ORD-01..04, §10.1 |
| OrderItem | Entity | Order | Historical purchase line + snapshot | id, order_id, product_id, variant_id, *_snapshot, unit_price_amount, quantity, line_subtotal, line_total | DM-DEC-10, §10.2 |
| OrderStatusEvent | Entity | Order | Status transition history | id, order_id, previous/new_status, actor_id, reason, metadata, occurred_at | §10.3 |
| Payment | Entity | Payment | Settlement lifecycle | id, order_id, payment_reference, provider, payment_method, payment_status, amount, currency, paid_at, expired_at | BR-14, OQ-01, §11.1 |
| PaymentAttempt | Entity | Payment | One payment attempt | id, payment_id, attempt_number, provider_reference, request_idempotency_key, attempt_status | §11.2 |
| PaymentEvent | Entity | Payment | Trusted provider notification | id, payment_id, provider_event_id, event_type, verification_status, received/processed_at, payload_reference | DM-DEC-12, §11.3 |
| Refund | Entity | Payment | Amount returned to buyer | id, payment_id, order_id, return_request_id, refund_reference, refund_amount, refund_status, provider_reference | OQ-09, §13.3 |
| ShippingOption | Entity | Store | Delivery/pickup option | id, store_id, option_name, shipping_method, fee_amount, currency, service_area_reference, estimated_min/max_days, is_active | F-PLT-03, OQ-02, §12.1 |
| Shipment | Entity | Shipment | Package/fulfillment unit | id, order_id, shipment_number, shipping_method, courier_name, tracking_number, shipment_status, origin/destination_snapshot, shipped_at, delivered_at | §12.2 |
| ShipmentEvent | Entity | Shipment | Tracking progress | id, shipment_id, event_type, description, location, occurred_at, source | §12.3 |
| ShippingSnapshot | Value Object | Order | Shipping choice + fee at checkout | method, fee, option reference | DM-DEC-10, §12.4 |
| ReturnRequest | Entity | Return | Buyer return/refund claim | id, order_id, buyer_id, return_status, request_reason, description, reviewed_by/at, decision_reason | OQ-09, §13.1 |
| ReturnItem | Entity | Return | Item + quantity in return | id, return_request_id, order_item_id, requested/accepted_quantity, inspection_result, restock_decision | §13.2 |

Payment states: `pending / processing / paid / failed / expired / cancelled / partially_refunded / refunded`.
Refund states: `requested / approved / processing / succeeded / failed / cancelled`.
Return states: `requested / under_review / approved / rejected / item_in_transit / item_received / inspection_required / completed / cancelled`.

## 8. Reviews, Discounts, Notifications, Administration

| Entity | Type | Owning Aggregate | Purpose | Key Attributes | Requirements |
|---|---|---|---|---|---|
| Review | Entity | Review | Verified-purchase feedback | id, buyer_id, order_id, order_item_id, product_id, rating(1–5), body, moderation_status | F-REV-01, BR-15, §14.1 |
| Discount | Entity | Store | Simple store-level discount | id, store_id, discount_name, discount_type, discount_value, minimum_order_amount, maximum_discount_amount, starts/ends_at, usage_limit, status | DM-DEC-15, §15.1 |
| Notification | Entity | User | User-facing event | id, user_id, notification_type, title, body, reference_type/id, payload, read_at | F-PLT-01, §16.1 |
| DeviceRegistration | Entity | User | Push endpoint | id, user_id, device_token, platform, device_status, last_seen_at | OQ-04, §16.2 |
| ModerationCase | Entity | Moderation | Platform review case | id, target_type/id, case_type, case_status, priority, assigned_admin_id, reason, resolution | F-ADM-01..03, §17.1 |
| AdminAuditLog | Entity | Moderation | Privileged op audit | id, admin_id, action_type, target_type/id, before/after_snapshot, reason | §17.2 |

ModerationCase states: `open / under_review / action_required / resolved / rejected / closed`.

## 9. Value Object Inventory

- Money (amount: int minor units, currency: IDR).
- AddressSnapshot, ShippingSnapshot (immutable transaction copies).
- ProductVariantAttributes (validated option/value combos).
- ContactInformation, DateRange, ProductPriceBreakdown.
- OrderPriceBreakdown (subtotal, discount, shipping, total).

## 10. Counts

Conceptual entities: ~30. Value objects: ~7. This catalog is conceptual; Phase 03 decides table vs view vs JSON snapshot vs transactional function per spec 02 §25.4.

## 11. Resolution Status

- OQ-10: StoreVerification required document fields defined as simple academic submission fields per Guidance §7.10 (Store profile name, contact info, store name, store description, address, optional images).
- OQ-09: Return/Refund sequencing defined per Guidance §7.9 (cancellation workflow, 3-day return window, Admin review, simulated refund states).
- OQ-08: Pickup adopted as separate fulfillment method (`store_pickup`) per Guidance §7.8.
- OQ-01 / DEC-020: Payment provider is Midtrans Snap Sandbox first adapter with MockPaymentProvider fallback behind `PaymentProvider` abstraction per Guidance §7.1.