# Phase 01 — Foundation Requirements Analysis

## 1. Purpose

This directory stores all analytical outputs produced from:

`context/specs-feature/01_FOUNDATION_REQUIREMENTS.md`

The objective is to analyze and validate Lokara's product foundation before proceeding to domain data modeling.

The analysis must establish a consistent understanding of the product scope, user roles, functional requirements, business workflows, business rules, priorities, and acceptance criteria.

## 2. Analysis Scope

The agent must analyze:

1. Product vision and objectives.
2. Stakeholders and user roles.
3. Buyer, Seller, and Admin responsibilities.
4. Functional requirements.
5. Feature catalog and dependencies.
6. Feature priorities and MVP boundaries.
7. User journeys and business workflows.
8. Business rules.
9. Non-functional requirements.
10. Acceptance criteria.
11. Requirement traceability.
12. Open questions, assumptions, and product decisions.

## 3. Required Deliverables

| File | Responsibility |
|---|---|
| `01_REQUIREMENTS_ANALYSIS.md` | Consolidated product requirements analysis |
| `02_STAKEHOLDER_AND_ROLE_ANALYSIS.md` | Stakeholder, role, and permission requirements |
| `03_FEATURE_CATALOG.md` | Comprehensive feature inventory |
| `04_FEATURE_PRIORITY_MATRIX.md` | Feature priority, dependencies, and proposed MVP boundaries |
| `05_USER_JOURNEYS.md` | User journeys and business workflows |
| `06_BUSINESS_RULES_CATALOG.md` | Business rules and operational constraints |
| `07_NON_FUNCTIONAL_REQUIREMENTS.md` | Quality attributes and non-functional requirements |
| `08_ACCEPTANCE_CRITERIA.md` | Testable acceptance criteria |
| `09_REQUIREMENT_TRACEABILITY_MATRIX.md` | Requirement-to-feature-to-evidence mapping |
| `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md` | Unresolved questions and assumptions |
| `11_PRODUCT_DECISION_REGISTER.md` | Product decision records |
| `12_VALIDATION_REPORT.md` | Phase validation and readiness assessment |

## 4. Analysis Requirements

### 4.1 Requirement Identification

Assign a unique identifier to each requirement.

Suggested formats:

- `FR-001`: Functional requirement.
- `NFR-001`: Non-functional requirement.
- `BR-001`: Business rule.
- `AC-001`: Acceptance criterion.
- `ROLE-001`: Role requirement.

Requirements must be clear, unambiguous, and testable where possible.

### 4.2 Role Analysis

Analyze Buyer, Seller, and Admin separately.

Do not assume that hiding a frontend screen is sufficient to enforce authorization.

Identify the required backend authorization boundaries and role-specific workflows without prematurely designing database policies.

### 4.3 Feature Analysis

For every meaningful feature, document:

- Feature ID.
- Name and description.
- Primary actor.
- User goal.
- Preconditions.
- Main workflow.
- Alternative and failure scenarios.
- Business rules.
- Dependencies.
- Priority.
- Acceptance criteria.
- Open questions.

### 4.4 Prioritization

Distinguish confirmed MVP requirements from proposed priorities.

Do not automatically adopt every Shopee or Tokopedia feature.

Evaluate competitor research using ADOPT, ADAPT, EXCLUDE, DEFER, or INVESTIGATE.

### 4.5 User Journey Analysis

Document the main and alternative paths for important user workflows.

Include error conditions, cancellation scenarios, authorization boundaries, and state-dependent behavior.

### 4.6 Non-Functional Requirements

Consider:

- Performance.
- Security and privacy.
- Reliability.
- Maintainability.
- Scalability.
- Accessibility.
- Responsive behavior.
- Offline and synchronization requirements.
- Data consistency.
- Observability.

Requirements must align with the existing Lokara architecture and approved project decisions.

## 5. Required Analysis Quality

- Avoid duplicated requirements.
- Identify conflicting requirements.
- Distinguish requirements from implementation suggestions.
- Avoid making unapproved payment, courier, or delivery integration decisions.
- Identify dependencies between Buyer, Seller, and Admin workflows.
- Make requirements traceable.
- Record uncertainties instead of guessing.
- Preserve relevant existing project decisions.

## 6. Validation Gate

Before Phase 01 is considered complete, verify:

- Product scope is sufficiently defined.
- All relevant user roles are covered.
- Core feature catalog is complete.
- Important user journeys are documented.
- Business rules are identified.
- Non-functional requirements are addressed.
- Acceptance criteria are testable.
- Feature priorities and dependencies are documented.
- Unresolved decisions are recorded.
- Requirement traceability is established.
- No critical contradictions remain unresolved.

## 7. Phase 01 Completion

Complete `12_VALIDATION_REPORT.md` with:

- Deliverable completion status.
- Requirement coverage.
- Identified inconsistencies.
- Critical open questions.
- Validation results.
- Recommended changes, if necessary.
- Readiness recommendation for Phase 02.

Do not start Phase 02 automatically. Wait for the required review and approval.

## 8. Output Rules

All meaningful analysis results must be saved in the designated files in this directory.

Do not keep the results exclusively in chat.

Do not overwrite the master specification or modify the Flutter codebase or Supabase resources during this phase.
