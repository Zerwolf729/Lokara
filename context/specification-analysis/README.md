# Specification Analysis Workspace

## 1. Purpose

This directory contains the analysis, planning, modeling, and validation outputs produced by AI coding agents during Lokara Specification Phase 01 and Phase 02.

It separates analytical deliverables from the six master specification files located in:

`context/specs-feature/`

The master specifications define what must be analyzed and validated. This workspace stores the actual findings, supporting analysis, diagrams, decisions, and validation reports.

This directory is not an implementation workspace.

## 2. Scope

This workspace covers two phases:

| Phase | Master Specification | Main Responsibility |
|---|---|---|
| Phase 01 | `01_FOUNDATION_REQUIREMENTS.md` | Product requirements and business analysis |
| Phase 02 | `02_DOMAIN_DATA_MODEL.md` | Domain modeling and conceptual data analysis |

Phase 02 depends on the validated output of Phase 01.

Database implementation, Flutter implementation, and Supabase modifications belong to subsequent implementation phases, not this workspace.

## 3. Directory Structure

```text
specification-analysis/
├── README.md
├── phase-01-foundation/
│   ├── README.md
│   └── [Phase 01 analysis deliverables]
└── phase-02-domain/
    ├── README.md
    ├── diagrams/
    └── [Phase 02 analysis deliverables]
```

## 4. General Analysis Principles

### 4.1 Evidence-Based Analysis

All analysis must be based on available project information, including:

- Approved Lokara master specifications.
- Existing project documentation.
- Current repository structure and implementation.
- Curated REA research references.
- Official framework and platform documentation where relevant.
- Explicit user decisions and instructions.

Do not invent requirements, business rules, technical capabilities, or product decisions.

### 4.2 Evidence Classification

When describing research findings, use:

- `VERIFIED`: Directly supported by reliable evidence.
- `OBSERVED`: Directly observed but not independently verified.
- `INFERRED`: Reasoned interpretation based on available evidence.
- `UNKNOWN`: Insufficient information to determine.
- `NOT_TESTED`: Relevant behavior has not been tested.

Clearly distinguish competitor research evidence from confirmed Lokara requirements.

### 4.3 Decision Classification

Use these classifications when evaluating product or design decisions:

- `ADOPT`: Adopt the proposed functionality or approach.
- `ADAPT`: Modify it to fit Lokara.
- `EXCLUDE`: Explicitly exclude it.
- `DEFER`: Postpone the decision or implementation.
- `INVESTIGATE`: Additional research is required.

A recommendation from an AI agent is not an approved user decision.

### 4.4 Uncertainty Management

Every unresolved issue must be recorded with:

- Description.
- Relevant phase and requirement.
- Available evidence.
- Impact.
- Recommended action.
- Decision owner.
- Current status.

Use `OPEN`, `PROPOSED`, `CONFIRMED`, or `BLOCKED` where appropriate.

## 5. Standard Analysis Document Template

Use this template as the baseline for analysis documents where applicable.

### Document Information

| Field | Value |
|---|---|
| Document | [Document name] |
| Phase | [Phase 01 / Phase 02] |
| Status | [DRAFT / IN_REVIEW / VALIDATED / APPROVED] |
| Created | [Date] |
| Last Updated | [Date] |
| Source Specification | [Master specification filename] |

### 1. Objective

Describe the purpose and scope of this analysis.

### 2. Source References

List the master specifications, project documents, research references, and implementation evidence used.

### 3. Findings

Present the actual findings using structured sections, tables, and diagrams where appropriate.

Do not include unsupported assumptions as established facts.

### 4. Analysis and Rationale

Explain why the findings matter to Lokara, including relevant dependencies, constraints, and implications.

### 5. Decisions and Recommendations

Separate confirmed decisions from proposed recommendations.

### 6. Open Questions and Assumptions

Document unresolved matters and assumptions requiring confirmation.

### 7. Traceability

Identify related requirements, domain entities, business rules, or other analysis documents.

### 8. Validation

Record validation checks, detected inconsistencies, and remaining gaps.

### 9. References

Provide exact source paths and relevant evidence references.

## 6. Phase Execution Rules

1. Read the relevant master specification before starting analysis.
2. Read existing project context and relevant REA research.
3. Inspect existing analysis outputs before creating or replacing documents.
4. Preserve original research evidence.
5. Create and populate the designated output files.
6. Avoid duplicate or redundant documents.
7. Maintain consistency across all analysis deliverables.
8. Update the root project tracker when meaningful progress occurs.
9. Record blockers, errors, and unresolved technical questions in `PROJECT_GUIDANCE.md` when applicable.
10. Do not silently modify approved master specifications.
11. Do not proceed through validation gates without satisfying their acceptance criteria.
12. Report completed work and remaining uncertainties.

## 7. Implementation Boundary

Phase 01 and Phase 02 are planning, analysis, specification, and validation phases.

Unless explicitly authorized by the user:

- Do not modify Flutter source code.
- Do not create or apply Supabase migrations.
- Do not modify PostgreSQL schemas.
- Do not modify RLS policies.
- Do not deploy Edge Functions.
- Do not modify production data.
- Do not begin feature implementation.

Repository inspection and read-only Supabase inspection may be performed when required for accurate analysis.

## 8. Validation and Approval

A phase is not considered complete merely because its files have been created.

Completion requires:

- All required deliverables populated.
- Findings traceable to available sources.
- Internal consistency checks completed.
- Open questions documented.
- Validation report completed.
- Relevant project tracking documents updated.
- User review and approval obtained where required.

Phase 02 must use validated Phase 01 outputs.

Phase 03 must not begin until the Phase 02 domain model has passed its validation gate and the required approval has been obtained.

## 9. Document Maintenance

- Preserve document history and meaningful decisions.
- Update existing analysis files when findings change.
- Do not create unnecessary versions of the same document.
- Do not delete important findings without recording the reason.
- Keep diagrams synchronized with their corresponding analysis documents.
- Use consistent terminology across all documents.

## 10. Completion Reporting

At the end of each phase, provide a concise report containing:

1. Completed analysis documents.
2. Key findings.
3. Important decisions and recommendations.
4. Unresolved questions.
5. Validation results.
6. Remaining blockers.
7. Readiness for the next phase.

This workspace is the persistent record of analytical work, not merely a collection of temporary AI-generated notes.