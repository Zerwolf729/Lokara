# 06 — QUALITY, INTEGRATION, AND RELEASE SPECIFICATION

**Project:** Lokara — Local Marketplace Application  
**Phase:** 06 — Quality, Integration, Security, Performance, and Release  
**Status:** Quality and Release Baseline — Upstream Contract Verification Required  
**Primary Audience:** AI Coding Agents, QA Engineers, Flutter Engineers, Backend Engineers, and Release Engineers  
**Dependencies:** Phase 01–05  
**Primary Stack:** Flutter, Dart, Riverpod, GoRouter, Supabase, PostgreSQL, RLS, Edge Functions, Storage, Drift/SQLite, Midtrans Snap Sandbox

---

# 1. PURPOSE AND QUALITY AUTHORITY

## 1.1 Objective

This specification defines how Lokara is tested, integrated, secured, optimized, and prepared for release.

It converts approved requirements, domain invariants, backend contracts, UI behavior, and feature workflows into repeatable verification procedures and measurable release gates.

Quality assurance must prove that:

- Approved business requirements work correctly.
- Domain invariants remain valid.
- Buyer, Seller, and Admin permissions are enforced.
- Database and application behavior remain consistent.
- Critical transactions are safe under retries and concurrency.
- UI behavior is correct across supported screen sizes.
- External integrations handle success and failure safely.
- Performance and reliability meet agreed targets.
- Builds are reproducible and release artifacts are secure.
- Known limitations are documented rather than concealed.

A successful build is not proof of application correctness.

## 1.2 Specification Authority

Follow this authority order:

1. Latest explicit Project Owner instruction.
2. Approved Phase 01 product requirements and decisions.
3. Approved Phase 02 domain model, lifecycles, and invariants.
4. Verified Phase 03 backend contracts and actual deployed behavior.
5. Phase 04 UI/UX and responsive specifications.
6. Phase 05 feature implementation contracts.
7. This Phase 06 quality and release specification.
8. REA research and external technical references.

Phase 01 and Phase 02 are the approved product/domain baseline. Do not reopen their decisions merely because an implementation or test fails.

Phase 03 and Phase 04 may contain unresolved contracts. Test what is already specified, identify mismatches, and classify unresolved areas explicitly. Do not invent expected behavior to make a test pass.

## 1.3 Quality Principles

1. Test business behavior, not implementation details alone.
2. Test both allowed and denied operations.
3. Prioritize financial, inventory, authorization, and historical-data integrity.
4. Test failure, retry, concurrency, and recovery paths.
5. Use the same authorization context as the real application.
6. Keep test data isolated and deterministic.
7. Never use production customer data for ordinary tests.
8. Never expose secrets in test output or reports.
9. Preserve evidence for every release-critical result.
10. Do not mark an untested feature as verified.

## 1.4 Phase Responsibilities

| Phase | Quality responsibility |
|---|---|
| 01 | Defines product requirements, business rules, NFRs, journeys, and acceptance criteria. |
| 02 | Defines entities, aggregate boundaries, lifecycles, and domain invariants. |
| 03 | Defines backend integrity, grants, RLS, database functions, and trusted operations. |
| 04 | Defines visual, responsive, accessibility, and interaction expectations. |
| 05 | Implements complete feature workflows and feature-level tests. |
| 06 | Independently validates integration, security, performance, reliability, and release readiness. |

Phase 06 must not duplicate Phase 05 implementation instructions. It verifies their results.

---

# 2. REQUIREMENTS TRACEABILITY AND TEST GOVERNANCE

## 2.1 Required Traceability

Every critical test must have a traceability chain:

`FR / BR / OBJ / NFR / AC → Domain / Invariant → Backend Contract → Feature Workflow → Test Case → Evidence`

Preserve canonical IDs from Phase 01 and Phase 02.

At minimum, maintain traceability for:

- FR-AUTH-01..06.
- FR-CAT-01..08.
- FR-CHECKOUT-01.
- BR-01..BR-22.
- OBJ-01..OBJ-08.
- NFR-01..NFR-09.
- AC-01..AC-11.
- DM-01..DM-22.
- P2-DEC-01..P2-DEC-08.

Do not invent new requirement IDs when existing IDs apply.

Where a Phase 03/04 implementation has no stable identifier, create a test-case ID and reference its exact document section or backend object.

## 2.2 Test Case Structure

Each important test case must contain:

| Field | Description |
|---|---|
| Test ID | Stable unique identifier |
| Requirement | FR, BR, NFR, AC, or domain invariant |
| Feature | Buyer, Seller, Admin, or shared feature |
| Preconditions | Account, data, and system state |
| Test data | Deterministic fixtures |
| Steps | Reproducible actions |
| Expected result | Observable expected behavior |
| Actual result | Real execution result |
| Evidence | Logs, screenshots, SQL output, or test report |
| Status | PASS / FAIL / BLOCKED / NOT_TESTED |
| Defect | Linked issue when applicable |

A test is `PASS` only when its expected behavior is demonstrated by evidence.

## 2.3 Evidence Classification

Use these labels consistently:

| Status | Meaning |
|---|---|
| `PASS` | Test executed and expected behavior verified. |
| `FAIL` | Test executed and actual behavior violated the expected result. |
| `BLOCKED` | Test cannot run because a dependency or contract is unresolved. |
| `NOT_TESTED` | No valid execution evidence exists. |
| `PARTIAL` | Some assertions passed, but coverage is incomplete. |
| `NOT_APPLICABLE` | Explicitly excluded from the approved MVP scope. |

Do not equate a missing test with a passing test.

Do not equate a configured integration with a verified integration.

## 2.4 Risk-Based Prioritization

Prioritize tests in this order:

- **Critical:** authentication, authorization, payment integrity, order creation, inventory, RLS, refunds, and sensitive data.
- **High:** Seller onboarding, product publication, checkout, fulfillment, storage ownership, and session management.
- **Medium:** search, filtering, favorites, notifications, responsive behavior, and dashboard metrics.
- **Low:** minor visual polish and non-critical animation details.

Critical and High defects must block the relevant release gate.

---

# 3. TESTING STRATEGY

Use a practical testing pyramid:

1. Unit tests.
2. Repository and service tests.
3. Widget tests.
4. Database and backend integration tests.
5. Application integration tests.
6. Critical end-to-end tests.
7. Security, performance, and release verification.

Prefer many fast deterministic tests and a smaller number of complete E2E journeys.

## 3.1 Unit Testing

Test isolated application and domain behavior:

- Input validation.
- Domain rules.
- State transitions.
- DTO and model mapping.
- Repository error mapping.
- Price and quantity display calculations.
- Idempotency-key reuse.
- Retry classification.
- Offline operation rules.
- Date and time calculations.
- Return eligibility calculation.
- Permission-dependent presentation logic.

Use mocks or fakes for external dependencies.

Do not call live Midtrans or production Supabase from ordinary unit tests.

For money:

- Use integer IDR values.
- Verify rounding and formatting.
- Never use floating-point arithmetic as the authoritative transaction calculation.

For time-dependent rules:

- Inject a clock or controllable time source.
- Test boundary dates and timezone behavior.
- Avoid tests that depend on the machine's current clock.

## 3.2 Repository and Service Testing

Verify:

- Correct query filters.
- Correct ordering and pagination.
- DTO mapping.
- Nullability and invalid response handling.
- Remote/local source coordination.
- Safe caching.
- Error normalization.
- Retry behavior.
- Idempotent mutation handling.
- Provider abstraction behavior.

Use the same repository contracts consumed by Flutter features.

A repository test that bypasses the real authorization context cannot prove RLS security.

## 3.3 Widget Testing

Every relevant data-driven screen must be tested for:

- Initial/loading state.
- Loaded state.
- Empty state.
- Error state.
- Retry.
- Validation errors.
- Disabled and submitting states.
- Success feedback.
- Unauthorized or unavailable state.
- Responsive overflow and layout behavior.

Test user interaction, not only widget construction.

Important widgets include:

- Product cards.
- Variant selectors.
- Cart item controls.
- Checkout summary.
- Address selection.
- Payment state presentation.
- Order status timeline.
- Seller product forms.
- Inventory adjustment forms.
- Verification forms.
- Admin review actions.

Use stable keys only where they improve reliable testing.

## 3.4 Integration Testing

Integration tests must verify that multiple components work together.

Include:

- Auth state and route guards.
- Riverpod providers and repositories.
- Supabase Data API operations.
- PostgreSQL RPCs.
- Edge Functions.
- Storage upload and download.
- Drift persistence.
- Remote/local reconciliation.
- Payment provider adapters.
- Buyer/Seller mode switching.

Run critical application integration tests on a real Android device or emulator and on Chrome for Flutter Web where relevant.

Remember that Flutter's standard `integration_test` package cannot fully automate native platform UI such as certain permission dialogs. Use an appropriate native-capable test tool, such as Patrol, when those interactions must be tested.

## 3.5 End-to-End Testing

E2E tests must cover complete business journeys rather than isolated screens.

Required journey groups:

**Buyer**
- Guest browsing.
- Authentication and session restoration.
- Product discovery.
- Variant selection.
- Favorites.
- Cart.
- Checkout.
- Payment.
- Order history and detail.
- Fulfillment tracking.
- Eligible cancellation/return.
- Review submission.

**Seller**
- Buyer-to-Seller onboarding.
- Store verification.
- Product creation and editing.
- Image upload.
- Variant and inventory management.
- Order processing.
- Shipping/pickup updates.
- Store management.

**Admin**
- Verification review.
- Product/Store moderation.
- Return/refund simulation review.
- Audit history inspection.

Run tests against controlled accounts and isolated test data.

---

# 4. PHASE 01 AND PHASE 02 ACCEPTANCE VALIDATION

## 4.1 Phase 01 Coverage

The quality plan must cover the 30 catalogued features, 22 business rules, 10 user journeys, nine NFR groups, and 11 release-level acceptance criteria.

Use the actual Phase 01 analysis documents as the test source:

- `01_REQUIREMENTS_ANALYSIS.md`
- `03_FEATURE_CATALOG.md`
- `04_FEATURE_PRIORITY_MATRIX.md`
- `05_USER_JOURNEYS.md`
- `06_BUSINESS_RULES_CATALOG.md`
- `07_NON_FUNCTIONAL_REQUIREMENTS.md`
- `08_ACCEPTANCE_CRITERIA.md`
- `09_REQUIREMENT_TRACEABILITY_MATRIX.md`

Do not test only the happy paths.

For every important journey, cover:

1. Successful completion.
2. Invalid input.
3. Missing or unavailable data.
4. Unauthorized operation.
5. Network interruption.
6. Duplicate submission.
7. Stale data.
8. Recovery or retry.

## 4.2 Phase 02 Invariant Coverage

Build an explicit test mapping for all 22 domain invariants.

At minimum, validate these critical invariants:

**Identity and authorization**
- One User may hold Buyer and Seller capabilities.
- Admin is a platform-level role, not Store membership.
- Users cannot grant themselves Admin privileges.

**Store**
- Store ownership and Store membership remain distinct.
- Store verification is independent of Store existence.
- Suspended or unverified Stores cannot perform prohibited operations.

**Catalog and inventory**
- Product and ProductVariant remain separate.
- ProductVariant is the purchasable and inventory-bearing unit.
- Inventory cannot become negative.
- Reserved quantity cannot exceed on-hand quantity.
- Inventory movements remain auditable.

**Cart and Order**
- Cart and Order are separate.
- Cart checkout respects the single-Store MVP constraint.
- OrderItem preserves historical purchase values.
- AddressSnapshot and ShippingSnapshot remain immutable.

**Payment and fulfillment**
- Payment and Order lifecycles remain separate.
- Shipment and Order are not interchangeable.
- Invalid lifecycle transitions are rejected.
- Payment success is established by trusted server-side processing.

**Returns, refunds, and reviews**
- ReturnRequest, ReturnItem, and Refund remain separate.
- Refund amount cannot exceed the permitted refundable balance.
- Inventory restoration is idempotent.
- Review eligibility is tied to a valid purchase.
- Review uniqueness follows the approved Buyer/Product rule.

Use the exact invariant definitions in Phase 02 rather than rewriting them from memory.

---

# 5. DATABASE, MIGRATION, AND SUPABASE TESTING

## 5.1 Database Test Environment

Use a dedicated development/test environment.

Preferred workflow:

1. Inspect the current migration files.
2. Reconcile local migration history with the remote project.
3. Start a local Supabase stack when Docker is available.
4. Apply migrations from a clean database.
5. Run database tests.
6. Run application-level tests using authenticated Supabase clients.
7. Verify the deployed development project separately.
8. Preserve test evidence.

Do not run destructive reset operations against the shared remote project.

If Docker is unavailable:

- Run static SQL checks where possible.
- Use an isolated test project or authorized test database.
- Run safe read-only remote inspections.
- Clearly mark local migration tests as `BLOCKED`.
- Do not claim `supabase db reset` or local integration tests passed.

## 5.2 Migration Testing

Verify:

- Migrations apply in the correct order.
- Clean installation succeeds.
- Reapplication behavior is understood.
- Constraints and indexes exist.
- Foreign keys behave correctly.
- Triggers execute as intended.
- Functions compile and have correct privileges.
- Rollback or forward-recovery procedures are documented.
- Existing records remain valid after schema changes.
- Local and remote schema versions agree.

Do not edit old applied migrations casually. Prefer a new corrective migration.

Never rewrite migration history or apply destructive schema changes without authorization.

## 5.3 RLS and GRANT Testing

RLS testing is a release-critical requirement.

For every exposed table, verify:

1. RLS is enabled.
2. SQL grants are restricted to intended operations.
3. SELECT policies enforce visibility.
4. INSERT policies enforce ownership and valid relationships.
5. UPDATE policies prevent unauthorized field changes.
6. DELETE policies follow the approved retention rules.
7. SECURITY DEFINER functions cannot be abused for privilege escalation.
8. Anonymous access is limited to explicitly public data.

Remember:

**SQL grants and RLS policies are separate security checks.**

A policy does not automatically grant SQL privileges, and a grant does not bypass RLS.

## 5.4 Role and Ownership Matrix

Use separate authenticated test accounts:

- Guest/anonymous.
- Buyer A.
- Buyer B.
- Seller A.
- Seller B.
- Admin.

Verify both permitted and denied operations.

| Scenario | Expected result |
|---|---|
| Buyer A reads own Cart | Allowed |
| Buyer B reads Buyer A Cart | Denied/no rows |
| Buyer A modifies Buyer B address | Denied |
| Seller A modifies Seller B Product | Denied |
| Seller reads Order from unrelated Store | Denied |
| Buyer modifies Seller inventory | Denied |
| Buyer directly confirms Payment | Denied |
| Seller modifies Payment result | Denied |
| User grants own Admin role | Denied |
| Non-Admin approves Store verification | Denied |
| Admin performs authorized moderation | Allowed |
| Anonymous user reads unpublished Product | Denied |
| Unauthorized user reads private verification media | Denied |

Use real authenticated clients and the same application access path.

Do not use the service-role client to prove that ordinary users are protected.

## 5.5 pgTAP

Use pgTAP for database-level tests where supported.

Suggested test areas:

- Table and constraint existence.
- Function existence and signatures.
- Function privileges.
- RLS policy behavior.
- Role ownership.
- Invalid state transitions.
- Unique constraints.
- Inventory integrity.
- Idempotency constraints.
- Append-only audit behavior.

Run:

```bash
supabase test db
```

Write tests that prove both positive and negative access.

For RLS, use two independent authenticated users. A test that only proves User A can access their own record is insufficient.

For filtered UPDATE/DELETE operations, read the record again and assert that no unauthorized change occurred. A request returning no error does not necessarily mean a row was modified.

## 5.6 Trusted Function Testing

For every privileged RPC or Edge Function, verify:

- Caller authentication.
- Caller ownership.
- Required role/capability.
- Input validation.
- SQL privilege boundary.
- Search path safety.
- Transaction atomicity.
- Idempotency.
- Error handling.
- Side effects.
- Audit events.
- Safe response fields.

Test `SECURITY DEFINER` functions specifically for privilege escalation.

Never solve a failed test by disabling RLS or granting broad access.

---

# 6. CRITICAL TRANSACTION AND CONCURRENCY TESTS

## 6.1 Checkout and Order Creation

Test:

1. Valid Cart checkout.
2. Empty Cart.
3. Cart owned by another Buyer.
4. Product unpublished before checkout.
5. Store suspended before checkout.
6. Variant unavailable.
7. Price changed after Cart loading.
8. Invalid quantity.
9. Invalid address ownership.
10. Invalid shipping option.
11. Duplicate checkout submission.
12. Request timeout after the backend may have committed.
13. Partial failure during order creation.
14. Two concurrent checkouts for the last unit.

Expected results:

- Backend recalculates authoritative totals.
- Invalid checkout is rejected.
- Order and OrderItem creation are atomic.
- Inventory reservation is atomic.
- Duplicate logical requests do not create duplicate Orders.
- Failed transactions do not leave partial inventory reservations.
- Historical Order snapshots remain stable.

## 6.2 Inventory Concurrency

Simulate at least two Buyers purchasing the final available unit simultaneously.

Expected:

- Exactly one reservation succeeds.
- The other request receives a safe insufficient-inventory/conflict result.
- Available inventory never becomes negative.
- Reserved inventory never exceeds on-hand inventory.
- StockMovement history matches the final balance.
- No duplicate reservation is created by retries.

Test expiration and cancellation:

- Reservation expires once.
- Reservation release is idempotent.
- Reserved quantity is decremented exactly once.
- Consumed reservations cannot be released again.
- Cancellation does not restore stock more than once.

Use database transactions and controlled concurrent requests, not sequential UI taps alone.

## 6.3 Payment and Order Integrity

Test:

- Payment initiated successfully.
- Payment remains pending.
- Payment succeeds.
- Payment fails.
- Payment expires.
- Buyer closes the payment screen.
- Provider request times out.
- Duplicate provider notification.
- Invalid signature.
- Wrong order reference.
- Wrong amount or currency.
- Delayed success notification.
- Payment event arrives after an Order cancellation.
- Repeated payment initiation request.

Expected:

- Payment and Order statuses remain separate.
- Pending is not treated as paid.
- Client redirects never confirm Payment.
- Only verified server-side events can establish payment success.
- Duplicate notifications do not duplicate state changes.
- Order transitions follow the approved lifecycle.
- Inventory reservation handling follows the approved policy.
- Provider events are traceable and safely deduplicated.

## 6.4 Refund and Return Integrity

Test:

- Eligible Buyer submits a ReturnRequest.
- Ineligible Buyer attempts a ReturnRequest.
- Request is submitted outside the approved return window.
- Duplicate request.
- Invalid OrderItem ownership.
- Requested quantity exceeds purchased quantity.
- Admin approves or rejects.
- Refund amount exceeds the permitted amount.
- Multiple refund attempts.
- Duplicate simulated refund.
- Inventory restoration after an approved return.

Expected:

- ReturnRequest and Refund remain separate.
- The approved three-calendar-day return rule is enforced consistently.
- Admin approval follows the approved policy.
- Refund is clearly marked as simulated in the MVP.
- No real settlement is claimed.
- Cumulative refund amount cannot exceed the eligible amount.
- Inventory restoration is idempotent.

---

# 7. EDGE FUNCTIONS AND EXTERNAL INTEGRATION TESTING

## 7.1 Edge Function Testing

Test all deployed functions and their callers.

For each function:

- Valid request.
- Invalid JSON.
- Missing required fields.
- Unauthenticated request.
- Unauthorized role.
- Invalid resource ownership.
- Duplicate request.
- Provider/network timeout.
- Database failure.
- Unexpected provider response.
- Safe error response.
- Logging without secrets.

Test `verify_jwt` and any intentional unauthenticated webhook configuration.

An unauthenticated webhook endpoint must verify the provider's signature and transaction details independently.

## 7.2 Midtrans Snap Sandbox

The approved first payment adapter is Midtrans Snap Sandbox. `MockPaymentProvider` is used for deterministic development and tests.

Verify:

1. Backend creates a valid Snap transaction.
2. Flutter receives only the client-safe payment information.
3. Flutter opens the payment experience correctly.
4. Pending state is displayed accurately.
5. Successful payment is confirmed by the backend notification.
6. Failed/expired payment is handled correctly.
7. Invalid notification signatures are rejected.
8. Duplicate notifications are safe.
9. Amount, currency, order reference, and transaction identity are validated.
10. Order and Payment transitions remain consistent.

Security:

- `MIDTRANS_SERVER_KEY` remains server-side.
- `MIDTRANS_SIGNATURE_KEY` remains server-side.
- Never place either key in Flutter, Git, screenshots, or logs.
- Do not trust client callbacks as payment confirmation.
- Verify the current official Midtrans signature contract before changing webhook verification.
- Keep sandbox and production credentials separate.

The existence of Edge Function secrets and a Notification URL is not proof that the complete payment lifecycle works.

Do not test real payments or settlement during Sandbox validation.

## 7.3 Google OAuth

Test the complete browser authentication flow:

- Authorized origin.
- Supabase callback.
- Redirect allowlist.
- Google account selection.
- Successful callback.
- Cancelled login.
- OAuth error.
- Session initialization.
- Profile initialization.
- Refresh token/session restoration.
- Logout.
- Unauthorized route handling.

Verify the OAuth Client belongs to the intended Lokara configuration.

Do not request or expose Google Client Secret in chat or source control.

A dashboard configuration check is not an E2E test.

## 7.4 Storage Integration

Test:

- Valid image upload.
- Invalid MIME type.
- Oversized file.
- Unauthorized Store upload.
- Cross-Store access.
- Private document access.
- Signed URL expiry.
- Upload retry.
- Upload success followed by metadata-save failure.
- Safe replacement and deletion.
- Abandoned upload cleanup.

Verify actual bucket policies and object ownership.

A bucket being private does not automatically prove its object policies are correct.

---

# 8. OFFLINE, DRIFT, AND SYNCHRONIZATION TESTING

## 8.1 Local Persistence

Verify:

- Database initialization.
- Schema creation.
- Migration between local schema versions.
- Insert, read, update, and delete.
- Serialization and mapping.
- Persistence after application restart.
- Corrupt or incomplete local record handling.
- User-scoped data isolation.
- Cache expiration and refresh.

Never store backend secrets or unnecessary sensitive data in Drift.

## 8.2 Offline Behavior

Test:

- First launch without network.
- Previously cached catalog.
- Cached Product detail.
- Network interruption during browsing.
- Network interruption during a safe local operation.
- Network restoration.
- Pending-operation retry.
- Duplicate synchronization request.
- Stale remote data.
- User session expiration.

## 8.3 Transaction Restrictions

Do not report these as successful offline operations:

- Order creation.
- Inventory reservation.
- Payment initiation/confirmation.
- Order transition.
- Refund processing.
- Admin approval.
- Seller verification.

If a critical request times out, reconcile against the remote source of truth before retrying.

## 8.4 Synchronization Integrity

Verify:

- Stable operation identifiers.
- Stable idempotency keys.
- Deterministic retry.
- Conflict detection.
- Ownership validation.
- Server version/timestamp handling.
- No silent overwriting of newer remote data.
- Accurate synchronization status.

Local success and remote synchronization success must be represented as separate states.

---

# 9. UI, RESPONSIVE, AND ACCESSIBILITY VALIDATION

## 9.1 Mandatory Design References

Read before UI quality work:

- `context/UI_CONTEXT.md`
- `04_UI_UX_DESIGN_SYSTEM.md`
- Relevant Phase 05 workflow.
- Relevant Phase 01 journey and acceptance criteria.

Verify the Harbor Estuary identity, centralized tokens, Light Theme, and Material 3 conventions.

## 9.2 Responsive Test Matrix

Use the approved breakpoints:

- Compact: below 600 px.
- Medium: 600–839 px.
- Expanded: 840 px and above.

At minimum, test:

| Target | Example viewport |
|---|---|
| Compact phone | 360 × 800 |
| Standard phone | 390 × 844 |
| Large phone | 430 × 932 |
| Tablet | 768 × 1024 |
| Desktop | 1280 × 800 |
| Wide desktop | 1440 × 900 |

These are test viewports, not new design breakpoints.

Verify:

- No horizontal overflow.
- No clipped content.
- No overlapping controls.
- Forms remain usable.
- Product grids adapt correctly.
- Navigation adapts appropriately.
- Dialogs and bottom sheets fit.
- Text scaling does not break layouts.
- Seller and Admin data density remains usable.
- Keyboard navigation and focus work on Web.

## 9.3 Role-Based UI

Test:

- Guest navigation.
- Buyer navigation.
- Seller navigation.
- Buyer/Seller switching.
- Admin desktop/web layout.
- Unavailable capability.
- Session expiration.
- Unauthorized deep link.

Hiding a button is not a security test. Verify backend denial independently.

## 9.4 Accessibility

Target WCAG 2.2 AA where applicable to supported Flutter platforms.

Check:

- Text contrast.
- UI boundary contrast.
- Semantic labels.
- Screen-reader navigation.
- Focus order.
- Keyboard interaction.
- Touch target size.
- Text scaling.
- Color-independent status communication.
- Reduced-motion behavior.
- Error identification and form guidance.

Important palette rule:

Do not use white text on the Accent Amber token where contrast is insufficient. Use the approved dark text combination.

Run automated accessibility checks where available and manually inspect important journeys.

Do not claim full WCAG compliance based only on automated scans.

---

# 10. PERFORMANCE AND RELIABILITY TESTING

## 10.1 Performance Method

Measure before optimizing.

Use:

- Flutter DevTools.
- Flutter integration performance timelines.
- Android profiling tools.
- Chrome DevTools for Web.
- Supabase query inspection and `EXPLAIN (ANALYZE, BUFFERS)` in a safe environment.
- Network timing and payload measurements.
- Memory and image-cache inspection.

Do not use competitor app measurements as Lokara performance targets.

## 10.2 Core Measurements

Measure:

- Cold startup.
- Warm startup.
- Time to usable Home screen.
- Search response time.
- Product Detail loading.
- Image loading.
- Cart update.
- Checkout validation.
- Order creation.
- Payment session creation.
- Order history loading.
- Scroll smoothness.
- Memory use.
- Database query latency.
- Edge Function latency.
- Network payload size.

Define baseline, test environment, sample count, median, and p95 where meaningful.

Do not report one successful run as a stable performance result.

## 10.3 Performance Targets

Use Phase 01 NFR values as the authoritative targets.

Where Phase 01 has no numeric target:

1. Measure the current baseline.
2. Identify the affected user journey.
3. Propose a target with a clear rationale.
4. Record the target in the quality report.
5. Obtain approval when it changes an agreed NFR.

Do not invent arbitrary performance SLAs inside implementation code.

## 10.4 Flutter Optimization

Check:

- Unnecessary widget rebuilds.
- Large synchronous operations.
- Excessive provider invalidation.
- Large image decoding.
- Unbounded lists.
- N+1 queries.
- Duplicate requests.
- Memory leaks.
- Unnecessary animation work.
- Main-thread blocking.

Use lazy lists, pagination, image resizing/caching, and efficient state ownership.

Do not introduce complex caching or architectural changes without profiling evidence.

## 10.5 Database and API Performance

Check:

- Slow queries.
- Missing indexes.
- Unused/duplicate indexes.
- Foreign-key index coverage.
- N+1 access patterns.
- Unbounded queries.
- Large response payloads.
- Repeated Edge Function calls.
- Inefficient RLS predicates.
- Connection and timeout behavior.

Use query plans and representative data volumes.

Do not add indexes blindly; evaluate write overhead and actual query plans.

## 10.6 Reliability and Recovery

Test:

- Supabase temporary outage.
- Edge Function timeout.
- Provider outage.
- Expired authentication.
- Interrupted upload.
- Interrupted synchronization.
- Duplicate notification.
- App termination during a workflow.
- App restart after uncertain transaction result.

Verify that the application can recover without duplicate financial or inventory mutations.

---

# 11. SECURITY VALIDATION

## 11.1 Security Baseline

Use OWASP MASVS and relevant MASTG testing guidance as a security reference for the mobile client.

Cover:

- Authentication.
- Authorization.
- Secure local storage.
- Cryptography.
- Network communication.
- Platform interaction.
- Code quality.
- Privacy.
- Reverse-engineering and tampering resilience where appropriate.

MASVS is a verification standard, not a claim of official certification.

## 11.2 Authentication and Session Security

Verify:

- Session expiry.
- Token refresh.
- Logout invalidation behavior.
- Unauthorized deep links.
- Account switching.
- Buyer/Seller capability boundaries.
- Admin authorization.
- Sensitive data visibility.
- OAuth redirect validation.

Do not store access tokens in plain-text files or log them.

Use the supported secure storage mechanism for sensitive client-side session material.

## 11.3 Authorization and Privilege Escalation

Attempt:

- User changes their own role.
- Buyer calls Seller mutation.
- Seller changes Store ownership.
- Seller accesses another Store.
- Buyer reads another Buyer's Order.
- Client changes Order total.
- Client changes Payment status.
- Client changes inventory balance directly.
- Non-Admin calls Admin operation.
- Anonymous user accesses private data.

Every unauthorized attempt must be rejected by the backend.

## 11.4 API and Input Security

Test:

- Invalid UUIDs and identifiers.
- Oversized payloads.
- Missing fields.
- Unexpected enum values.
- Negative quantities.
- Invalid monetary values.
- Unauthorized resource IDs.
- Duplicate idempotency keys.
- SQL injection attempts through user input.
- Unsafe file names and MIME types.
- Excessive request frequency.

Use parameterized queries and server-side validation.

Never build SQL from untrusted string concatenation.

## 11.5 Storage and Privacy

Verify:

- Private bucket access.
- Object ownership.
- Signed URL expiry.
- File upload validation.
- No cross-user access.
- No exposure of seller verification documents.
- Safe removal/retention behavior.
- No unnecessary personal information in logs.

## 11.6 Secret and Dependency Audit

Before release:

- Scan repository for credentials and secrets.
- Inspect `.env` and generated build configuration.
- Verify `.gitignore`.
- Review dependency vulnerabilities.
- Review outdated packages.
- Check Android permissions.
- Inspect native libraries.
- Verify TLS/network behavior.
- Review logging and crash reports.

Never print actual secret values in CI logs or completion reports.

## 11.7 Android Native Compatibility

REA identified native-library and 16 KB page-size alignment concerns in the reference APKs. This is a compatibility lesson, not proof that Lokara has the same defect.

For every release candidate:

- Inspect all packaged `.so` libraries.
- Verify 16 KB page-size compatibility using current Android tooling.
- Check ABI coverage.
- Check native plugin compatibility.
- Check Android manifest and permission declarations.
- Test on a supported Android version/device.
- Preserve the native compatibility report.

Do not infer compatibility from the NDK version alone.

If a dependency fails alignment, upgrade or replace the dependency and re-test the packaged artifact.

---

# 12. SHOPEE AND TOKOPEDIA RESEARCH-BASED TEST SCENARIOS

## 12.1 Research Evidence Limitations

The REA archive contains:

- Static APK and manifest analysis.
- Component and namespace inventories.
- Class and endpoint string inventories.
- Partial model/field recovery.
- Limited runtime observations.
- Comparative workflow analysis.
- Evidence ledger and final review.

It does not provide complete runtime proof of all competitor workflows.

Known limitations:

- Shopee Buyer UI could not be fully rendered on the tested emulator due to a missing Hermes-related library.
- Tokopedia Buyer experienced a translator/runtime failure after partial navigation observation.
- Seller workflows were primarily reconstructed from static evidence.
- Shopee Seller and Tokopedia/TikTok Shop Seller Center must not be conflated.
- Some Tokopedia dynamic-feature modules were only partially installed during runtime testing.
- Shopee wishlist naming remains unknown in the static class inventory.
- Exact private endpoint behavior and payload semantics were not fully verified.

Therefore, use REA as scenario-design evidence, not as a source of expected Lokara implementation details.

## 12.2 Buyer Scenario Coverage

Use the following reference patterns to design independent Lokara tests:

| Research pattern | Lokara quality scenario |
|---|---|
| Home/discovery | Catalog visibility and loading |
| Search | Query, filters, pagination, stale results |
| Product detail | Correct Product and Variant information |
| Variant selection | Price and stock consistency |
| Wishlist | Ownership, uniqueness, and removal |
| Cart | Quantity and Store constraints |
| Address | Ownership and validation |
| Checkout | Server-side price, stock, address, and shipping validation |
| Payment | Pending/success/failure and verified notification |
| Order history | Correct Buyer ownership and canonical statuses |
| Returns | Eligibility, evidence, decision, and refund integrity |
| Reviews | Verified purchase and uniqueness |

Do not copy competitor state names or internal API contracts.

## 12.3 Seller Scenario Coverage

Use the Shopee Seller and Tokopedia/TikTok Shop Seller Center research to derive independent scenarios:

- Seller onboarding and account capability.
- Store profile and verification.
- Product creation and editing.
- Product images and media.
- Variant and SKU management.
- Price and stock editing.
- Product activation/deactivation.
- Order queue and detail.
- Fulfillment and shipping.
- Return/refund review.
- Seller notifications.
- Store performance summary.

For Lokara, keep only the approved MVP subset.

Do not test or implement competitor-only promotions, affiliate systems, missions, live commerce, digital recharge, or staff/sub-account management unless explicitly promoted into Lokara scope.

## 12.4 Architecture Research Rules

Static REA findings may guide test hypotheses about:

- Native and hybrid surfaces.
- Deep links.
- Dynamic feature delivery.
- Native libraries.
- Authentication integration.
- Payment boundaries.
- Product and order data structures.

They must not be used to:

- Copy private APIs.
- Reuse competitor credentials.
- Reproduce proprietary backend payloads.
- Claim complete runtime behavior.
- Infer absence of a feature from missing class-name matches.
- Treat class counts as performance measurements.

Record the evidence class for every research-derived test hypothesis.

---

# 13. BUILD, PLATFORM, AND DEVICE COMPATIBILITY

## 13.1 Static Analysis and Formatting

Run before committing or preparing a release:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Fix new analyzer warnings and errors. Do not suppress warnings globally to create a clean report.

Run targeted tests during development and the complete test suite before release.

## 13.2 Android Build Verification

Verify:

- Debug build.
- Profile build where performance testing is needed.
- Release APK.
- Release App Bundle.
- Correct application ID.
- Version name and version code.
- Signing configuration.
- Manifest and permissions.
- Native library compatibility.
- Startup and navigation.
- Authentication redirect.
- Image picker/camera permissions where applicable.
- Payment return/deep-link behavior.

Example commands:

```bash
flutter build apk --release
flutter build appbundle --release
```

Use the actual approved flavor and environment configuration.

Never place signing passwords or private signing keys in Git.

## 13.3 Chrome / Flutter Web

Chrome is the primary browser verification path for this project.

Test:

- Initial load.
- Authentication and OAuth callback.
- Route refresh and deep links.
- Responsive layouts.
- Keyboard navigation.
- Network failures.
- Browser console.
- Failed requests.
- Storage behavior.
- Web-specific database initialization.
- Browser restart/session restoration.

Use Chrome DevTools for console, network, performance, and responsive inspection.

## 13.4 iOS Limitation

The current development environment does not provide macOS/Xcode.

Therefore:

- Do not claim iOS build or runtime verification.
- Mark iOS-only checks as `BLOCKED` or `NOT_TESTED`.
- Do not fabricate simulator results.
- Keep platform-specific implementation compatible where possible.
- Revisit iOS validation only when an authorized macOS/Xcode environment becomes available.

## 13.5 Device Matrix

At minimum, validate:

- Android emulator.
- One representative physical Android device when available.
- Chrome desktop.
- Chrome responsive/mobile viewport.
- Tablet-sized viewport.

Test realistic network conditions where possible.

---

# 14. CI, AUTOMATION, AND REGRESSION

## 14.1 CI Pipeline

Use GitHub Actions or the approved CI platform.

Recommended stages:

1. Dependency resolution.
2. Formatting check.
3. Static analysis.
4. Unit tests.
5. Widget tests.
6. Repository/service tests.
7. Database tests where the environment supports them.
8. Build verification.
9. Security/dependency scanning.
10. Artifact upload and test reports.

Keep CI deterministic and avoid production credentials.

## 14.2 Suggested Workflow

Example command sequence:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --coverage
flutter build apk --release
```

Run database tests in a separate job with an isolated Supabase environment.

Do not use production service-role credentials in ordinary CI.

## 14.3 Test Data Management

Use deterministic fixtures:

- Unique test identifiers.
- Isolated Buyer/Seller accounts.
- Controlled Product and Variant records.
- Known inventory values.
- Fixed clock for time-sensitive rules.
- Predictable provider responses.
- Cleanup after each test suite.

Do not let tests depend on execution order.

Avoid shared test records that cause race conditions.

## 14.4 Regression Testing

When a defect is fixed:

1. Add a reproducible test.
2. Confirm the test fails before the fix when practical.
3. Apply the smallest correction.
4. Re-run the focused test.
5. Re-run related regression tests.
6. Run the full suite before release.
7. Record the defect and verification evidence.

Do not delete or weaken a test simply because the implementation currently fails it.

---

# 15. PERFORMANCE, SECURITY, AND RELEASE OBSERVABILITY

## 15.1 Operational Logging

Use structured logs with:

- Timestamp.
- Feature/workflow.
- Correlation ID.
- Safe resource identifier.
- Error category.
- Operation result.
- Retry count where relevant.

Never log:

- Passwords.
- Access/refresh tokens.
- Supabase secret/service-role keys.
- Midtrans Server Key or Signature Key.
- Full payment credentials.
- Private verification documents.
- Unnecessary personal data.

## 15.2 Error Monitoring

Capture:

- Unhandled Flutter exceptions.
- Edge Function errors.
- Failed payment initiation.
- Webhook verification failures.
- Database transaction failures.
- Storage upload failures.
- Synchronization errors.

Use a privacy-conscious monitoring configuration.

Do not send sensitive payloads to third-party monitoring systems.

## 15.3 Backup and Recovery

Before a release or risky database change:

- Confirm backup availability.
- Record the current schema/migration state.
- Record relevant Edge Function versions.
- Document recovery steps.
- Identify data migration risks.
- Define rollback or forward-fix strategy.

Test recovery procedures in a non-production environment.

Do not assume that a database backup automatically restores external payment-provider state or uploaded files.

---

# 16. RELEASE MANAGEMENT

## 16.1 Environment Separation

Use explicit environment configuration:

- Development.
- Staging/test.
- Production.

Each environment must have the correct:

- Supabase URL.
- Publishable key.
- OAuth redirect configuration.
- Edge Function endpoints.
- Storage configuration.
- Payment provider environment.
- Logging configuration.

Do not mix Sandbox and production payment credentials.

Do not point a release build at an unintended development project.

## 16.2 Release Checklist

### Application

- [ ] Correct application ID.
- [ ] Version name and version code updated.
- [ ] Release build generated successfully.
- [ ] Release signing configuration verified.
- [ ] No debug-only functionality exposed.
- [ ] No test credentials or hardcoded data.
- [ ] No exposed secrets.
- [ ] Android permissions reviewed.
- [ ] Native library compatibility verified.
- [ ] Startup and navigation verified.

### Backend

- [ ] Migration state reconciled.
- [ ] Schema and constraints verified.
- [ ] RLS and GRANT tests pass.
- [ ] Trusted function privileges verified.
- [ ] Edge Function versions recorded.
- [ ] Storage policies verified.
- [ ] OAuth callback configuration verified.
- [ ] Midtrans environment and webhook verified.
- [ ] Backup/recovery plan available.

### Product Quality

- [ ] Critical Buyer journey passes.
- [ ] Critical Seller journey passes.
- [ ] Admin authorization passes.
- [ ] Payment and Order integrity passes.
- [ ] Inventory concurrency tests pass.
- [ ] Return/refund simulation passes.
- [ ] Responsive layouts pass.
- [ ] Accessibility checks completed.
- [ ] Performance results recorded.
- [ ] Known limitations documented.

### Documentation

- [ ] `PROGRESS_TRACKER.md` updated.
- [ ] `PROJECT_GUIDANCE.md` updated where persistent decisions/issues changed.
- [ ] Test report saved.
- [ ] Release notes prepared.
- [ ] Known issues recorded.
- [ ] Release artifact checksum recorded.

## 16.3 Release Gates

| Gate | Requirement |
|---|---|
| G0 — Specification | Requirements, contracts, and unresolved issues identified |
| G1 — Build | Formatting, analysis, tests, and release build pass |
| G2 — Backend | Migration, database, grants, RLS, and trusted functions verified |
| G3 — Integration | Auth, Storage, payment, and application workflows verified |
| G4 — Security | Critical authorization, secrets, and transaction checks pass |
| G5 — UX/Performance | Responsive, accessibility, and performance validation completed |
| G6 — Release Candidate | Critical journeys pass; no unresolved critical/high defects |
| G7 — Release Approval | Owner approval and release evidence recorded |

A gate cannot pass because its checklist was filled in. It passes only when evidence exists.

## 16.4 Defect Severity

| Severity | Meaning | Release impact |
|---|---|---|
| Critical | Data exposure, privilege escalation, incorrect payment, financial/data corruption | Release blocked |
| High | Core Buyer/Seller journey unusable, overselling, duplicate transactions, major authorization defect | Release blocked |
| Medium | Important feature degraded with safe workaround | Conditional approval only |
| Low | Minor visual or non-critical behavior issue | May be deferred with documentation |

Do not release with unresolved Critical or High defects.

## 16.5 Rollback and Recovery

For every release:

1. Record the current application version.
2. Record the deployed migration state.
3. Record Edge Function versions.
4. Record environment configuration identifiers without secret values.
5. Preserve the release artifact.
6. Define application rollback.
7. Define database forward-fix or recovery strategy.
8. Define how payment/webhook processing remains consistent during rollback.
9. Verify the recovery procedure in a safe environment.

Database migrations are not always safely reversible. Prefer forward corrective migrations when data loss or state corruption is possible.

---

# 17. CURRENT PROJECT BASELINE AND KNOWN VERIFICATION GAPS

This section records the project snapshot found in `CONTEXT & SUPABASE V2.zip` and its 18 December 2026 tracker. It is a historical baseline, not proof of the current live state. Recheck before changing status.

## 17.1 Recorded Baseline

The archive records:

- Supabase project `xjdninjkieutaqjswfdw`.
- 41 application tables with RLS enabled.
- 11 trusted database functions.
- Two active Edge Functions: `initiate-payment` and `midtrans-webhook`.
- Four Storage buckets and five Storage object policies.
- Flutter foundation, Cart, Checkout, Orders, Account, Seller slices, and Buyer navigation shell.
- Drift/SQLite local persistence was reported as implemented in the latest tracker snapshot.
- `flutter analyze` reported no issues at the recorded checkpoint.
- `flutter test` reported 21/21 passing in the 18 December tracker.
- Local Supabase validation was blocked because Docker was unavailable.
- Remote migration history had not yet been reconciled through the CLI.
- Explore and Product Detail were added after an earlier analyzer run and required re-analysis.
- Google OAuth and Midtrans configuration were reported as configured, but full E2E behavior still requires evidence.

Do not assume the 21 tests or analyzer result cover code added after that checkpoint.

## 17.2 Required Reverification

| Area | Required action | Initial status |
|---|---|---|
| Flutter analysis | Re-run on current source | NOT_RETESTED |
| Flutter tests | Re-run full suite and inspect coverage | NOT_RETESTED |
| Explore/Product Detail | Widget and integration regression | NOT_RETESTED |
| Supabase migrations | Reconcile local and remote history | BLOCKED / REQUIRES VERIFICATION |
| Local DB tests | Run with Docker or isolated supported environment | BLOCKED at recorded checkpoint |
| RLS | Verify actual grants and policies with multiple accounts | REQUIRES VERIFICATION |
| Google OAuth | Complete browser callback and session E2E | NOT_VERIFIED |
| Midtrans | Verify Snap creation, signature, webhook, and state transitions | NOT_VERIFIED |
| Storage | Verify all ownership and private access cases | REQUIRES VERIFICATION |
| Drift | Verify schema migration, persistence, and sync behavior | REQUIRES VERIFICATION |
| Android native | Verify packaged libraries and 16 KB compatibility | NOT_VERIFIED |
| iOS | Requires macOS/Xcode | BLOCKED |

## 17.3 Specific Risks

Recheck these before declaring release readiness:

1. Migration files may have been applied out-of-band. Do not assume CLI migration history matches the live schema.
2. Database tests were not run locally when Docker was unavailable.
3. Successful remote SQL execution does not replace repeatable migration testing.
4. OAuth dashboard configuration does not prove browser callback/session behavior.
5. Midtrans secrets and Notification URL configuration do not prove webhook signature validation or atomic processing.
6. Storage bucket existence does not prove correct object ownership policies.
7. RLS must be tested using ordinary authenticated Buyer and Seller accounts.
8. Order creation, reservation, cancellation, and release must be verified together.
9. Payment and Order state transitions must be checked for delayed and duplicate notifications.
10. The actual current source may be newer than the archived Flutter analyzer/test results.

Do not change a status to `PASS` without new evidence.

---

# 18. PHASE 06 EXIT CRITERIA

Phase 06 is complete only when:

1. Critical Phase 01 requirements and acceptance criteria have test coverage.
2. Phase 02 invariants have explicit verification coverage.
3. Critical Buyer, Seller, and Admin journeys pass.
4. Database schema and migration state are verified.
5. RLS and GRANT behavior is tested with multiple authenticated roles.
6. Privileged database functions are security-tested.
7. Checkout, inventory, and payment concurrency tests pass.
8. Idempotency and retry behavior are verified.
9. Midtrans Sandbox integration is verified end-to-end.
10. Google OAuth is verified end-to-end.
11. Storage ownership and private access are verified.
12. Drift persistence and synchronization are verified where implemented.
13. Responsive and accessibility checks are completed.
14. Performance results are measured and compared with approved NFRs.
15. Android release build and native compatibility checks pass.
16. iOS limitations are accurately recorded.
17. No unresolved Critical or High release-blocking defects remain.
18. Release and recovery documentation exists.
19. `PROJECT_GUIDANCE.md` and `PROGRESS_TRACKER.md` reflect actual results.
20. Owner release approval is recorded.

A Phase 06 `PASS` means the defined release scope has been verified. It does not automatically imply legal, regulatory, or independent security certification.

---

# 19. AI AGENT EXECUTION RULES

For each meaningful QA or release task:

1. Read the relevant Phase 01–05 sections.
2. Inspect the current implementation and backend state.
3. Identify the exact requirement and expected behavior.
4. Create or update a reproducible test case.
5. Prepare isolated test data.
6. Execute the test using the correct role and environment.
7. Preserve output and evidence.
8. Classify the result honestly.
9. Fix defects only within authorized scope.
10. Re-run focused and regression tests.
11. Update relevant documentation.
12. Report remaining risks and the next action.

Do not:

- Rewrite approved Phase 01 or Phase 02 decisions to make tests pass.
- Assume Phase 03/04 contracts are verified.
- Test only happy paths.
- Use service-role credentials to prove ordinary-user security.
- Disable RLS to bypass test failures.
- Use real customer data in test environments.
- expose credentials in test reports.
- Claim Midtrans success from a client redirect.
- Claim OAuth success from dashboard settings alone.
- Claim performance targets without measurements.
- Claim iOS validation without an actual supported environment.
- Mark a release gate as passed without evidence.

## 19.1 Required Test Report

Use this format:

```text
QUALITY TASK:
TEST RUN ID:
DATE:
ENVIRONMENT:
APPLICATION VERSION:
BACKEND VERSION / MIGRATION STATE:

SCOPE:
- Feature IDs:
- Requirement IDs:
- Domain invariants:
- Test cases:

EXECUTION:
- Commands:
- Test accounts/roles:
- Test data:
- Environment details:

RESULTS:
- PASS:
- FAIL:
- BLOCKED:
- NOT_TESTED:
- NOT_APPLICABLE:

SECURITY:
- Authentication:
- Authorization/RLS:
- GRANTS:
- Storage:
- Secrets:
- Privileged functions:

INTEGRATION:
- Supabase:
- Edge Functions:
- Google OAuth:
- Midtrans:
- Drift/synchronization:

PERFORMANCE:
- Measurements:
- Baseline:
- Target:
- Result:

DEFECTS:
- Severity:
- Reproduction:
- Evidence:
- Resolution:

RELEASE GATES:
- G0:
- G1:
- G2:
- G3:
- G4:
- G5:
- G6:
- G7:

DOCUMENTATION UPDATED:
- PROGRESS_TRACKER.md:
- PROJECT_GUIDANCE.md:
- Test report:

REMAINING RISKS:
NEXT ACTION:
```

## 19.2 Progress Documentation

After every meaningful quality milestone:

- Update `context/PROGRESS_TRACKER.md`.
- Update `context/PROJECT_GUIDANCE.md` only when a persistent issue, decision, or engineering rule changes.
- Preserve historical records.
- Record exact commands and test results.
- Record environment limitations.
- Do not report planned tests as completed tests.

---

# 20. FINAL QUALITY PRINCIPLES

1. Requirements define what must work.
2. Domain invariants define what must never become invalid.
3. Backend authorization defines who may perform an operation.
4. UI specifications define how users interact with the system.
5. Phase 05 defines how features are implemented.
6. Phase 06 proves that the integrated application behaves correctly and can be released safely.
7. Competitor REA informs test scenarios but does not replace Lokara requirements.
8. Static evidence must never be reported as runtime verification.
9. Critical transactions require atomicity, idempotency, and concurrency testing.
10. Every release decision must be supported by reproducible evidence.

**The objective is not to maximize the number of passing tests. It is to prove that Lokara is secure, correct, reliable, responsive, maintainable, and safe to release within its approved MVP scope.**