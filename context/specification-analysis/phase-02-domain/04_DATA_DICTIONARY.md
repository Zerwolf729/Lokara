# 04 — Data Dictionary

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §3–§17, §20.2, §20.6, §21.4
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

Conceptual attribute definitions across all entities: meaning, conceptual type, required/optional, uniqueness, defaults, validation, and sensitivity. Physical PostgreSQL types are deferred to Phase 03.

## 2. Global Type Conventions

| Concept | Conceptual Type | Phase 03 Mapping (indicative) |
|---|---|---|
| Identity | UUID | `UUID` |
| Timestamp | UTC instant | `TIMESTAMPTZ` |
| Money | Integer minor units + currency code | `BIGINT` + `TEXT` |
| Quantity | Integer | `INTEGER` / `BIGINT` |
| State/Enum | Canonical name | `TEXT` + check, or `ENUM` |
| Snapshot | Immutable composite | `JSONB` or dedicated columns |
| Free text | String | `TEXT` |
| Boolean flag | Boolean | `BOOLEAN` |

Rules: money never floating point; state values are canonical internal names (localized labels live in UI); timestamps stored UTC.

## 3. Identity and Access

| Entity.Attribute | Meaning | Type | Req | Unique | Validation |
|---|---|---|---|---|---|
| User.id | Account identity | UUID | Y | Y | Stable |
| User.auth_subject | Supabase Auth uid | String | Y | Y | Not duplicated credentials |
| User.account_status | Account lifecycle | Enum | Y | — | active/suspended/deletion_pending/deleted |
| User.deleted_at | Soft delete marker | Timestamp | N | — | Set only in deletion flow |
| UserProfile.user_id | Owner | UUID | Y | Y (1:1) | FK User |
| UserProfile.display_name | Public name | String | N | — | Length bound; not auth source |
| UserProfile.avatar_path | Storage path | String | N | — | Validated storage reference |
| UserProfile.phone_number | Contact | String | N | — | High sensitivity |
| UserProfile.preferred_locale | Locale | String | N | — | e.g., id, en |
| RoleAssignment.user_id | Actor | UUID | Y | composite | FK User |
| RoleAssignment.role | Capability | Enum | Y | (user_id, role) | buyer/seller/admin |
| RoleAssignment.granted_by | Granting admin/system | UUID | Y | — | Trusted grant only |
| RoleAssignment.revoked_at | Revocation time | Timestamp | N | — | Revocation keeps history |

## 4. Store Management

| Entity.Attribute | Meaning | Type | Req | Unique | Validation |
|---|---|---|---|---|---|
| Store.id | Store identity | UUID | Y | Y | — |
| Store.owner_id | Primary owner | UUID | Y | — | FK User; ownership constraint |
| Store.name | Display name | String | Y | — | Length bound |
| Store.slug | URL key | String | Y | Y | URL-safe; immutable after publish |
| Store.store_status | Lifecycle | Enum | Y | — | draft/pending_verification/active/suspended/closed |
| Store.verification_status | Derived/rolled-up | Enum | Y | — | Mirrors latest StoreVerification decision |
| Store.timezone | Schedule zone | String | Y | — | IANA zone |
| Store.holiday_mode | Temporary closure flag | Boolean | N | — | Default false |
| StoreMember.store_id | Membership Store | UUID | Y | composite | FK Store |
| StoreMember.user_id | Member | UUID | Y | (store_id,user_id) | FK User |
| StoreMember.member_role | Operational role | Enum | Y | — | owner/manager/catalog_manager/order_manager |
| StoreMember.membership_status | Active/revoked | Enum | Y | — | Revocation drops access |
| StoreVerification.id | Submission identity | UUID | Y | Y | — |
| StoreVerification.store_id | Verified Store | UUID | Y | — | FK Store |
| StoreVerification.submitted_by | Submitter | UUID | Y | — | Store member |
| StoreVerification.verification_status | Decision state | Enum | Y | — | draft/submitted/under_review/approved/rejected/resubmission_required |
| StoreVerification.reviewer_id | Admin reviewer | UUID | N | — | Admin only |
| StoreVerification.rejection_reason | Decision reason | String | N | — | Required when rejected |
| StoreOperatingSchedule.weekday | Day | Int/Enum | Y | (store,weekday) | 0–6 |
| StoreOperatingSchedule.opening_time/closing_time | Hours | Time | Y | — | Overnight handled explicitly |
| StoreOperatingSchedule.is_closed | Closed day | Boolean | Y | — | Default false |

## 5. Catalog

| Entity.Attribute | Meaning | Type | Req | Unique | Validation |
|---|---|---|---|---|---|
| Category.id | Category identity | UUID | Y | Y | — |
| Category.parent_id | Parent category | UUID | N | — | No cycles; two-level MVP |
| Category.slug | URL key | String | Y | Y | URL-safe |
| Category.display_order | Sort | Int | Y | — | Non-negative |
| Category.is_active | Available | Boolean | Y | — | Inactive blocks new publication |
| Product.id | Product identity | UUID | Y | Y | — |
| Product.store_id | Owning Store | UUID | Y | — | FK Store; ownership inherited |
| Product.category_id | Primary category | UUID | Y | — | FK Category; active required to publish |
| Product.product_status | Commercial lifecycle | Enum | Y | — | draft/active/inactive/out_of_stock/suspended/archived |
| Product.moderation_status | Moderation shadow | Enum | Y | — | pending/approved/rejected/suspended |
| Product.slug | URL key | String | Y | (store_id, slug) | Unique within Store |
| Product.published_at | Publish time | Timestamp | N | — | Set on publish |
| ProductVariant.id | Variant identity | UUID | Y | Y | — |
| ProductVariant.product_id | Parent Product | UUID | Y | — | FK Product |
| ProductVariant.sku | Stock unit id | String | Y | (store_id, sku) | Unique per Store |
| ProductVariant.price_amount | Price | Money | Y | — | Integer > 0 when purchasable |
| ProductVariant.currency | Currency | String | Y | — | IDR default |
| ProductVariant.compare_at_price | Reference price | Money | N | — | ≥ price if present |
| ProductVariant.variant_status | Lifecycle | Enum | Y | — | e.g., active/inactive/out_of_stock |
| ProductVariant.attributes | Selected option values | VO/JSON | Y | (product, combo) | Validated against options |
| ProductOption.id | Dimension | UUID | Y | Y | — |
| ProductOptionValue.id | Value | UUID | Y | (option_id,value) | — |
| ProductImage.id | Media identity | UUID | Y | Y | — |
| ProductImage.storage_path | Canonical path | String | Y | — | Storage reference, not client URL |
| ProductImage.is_primary | Primary flag | Boolean | Y | at most one true | Enforced per product |

## 6. Inventory

| Entity.Attribute | Meaning | Type | Req | Unique | Validation |
|---|---|---|---|---|---|
| InventoryBalance.variant_id | Stock owner | UUID | Y | Y (1:1) | FK ProductVariant |
| InventoryBalance.on_hand_quantity | Physical stock | Int | Y | — | ≥ 0 |
| InventoryBalance.reserved_quantity | Held stock | Int | Y | — | ≥ 0 and ≤ on_hand |
| InventoryReservation.id | Reservation | UUID | Y | Y | — |
| InventoryReservation.variant_id | Variant held | UUID | Y | — | FK ProductVariant |
| InventoryReservation.order_id/checkout_reference | Holding reference | UUID | Y | — | One source |
| InventoryReservation.quantity | Held qty | Int | Y | — | > 0 |
| InventoryReservation.reservation_status | State | Enum | Y | — | active/consumed/released/expired |
| InventoryReservation.expires_at | Expiry | Timestamp | Y | — | Policy-aligned |
| StockMovement.id | Movement | UUID | Y | Y | — |
| StockMovement.variant_id | Variant | UUID | Y | — | FK ProductVariant |
| StockMovement.movement_type | Reason class | Enum | Y | — | initial/manual/reservation_*/sale/return/damaged/correction |
| StockMovement.quantity_delta | Signed change | Int | Y | — | Non-zero |
| StockMovement.reference_type/id | Business link | String/UUID | N | — | Order/return/adjustment ref |
| StockMovement.actor_id | Actor | UUID | N | — | Seller/admin/system |

## 7. Location, Favorites, Cart, Checkout

| Entity.Attribute | Meaning | Type | Req | Unique | Validation |
|---|---|---|---|---|---|
| Address.id | Address | UUID | Y | Y | — |
| Address.user_id | Owner | UUID | Y | — | FK User; own-only mutation |
| Address.address_line | Street | String | Y | — | High sensitivity |
| Address.province/city/district/subdistrict | Admin region | String | N | — | Structured region |
| Address.postal_code | Postal | String | N | — | Format check |
| Address.latitude/longitude | Coordinates | Decimal | N | — | Range validated when present |
| Address.is_default | Default flag | Boolean | Y | at most one per purpose | Enforced |
| Wishlist.id | Wishlist | UUID | Y | Y | — |
| Wishlist.user_id | Owner | UUID | Y | — | One default in MVP |
| WishlistItem.id | Favorite | UUID | Y | — | — |
| WishlistItem.wishlist_id | Parent | UUID | Y | (wishlist,product) | Prevent duplicates |
| WishlistItem.product_id | Product | UUID | Y | — | FK Product |
| Cart.id | Cart | UUID | Y | Y | — |
| Cart.user_id | Buyer | UUID | Y | — | FK User |
| Cart.store_id | Store scope | UUID | Y | — | One Store per cart MVP |
| Cart.cart_status | Lifecycle | Enum | Y | — | active/abandoned/converted |
| CartItem.cart_id | Parent | UUID | Y | (cart,variant) | One variant per cart |
| CartItem.variant_id | Variant | UUID | Y | — | FK ProductVariant |
| CartItem.quantity | Qty | Int | Y | — | > 0 |
| CheckoutSession.idempotency_key | Retry key | String | Y | Y (scoped) | Prevents duplicate |
| CheckoutSession.calculated_subtotal/shipping/discount/total | Server totals | Money | Y | — | Server-computed |
| CheckoutSession.expires_at | TTL | Timestamp | Y | — | Enforced |

## 8. Order, Payment, Fulfillment, Returns

| Entity.Attribute | Meaning | Type | Req | Unique | Validation |
|---|---|---|---|---|---|
| Order.id | Order | UUID | Y | Y | — |
| Order.order_number | Human ref | String | Y | Y | Generated |
| Order.buyer_id | Buyer | UUID | Y | — | FK User |
| Order.store_id | Store | UUID | Y | — | FK Store |
| Order.order_status | Lifecycle | Enum | Y | — | pending_payment/processing/ready_to_ship/shipped/delivered/cancelled |
| Order.currency | Currency | String | Y | — | IDR default |
| Order.subtotal/shipping/discount/total_amount | Amounts | Money | Y | — | Server-calculated; total ≥ 0 |
| Order.idempotency_key | Retry key | String | Y | Y (scoped) | — |
| Order.address_snapshot / shipping_snapshot | Historical copies | Snapshot | Y | — | Immutable |
| Order.buyer_note | Note | String | N | — | Length bound |
| Order.completed_at / cancelled_at | Terminal times | Timestamp | N | — | Consistent with status |
| OrderItem.order_id | Parent | UUID | Y | — | FK Order |
| OrderItem.product_id / variant_id | Traceability refs | UUID | N | — | May be null after deletion; snapshot authoritative |
| OrderItem.product_name_snapshot / variant_name_snapshot / sku_snapshot | Historical identity | String | Y | — | Immutable |
| OrderItem.unit_price_amount | Purchase price | Money | Y | — | Integer |
| OrderItem.quantity | Qty | Int | Y | — | > 0 |
| OrderItem.line_subtotal / line_total | Line totals | Money | Y | — | Server-calculated |
| OrderStatusEvent.previous_status/new_status | Transition | Enum | Y | — | Backend-validated |
| OrderStatusEvent.actor_id | Actor | UUID | N | — | Buyer/seller/admin/system |
| Payment.id | Payment | UUID | Y | Y | — |
| Payment.order_id | Order | UUID | Y | — | FK Order |
| Payment.payment_reference | Provider ref | String | N | — | Provider-neutral |
| Payment.provider | Provider key | String | N | — | APPROVED: Midtrans Snap Sandbox first adapter, MockPaymentProvider fallback (Guidance §7.1) |
| Payment.payment_status | State | Enum | Y | — | pending/processing/paid/failed/expired/cancelled/partially_refunded/refunded |
| Payment.amount | Amount | Money | Y | — | > 0 |
| PaymentAttempt.attempt_number | Sequence | Int | Y | (payment,attempt) | Monotonic |
| PaymentAttempt.request_idempotency_key | Retry key | String | Y | Y (scoped) | — |
| PaymentEvent.provider_event_id | Provider event id | String | Y | Y (provider,event) | Deduplicate |
| PaymentEvent.verification_status | Trust check | Enum | Y | — | Verified server-side |
| Refund.payment_id | Source payment | UUID | Y | — | FK Payment |
| Refund.refund_amount | Refunded | Money | Y | — | ≤ refundable; partials allowed |
| Refund.refund_status | State | Enum | Y | — | requested/approved/processing/succeeded/failed/cancelled |
| ShippingOption.id | Option | UUID | Y | Y | — |
| ShippingOption.store_id | Store | UUID | Y | — | FK Store |
| ShippingOption.shipping_method | Method | Enum | Y | — | seller_courier/local_delivery/store_pickup (pickup OPEN) |
| ShippingOption.fee_amount | Fee | Money | Y | — | ≥ 0 |
| Shipment.id | Shipment | UUID | Y | Y | — |
| Shipment.order_id | Order | UUID | Y | — | FK Order |
| Shipment.shipment_status | State | Enum | Y | — | prepared/…/delivered/failed/returned |
| Shipment.tracking_number | Tracking | String | N | — | Manual in MVP |
| Shipment.origin/destination_snapshot | Address copies | Snapshot | N | — | Immutable |
| ShipmentEvent.event_type | Event | Enum | Y | — | Chronological |
| ReturnRequest.order_id | Order | UUID | Y | — | FK Order |
| ReturnRequest.return_status | State | Enum | Y | — | requested/…/completed/cancelled |
| ReturnItem.order_item_id | Item | UUID | Y | — | FK OrderItem |
| ReturnItem.requested_quantity | Requested | Int | Y | — | ≤ purchased |
| ReturnItem.accepted_quantity | Accepted | Int | N | — | ≤ requested |

## 9. Reviews, Discounts, Notifications, Admin

| Entity.Attribute | Meaning | Type | Req | Unique | Validation |
|---|---|---|---|---|---|
| Review.order_item_id | Purchase | UUID | Y | (buyer,product) uniqueness (approved, Guidance §7.11 P2-DEC-07) | FK OrderItem |
| Review.rating | Score | Int | Y | — | 1–5 |
| Review.body | Text | String | N | — | Length bound |
| Review.moderation_status | Moderation | Enum | Y | — | pending/approved/rejected |
| Discount.store_id | Store | UUID | Y | — | FK Store |
| Discount.discount_type | Type | Enum | Y | — | e.g., fixed/percentage |
| Discount.discount_value | Value | Int | Y | — | > 0; % ≤ 100 |
| Discount.starts_at/ends_at | Validity | Timestamp | Y | — | start < end |
| Discount.status | Lifecycle | Enum | Y | — | draft/active/expired/disabled |
| Notification.user_id | Owner | UUID | Y | — | Private |
| Notification.notification_type | Type | Enum | Y | — | — |
| Notification.read_at | Read time | Timestamp | N | — | Default null |
| Notification.payload | JSON payload | JSON | N | — | No sensitive data |
| DeviceRegistration.device_token | Push token | String | Y | Y | Sensitive operational |
| DeviceRegistration.device_status | State | Enum | Y | — | active/revoked |
| ModerationCase.target_type/target_id | Subject | Enum/UUID | Y | — | Polymorphic |
| ModerationCase.case_status | State | Enum | Y | — | open/…/closed |
| AdminAuditLog.admin_id | Actor | UUID | Y | — | Admin only |
| AdminAuditLog.before/after_snapshot | Change | Snapshot | N | — | No secrets/PII beyond need |
| AdminAuditLog.action_type | Action | Enum | Y | — | Append-only |

## 10. Sensitivity Classification

| Attribute | Class | Handling |
|---|---|---|
| auth_subject | Sensitive | Never in public queries |
| phone_number, address_line, recipient_name | Sensitive PII | RLS-restricted; snapshots protected |
| device_token | Sensitive operational | RLS-restricted; revocable |
| payment_reference, provider_reference | Sensitive financial | Server-only; no client exposure of raw payloads |
| buyer_note, review.body, return description | User content | Visible only per access rule |

## 11. Notes

- Previously-open fields are now resolved: provider per OQ-01 (Guidance §7.1), pickup per OQ-08 (§7.8), refund per OQ-09 (§7.9), verification per OQ-10 (§7.10).
- Enum values above are conceptual; Phase 03 fixes encodings and constraints.
- `Money` never uses floating point; IDR is the only active currency, currency code preserved anyway.