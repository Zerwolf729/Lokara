# Phase 02 — Domain Data Model Analysis

## 1. Purpose

This directory stores all analytical outputs produced from:

`context/specs-feature/02_DOMAIN_DATA_MODEL.md`

Phase 02 transforms the validated product requirements from Phase 01 into a coherent conceptual domain model.

The objective is to establish the domain entities, responsibilities, relationships, aggregate boundaries, lifecycle rules, and domain constraints required for subsequent database and backend design.

## 2. Prerequisites

Before starting:

1. Read the complete Phase 01 master specification.
2. Read the complete Phase 02 master specification.
3. Review the validated Phase 01 analysis outputs.
4. Review relevant existing architecture documentation.
5. Inspect existing domain-related code and data structures when available.
6. Review relevant REA research and product decisions.

Do not assume the domain model starts from an empty project.

## 3. Analysis Scope

Analyze:

1. Domain overview and subdomains.
2. Domain boundaries and responsibilities.
3. Aggregate roots and aggregate boundaries.
4. Domain entities.
5. Value objects.
6. Entity attributes and conceptual data types.
7. Entity relationships and cardinality.
8. Domain lifecycles and state transitions.
9. Domain invariants and business constraints.
10. Requirement-to-domain traceability.
11. Unresolved modeling decisions.
12. Conceptual domain diagrams.

## 4. Required Deliverables

| File | Responsibility |
|---|---|
| `01_DOMAIN_OVERVIEW.md` | Domain overview and subdomain responsibilities |
| `02_DOMAIN_BOUNDARY_AND_AGGREGATES.md` | Domain boundaries and aggregate design |
| `03_ENTITY_CATALOG.md` | Entity and value-object catalog |
| `04_DATA_DICTIONARY.md` | Conceptual attributes and data definitions |
| `05_ENTITY_RELATIONSHIP_MATRIX.md` | Relationships and cardinality |
| `06_DOMAIN_LIFECYCLES.md` | Entity lifecycles and state transitions |
| `07_DOMAIN_INVARIANTS_AND_CONSTRAINTS.md` | Domain consistency rules |
| `08_DOMAIN_DECISION_REGISTER.md` | Modeling decisions and rationale |
| `09_REQUIREMENT_TO_DOMAIN_TRACEABILITY.md` | Requirement-to-domain mapping |
| `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md` | Unresolved domain questions |
| `11_VALIDATION_REPORT.md` | Domain validation and readiness assessment |

## 5. Modeling Requirements

### 5.1 Domain Entity Identification

For every entity, document:

- Entity name.
- Unique identifier.
- Purpose.
- Business responsibility.
- Important attributes.
- Relationships.
- Lifecycle.
- Invariants.
- Owning aggregate.
- Related requirements.

Distinguish entities from value objects and derived data.

### 5.2 Aggregate and Boundary Analysis

Identify aggregate roots and consistency boundaries.

Explain why each entity belongs to its aggregate and which operations require transactional consistency.

Avoid creating overly large aggregates or unnecessary coupling.

### 5.3 Relationship Analysis

For each relationship, document:

- Source entity.
- Target entity.
- Cardinality.
- Ownership.
- Optionality.
- Lifecycle dependency.
- Deletion implications.
- Relevant business rules.

### 5.4 Lifecycle Analysis

Document important state transitions, including:

- Product and product moderation.
- Inventory and reservations.
- Cart and checkout.
- Order.
- Payment and payment attempts.
- Shipment and fulfillment.
- Return and refund.

Identify valid transitions, prohibited transitions, and conditions required for each transition.

### 5.5 Domain Invariants

Identify rules that must remain true regardless of which application screen or API performs an operation.

Examples include:

- An order item must retain a consistent purchase-price snapshot.
- A completed payment must not be processed as a new independent payment for the same attempt.
- Inventory reservations must not exceed available stock.
- An order must retain sufficient historical information even when a product changes later.

Validate examples against approved Lokara requirements rather than treating them as automatically approved policies.

### 5.6 Data Dictionary

Describe conceptual attributes before committing to physical PostgreSQL types.

Include:

- Attribute name.
- Meaning.
- Conceptual type.
- Required or optional.
- Uniqueness.
- Default behavior.
- Validation constraints.
- Sensitivity classification.
- Source requirement.

Physical database design belongs to Phase 03.

## 6. Diagram Requirements

Use Mermaid `.mmd` files in the `diagrams/` directory.

Required diagram subjects:

1. Domain context map.
2. Conceptual entity relationship diagram.
3. Product and inventory model.
4. Order lifecycle.
5. Payment lifecycle.
6. Fulfillment, return, and refund lifecycle.

Diagrams must remain consistent with the Markdown analysis.

Do not present conceptual ERDs as final PostgreSQL schemas.

## 7. Validation Requirements

Check:

- Every important domain concept maps to one or more validated requirements.
- Entities have clear business responsibilities.
- Relationships have defined cardinality.
- Aggregate boundaries are justified.
- Lifecycles are consistent.
- Domain invariants are identifiable and testable.
- Historical snapshots and financial records are modeled appropriately.
- No unnecessary duplicate entities exist.
- Unresolved decisions are documented.
- The model is compatible with the existing Lokara architecture.

## 8. Validation Gate

Complete `11_VALIDATION_REPORT.md` with:

- Entity coverage.
- Relationship completeness.
- Aggregate boundary assessment.
- Lifecycle validation.
- Domain invariant assessment.
- Requirement traceability.
- Identified inconsistencies.
- Open questions.
- Readiness for Phase 03.

Do not automatically begin Phase 03 without the required approval.

## 9. Implementation Boundary

Phase 02 produces a conceptual domain model, not a database implementation.

Unless explicitly authorized:

- Do not create database migrations.
- Do not modify PostgreSQL tables.
- Do not change RLS policies.
- Do not deploy Supabase functions.
- Do not implement domain features in Flutter.
- Do not modify existing production data.

Read-only inspection of the existing application and Supabase structure is permitted when necessary for accurate modeling.

## 10. Output Rules

Save all meaningful analysis findings in the designated Markdown and Mermaid files.

Keep the original master specifications unchanged.

Update the project tracker and issue register when relevant.

Report completed deliverables, validation results, unresolved questions, and readiness for Phase 03.
