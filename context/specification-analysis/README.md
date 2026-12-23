
# SPECIFICATION ANALYSIS WORKSPACE

**Project:** Lokara  
**Workspace:** `context/specification-analysis/`  
**Scope:** Phase 01 — Foundation Requirements and Phase 02 — Domain Data Model  
**Audience:** AI Coding Agents, Development Agents, and Project Owner  
**Status:** ACTIVE

---

## 1. Purpose

This workspace contains the structured analysis, supporting documentation, and validation outputs for Lokara's first two specification phases.

Its purpose is to:

- Break down and analyze the approved project requirements.
- Identify stakeholders, roles, features, and business rules.
- Define and validate the domain model.
- Maintain traceability between requirements and domain concepts.
- Record decisions, assumptions, conflicts, and unresolved questions.
- Verify that the analysis is complete and consistent before downstream specification work.

**This workspace is for analysis and validation, not application implementation.**

---

## 2. Workspace Scope

Only the following phases belong in this directory:

| Phase | Name | Purpose |
|---|---|---|
| Phase 01 | Foundation Requirements | Analyze product scope, requirements, roles, features, workflows, business rules, and NFRs. |
| Phase 02 | Domain Data Model | Analyze domain boundaries, aggregates, entities, relationships, lifecycles, and invariants. |

Do not create Phase 03–06 analysis folders or implementation outputs here.

Downstream technical specifications remain in `context/specs-feature/`.

---

## 3. Source-of-Truth Hierarchy

Use the following order when analyzing project information:

1. Latest explicit Project Owner instructions and decisions.
2. Approved product requirements and decision records.
3. Master specifications in `context/specs-feature/`.
4. `PROJECT_GUIDANCE.md` and other authoritative project context.
5. Verified current implementation behavior, when relevant.
6. Structured analysis documents in this workspace.
7. Curated REA research and supporting evidence.
8. Agent assumptions and recommendations.

### Important Rules

- Never silently override an explicit Project Owner decision.
- Never treat competitor behavior as an automatic Lokara requirement.
- Never present an assumption or inference as a verified fact.
- When sources conflict, record the conflict, its impact, and its resolution status.
- Approved decisions must not be reopened without new evidence or explicit owner direction.
- If a newer explicit decision supersedes an older document, update the affected analysis and decision records.

---

## 4. Master Specifications

The authoritative master specifications are stored in:

`context/specs-feature/`

| File | Responsibility |
|---|---|
| `01_FOUNDATION_REQUIREMENTS.md` | Product foundation, scope, roles, features, and business requirements. |
| `02_DOMAIN_DATA_MODEL.md` | Domain boundaries, entities, relationships, lifecycles, and invariants. |
| `03_DATABASE_BACKEND.md` | Database schema, PostgreSQL, Supabase, RLS, migrations, and backend contracts. |
| `04_UI_UX_DESIGN_SYSTEM.md` | UI/UX, navigation, design system, screens, and responsive behavior. |
| `05_FEATURE_IMPLEMENTATION.md` | Feature workflows and implementation requirements. |
| `06_QUALITY_INTEGRATION_RELEASE.md` | Testing, integration, security validation, and release requirements. |

Master specifications remain authoritative.

Analysis documents may clarify, organize, validate, and trace their contents. They must not silently redefine approved requirements.

Do not replace a master specification with an analysis summary.

---

## 5. Directory Structure

```text
context/
├── specs-feature/
│   ├── 01_FOUNDATION_REQUIREMENTS.md
│   ├── 02_DOMAIN_DATA_MODEL.md
│   ├── 03_DATABASE_BACKEND.md
│   ├── 04_UI_UX_DESIGN_SYSTEM.md
│   ├── 05_FEATURE_IMPLEMENTATION.md
│   └── 06_QUALITY_INTEGRATION_RELEASE.md
│
└── specification-analysis/
    ├── README.md
    │
    ├── phase-01-foundation/
    │   ├── README.md
    │   ├── 01_REQUIREMENTS_ANALYSIS.md
    │   ├── 02_STAKEHOLDER_AND_ROLE_ANALYSIS.md
    │   ├── 03_FEATURE_CATALOG.md
    │   ├── 04_FEATURE_PRIORITY_MATRIX.md
    │   ├── 05_USER_JOURNEYS.md
    │   ├── 06_BUSINESS_RULES_CATALOG.md
    │   ├── 07_NON_FUNCTIONAL_REQUIREMENTS.md
    │   ├── 08_ACCEPTANCE_CRITERIA.md
    │   ├── 09_REQUIREMENT_TRACEABILITY_MATRIX.md
    │   ├── 10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md
    │   ├── 11_PRODUCT_DECISION_REGISTER.md
    │   └── 12_VALIDATION_REPORT.md
    │
    └── phase-02-domain/
        ├── README.md
        ├── 01_DOMAIN_OVERVIEW.md
        ├── 02_DOMAIN_BOUNDARY_AND_AGGREGATES.md
        ├── 03_ENTITY_CATALOG.md
        ├── 04_DATA_DICTIONARY.md
        ├── 05_ENTITY_RELATIONSHIP_MATRIX.md
        ├── 06_DOMAIN_LIFECYCLES.md
        ├── 07_DOMAIN_INVARIANTS_AND_CONSTRAINTS.md
        ├── 08_DOMAIN_DECISION_REGISTER.md
        ├── 09_REQUIREMENT_TO_DOMAIN_TRACEABILITY.md
        ├── 10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md
        ├── 11_VALIDATION_REPORT.md
        └── diagrams/
            ├── 01_DOMAIN_CONTEXT_MAP.mmd
            ├── 02_DOMAIN_ENTITY_RELATIONSHIP.mmd
            ├── 03_PRODUCT_INVENTORY_MODEL.mmd
            ├── 04_ORDER_LIFECYCLE.mmd
            ├── 05_PAYMENT_LIFECYCLE.mmd
            └── 06_FULFILLMENT_RETURN_REFUND_LIFECYCLE.mmd
```

Do not create duplicate documents or alternative directory structures without a clear requirement.

---

## 6. Phase 01 — Foundation Requirements

**Master Specification:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md`

**Output Directory:** `phase-01-foundation/`

Phase 01 analyzes the product foundation and establishes the requirements baseline.

### Required Deliverables

| File | Purpose |
|---|---|
| `01_REQUIREMENTS_ANALYSIS.md` | Product scope, objectives, functional requirements, and requirement interpretation. |
| `02_STAKEHOLDER_AND_ROLE_ANALYSIS.md` | Stakeholders, Guest/Buyer/Seller/Admin responsibilities, and access boundaries. |
| `03_FEATURE_CATALOG.md` | Feature inventory, identifiers, workflows, and scope. |
| `04_FEATURE_PRIORITY_MATRIX.md` | Priorities, MVP scope, dependencies, deferred and excluded features. |
| `05_USER_JOURNEYS.md` | Main workflows, alternate paths, and failure scenarios. |
| `06_BUSINESS_RULES_CATALOG.md` | Business rules, restrictions, conditions, and expected outcomes. |
| `07_NON_FUNCTIONAL_REQUIREMENTS.md` | Security, performance, reliability, usability, accessibility, and maintainability requirements. |
| `08_ACCEPTANCE_CRITERIA.md` | Testable acceptance criteria. |
| `09_REQUIREMENT_TRACEABILITY_MATRIX.md` | Requirement-to-feature-to-rule-to-evidence mapping. |
| `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md` | Open questions, assumptions, conflicts, and information gaps. |
| `11_PRODUCT_DECISION_REGISTER.md` | Decisions, rationale, alternatives, and approval status. |
| `12_VALIDATION_REPORT.md` | Completeness, consistency, traceability, and Phase 01 exit assessment. |

### Phase 01 Rules

- Analyze the complete master specification.
- Preserve all important product requirements and constraints.
- Use consistent feature and requirement identifiers.
- Separate approved requirements from assumptions and recommendations.
- Record unresolved decisions instead of inventing answers.
- Keep MVP, deferred, and excluded scope explicit.
- Complete traceability and validation before considering the analysis finished.

---

## 7. Phase 02 — Domain Data Model

**Master Specification:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md`

**Output Directory:** `phase-02-domain/`

Phase 02 translates validated Foundation Requirements into a consistent conceptual domain model.

### Required Deliverables

| File | Purpose |
|---|---|
| `01_DOMAIN_OVERVIEW.md` | Domain purpose, boundaries, subdomains, and core concepts. |
| `02_DOMAIN_BOUNDARY_AND_AGGREGATES.md` | Aggregate boundaries, ownership, consistency, and transaction responsibilities. |
| `03_ENTITY_CATALOG.md` | Domain entities and value objects with their responsibilities. |
| `04_DATA_DICTIONARY.md` | Field definitions, types, constraints, nullability, and semantics. |
| `05_ENTITY_RELATIONSHIP_MATRIX.md` | Relationships, cardinalities, ownership, and dependencies. |
| `06_DOMAIN_LIFECYCLES.md` | Entity and workflow states, transitions, alternate paths, and failures. |
| `07_DOMAIN_INVARIANTS_AND_CONSTRAINTS.md` | Business invariants and integrity requirements. |
| `08_DOMAIN_DECISION_REGISTER.md` | Domain decisions, alternatives, rationale, and approval status. |
| `09_REQUIREMENT_TO_DOMAIN_TRACEABILITY.md` | Mapping between Phase 01 requirements and domain concepts. |
| `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md` | Domain uncertainties, assumptions, and modeling risks. |
| `11_VALIDATION_REPORT.md` | Domain completeness, consistency, traceability, and Phase 02 exit assessment. |

### Required Diagrams

All six Mermaid diagrams must exist and remain consistent with the written domain documents:

1. `01_DOMAIN_CONTEXT_MAP.mmd`
2. `02_DOMAIN_ENTITY_RELATIONSHIP.mmd`
3. `03_PRODUCT_INVENTORY_MODEL.mmd`
4. `04_ORDER_LIFECYCLE.mmd`
5. `05_PAYMENT_LIFECYCLE.mmd`
6. `06_FULFILLMENT_RETURN_REFUND_LIFECYCLE.mmd`

### Phase 02 Rules

- Use validated Phase 01 requirements as the primary upstream input.
- Preserve approved product decisions and business meaning.
- Define clear ownership, relationships, aggregate boundaries, and invariants.
- Distinguish conceptual domain modeling from physical database design.
- Do not invent database implementation details that belong to Phase 03.
- If a domain issue reveals a requirement conflict, record it and trace it back to Phase 01.
- Do not silently change Phase 01 requirements.

---

## 8. Agent Execution Workflow

Every agent working in this workspace must follow this workflow:

1. Read this root README.
2. Read `PROJECT_GUIDANCE.md` and relevant root project context.
3. Read the applicable master specification completely.
4. Read the corresponding phase README.
5. Inspect all existing deliverables before editing.
6. Review related decisions, assumptions, and curated REA research.
7. Verify relevant implementation behavior when necessary.
8. Analyze the source material and identify gaps or conflicts.
9. Populate or update the designated analysis documents.
10. Maintain consistent identifiers, terminology, references, and diagrams.
11. Run the applicable validation checks.
12. Update the validation report with actual results.
13. Update `PROGRESS_TRACKER.md` and `PROJECT_GUIDANCE.md` when meaningful project status, decisions, or issues change.
14. Provide a concise completion report and identify remaining owner-side actions.

Do not create unnecessary duplicate files or rewrite unrelated documents.

---

## 9. Evidence and Decision Classification

Use consistent evidence classifications:

| Label | Meaning |
|---|---|
| VERIFIED | Supported by reliable evidence or successful validation. |
| OBSERVED | Directly observed, but not necessarily verified under all conditions. |
| INFERRED | Reasonable interpretation based on available evidence. |
| UNKNOWN | Insufficient evidence to establish the answer. |
| NOT_TESTED | Not yet tested or verified. |

Use these decision classifications when evaluating product or research patterns:

- ADOPT
- ADAPT
- EXCLUDE
- DEFER
- INVESTIGATE

Every important decision must include its rationale, source, impact, and approval status.

Never present inferred or unknown information as verified.

---

## 10. Decision and Approval Rules

Keep these states separate:

| State | Meaning |
|---|---|
| ANALYSIS_COMPLETE | Required analysis documents have been populated. |
| TECHNICAL_VALIDATION_COMPLETE | Required technical/documentation checks have passed. |
| PROPOSED | A decision has been recommended but not approved. |
| APPROVED | The decision has been approved by the authorized decision-maker. |
| OWNER_CONFIRMATION_REQUIRED | Formal owner-side confirmation is still required. |
| BLOCKED | Work cannot proceed because of an unresolved dependency or restriction. |

Important:

- Delegated decision approval must not be confused with formal Product Owner acceptance.
- Technical validation does not automatically authorize implementation.
- Do not reopen approved decisions without new evidence or explicit owner direction.
- Do not claim formal approval unless it is documented.
- Keep open questions visible until they are genuinely resolved or explicitly accepted.

---

## 11. Strict Scope and File Protection

This workspace authorizes analysis and documentation work for Phase 01 and Phase 02 only.

### Allowed

- Create and edit the designated Phase 01 and Phase 02 analysis documents.
- Update phase READMEs and validation reports.
- Create and update the six Phase 02 Mermaid diagrams.
- Inspect master specifications, project context, research references, and relevant source code.
- Update related progress and guidance records when necessary.

### Not Authorized by This Workspace

- Modify Flutter application source code.
- Install or change project dependencies.
- Modify Supabase configuration or database objects.
- Create or apply database migrations.
- Deploy or modify Edge Functions.
- Modify master specifications without explicit authorization.
- Begin Phase 03–06 implementation or create their analysis outputs here.

**Read-only inspection does not authorize modification.**

If an issue requires work outside this scope, document it and request the appropriate authorization.

---

## 12. Validation and Completion Rules

A phase is not complete merely because its files exist.

Validation must cover:

- Required deliverable completeness.
- Requirement and domain coverage.
- Identifier and terminology consistency.
- Cross-document references.
- Traceability.
- Decision and assumption status.
- Unresolved conflicts and dependencies.
- Mermaid diagram syntax and consistency, for Phase 02.
- Phase-specific exit criteria.

Use accurate statuses:

- NOT STARTED
- IN PROGRESS
- PARTIALLY COMPLETED
- BLOCKED
- NEEDS VERIFICATION
- ANALYSIS_COMPLETE
- TECHNICAL_VALIDATION_COMPLETE
- APPROVED
- NOT APPLICABLE

Never claim tests, builds, deployment, or verification succeeded without actual evidence.

---

## 13. Documentation Maintenance

Update only documents affected by new evidence, decisions, or validation results.

| Document | Responsibility |
|---|---|
| Root `README.md` | Workspace purpose, scope, structure, and shared agent rules. |
| Phase `README.md` | Detailed phase-specific instructions and deliverables. |
| Analysis documents | Actual findings, requirements, decisions, and traceability. |
| Validation report | Validation results, gaps, and exit assessment. |
| `PROJECT_GUIDANCE.md` | Persistent instructions, important issues, decisions, and restrictions. |
| `PROGRESS_TRACKER.md` | Actual progress, blockers, milestones, and next actions. |

Rules:

- Read before editing.
- Preserve valid existing content.
- Avoid duplicated instructions and conflicting sources.
- Use concise, clear English.
- Keep historical findings distinguishable from current status.
- Record meaningful changes.
- Do not claim files were modified unless they were actually saved.

---

## 14. Final Agent Principles

Every agent must:

1. Follow the latest explicit Project Owner instructions.
2. Treat master specifications as authoritative.
3. Work only within the authorized Phase 01–02 analysis scope.
4. Preserve approved product and domain decisions.
5. Maintain requirement and domain traceability.
6. Separate evidence, assumptions, recommendations, and decisions.
7. Record unresolved issues instead of inventing answers.
8. Keep all analysis documents and diagrams consistent.
9. Validate actual results before reporting completion.
10. Update relevant project tracking and guidance.
11. Avoid unnecessary rewrites, duplicate files, and repeated research.
12. Request authorization before performing work outside this workspace.

**Final principle: Produce accurate, traceable, consistent, and validated analysis. Do not confuse documentation completion, technical readiness, formal approval, and implementation authorization.**
