# AI Agent and Tooling Evaluation for REA Research

**Date:** 2026-12-16
**Purpose:** Evaluate which AI agents, models, skills, MCP servers, plugins, and
automation tools materially improve the Lokara reverse-engineering research, with
evidence from this project rather than general claims.
**Status:** ACTIVE — evidence-backed, revised as tooling is exercised.

---

## 1. Evaluation Method

A tool is only accepted into the REA workflow when it produces a result that is
independently checkable from artifacts in this repository. The rule used
throughout:

1. Run the candidate against a known artifact.
2. Verify the output against a second, independent source (a hash, a manifest, a
   raw ELF header, a log line).
3. Record the verification in `09-evidence/evidence-ledger.md`.
4. Reject the tool if it cannot be cross-checked.

Tools rejected for producing output that could not be reproduced are recorded in
section 5, because a rejected tool is as useful a finding as an accepted one.

---

## 2. Verified Capabilities (used and cross-checked in this project)

### 2.1 REA CLI 7.1.0 + JADX headless 0.8.0

| Field | Assessment |
|---|---|
| Function | Structured Android package inspection: manifest, components, class inventory, signature |
| Verified contribution | `E-MAN-001` … `E-MAN-004`, `E-SIG-001` … `E-SIG-004`, `E-CLS-001`, `E-CLS-002` |
| Strengths | Deterministic JSON output; evidence output path forces persistence; signature inspection is reproducible |
| Limitations found | Component array silently caps at 512 (`status=partial`). Class counts are JADX-load counts, not authoritative |
| Mitigation adopted | REA is treated as the first pass only. `E-NAT-001` (Node DEX parser) supplies authoritative class counts; `reconcile-manifest-components.mjs` supplies authoritative component counts |
| Verdict | **ACCEPT with mandatory cross-check.** Never cite an REA `partial` count as final |

### 2.2 Apktool 3.0.3

| Field | Assessment |
|---|---|
| Function | Resource and manifest decoding, split-by-split |
| Verified contribution | `E-DEC-001` … `E-DEC-004`, and every manifest used in `E-MAN-005` … `E-MAN-008` |
| Strengths | Only tool in the stack that yields readable `AndroidManifest.xml` for every split, which is what made ISS-004 resolvable |
| Limitations found | Returns exit code 1 on cross-split resource references while still producing complete usable output. Not an APK defect |
| Verdict | **ACCEPT.** Treat exit 1 as a warning when the decoded tree is complete, and record that judgement explicitly |

### 2.3 Node.js 26.15.0 as the automation layer

| Field | Assessment |
|---|---|
| Function | DEX string-table parsing, endpoint extraction, ELF program-header analysis, manifest fusion |
| Verified contribution | `E-NAT-001`, `E-API-001`, `E-API-002`, `E-NAT-010` … `E-NAT-013`, `E-MAN-005` … `E-MAN-008` |
| Strengths | No dependency install required; runs from a clean checkout; every script is auditable in under 250 lines; produces JSON and Markdown in one pass |
| Limitations found | Must not be run with the `-I` isolation flag (unsupported by Node, unlike Python); `require()` of JSON needs a relative path without a drive letter on Windows in some shells |
| Verdict | **ACCEPT as primary automation layer.** Prefer Node over PowerShell for analysis because output is structured and diffable |

### 2.4 Android NDK `llvm-readelf` 28.2.13676358

| Field | Assessment |
|---|---|
| Function | ELF program-header ground truth for the 16 KB audit |
| Verified contribution | `E-NAT-010` … `E-NAT-013`, `E-NAT-014` |
| Strengths | Authoritative. Directly rejects non-ELF payloads, which is itself how the five Tokopedia Buyer non-ELF entries were discovered |
| Limitations found | Reports only header truth, not Android's compliance *criteria*; a wrapper is required to interpret RELRO compliance |
| Verdict | **ACCEPT as the measurement tool.** Never interpret its output by eye without the official criteria in hand |

### 2.5 ADB 1.0.41 / 37.0.1 and `emulator-5554`

| Field | Assessment |
|---|---|
| Function | Install, launch, logcat, screencap, activity state |
| Verified contribution | `E-RUN-001` … `E-RUN-008`, `E-RUN-011`, `E-NAT-015` |
| Strengths | `monkey -c android.intent.category.LAUNCHER` is a reliable launcher route when `am start` is refused for a non-exported activity |
| Limitations found | `am start` on a non-exported activity raises `SecurityException`; `logcat` capture windows must be time-bounded or the relevance is lost |
| Verdict | **ACCEPT.** Always bound the capture window and record its length |

---

## 3. Cross-Check Pairs That Must Stay Paired

The single most important methodological result of this project: no single tool
is trusted alone. These pairs are now standard.

| Claim type | Primary source | Mandatory second source |
|---|---|---|
| Component count | REA `inspect-android-package` | `reconcile-manifest-components.mjs` over decoded splits |
| Class count | REA / JADX load count | `build-class-index.mjs` over raw DEX string tables |
| 16 KB compliance | Android compatibility dialog | `audit-elf-16kb.mjs` over `llvm-readelf` headers |
| Binary is a real library | filename / APK entry name | ELF magic and `llvm-readelf` acceptance |
| Feature exists | class or string match | call-site plus runtime observation |
| Endpoint is live | static DEX string | logcat-observed request |

A claim with only its primary source is classified `STRUCTURAL_HINT` or
`OBSERVED`, never `VERIFIED`.

---

## 4. Agent Architecture Assessment

### 4.1 What worked

- **Single long-lived agent with per-task evidence files.** Every accepted finding
  in this project maps to a file under `09-evidence/`. Continuity across context
  compaction came from the written tracker and ledger, not from conversation
  memory. This is the reason the project survived a session boundary.
- **Analysis tools as small committed scripts, not ad-hoc console commands.** When
  the ELF audit turned out to be wrong, the fix was an edit to a committed file
  and a re-run, and the corrected result replaced the wrong one with a recorded
  audit trail. An ad-hoc console command would have left no artifact to correct.
- **Write-before-believe discipline.** The two errors found in this session — the
  RELRO classification bug and the `<queries>` false positive — were both caught
  by cross-checking tool output against a documented criterion, not by agent
  reasoning alone.

### 4.2 What did not work

- **Trusting an aggregate verdict string.** The Android compatibility dialog
  aggregated 11 libraries into one "isn't 16 KB compatible" statement with
  per-library `Unknown error` entries. Per-library audit showed at least one of
  those libraries is compliant. Aggregate verdicts must be decomposed.
- **Trusting a first-pass heuristic.** The initial RELRO rule
  (`RELRO.MemSiz > LOAD.MemSiz` is a failure) was plausible and wrong, and it
  flagged 158 of 159 libraries. A result that flags almost everything is a
  signal that the rule is wrong, not that the application is broken. This is now
  a standing heuristic: **implausible verdict distributions require rule review
  before reporting.**
- **Unbounded logcat capture.** Full-device logcat mixes system and application
  events. Filtering by `nativeloader|dlopen` produced a clean, cross-referenceable
  set; unfiltered capture did not.

### 4.3 Agent configuration choices for continued work

| Choice | Recommendation | Reason from evidence |
|---|---|---|
| Model tier | Highest available for rule-derivation tasks (ELF criteria, manifest semantics); mid tier for mechanical re-runs | The two errors in this session were both reasoning errors about a written criterion, not tool errors |
| Context strategy | Keep the tracker and ledger as the durable store; compact freely; re-read tracker after compaction | This session resumed correctly from written files alone |
| Delegation | Delegate read-only fan-out searches (file location, "where is X declared") to a sub-agent; keep analysis and rule derivation in the main thread | Analysis errors were caught only because the reasoning stayed in one place with its evidence |
| Tool permission | Allow read-only shell and Node execution of committed scripts; keep destructive and network actions gated | Every expensive mistake in this project has been a misinterpretation, not a destructive command |

---

## 5. Candidate Tooling Considered and Not Adopted

| Candidate | Considered for | Decision | Reason |
|---|---|---|---|
| Ghidra headless | Native library semantics | Deferred, not rejected | Real question exists (the two `\x7fKOM` containers), but no concrete disassembly target yet. Adding it now would produce unused output |
| Frida | Live method tracing, pinning bypass | Not adopted for this phase | Runtime stability is only just established; instrumentation on an unstable target confounds the result. Revisit after first-screen tests for all four apps |
| mitmproxy / Burp / ZAP | Network observation | Deferred | Requires trust-store changes on the emulator, which is itself a variable. Static endpoint inventory (`E-API-001`, `E-API-002`, `E-API-003`) is sufficient until a specific request question exists |
| `bundletool` | Split selection | Not needed yet | Manual `install-multiple` with the required split set already succeeded (`E-RUN-001`, `E-RUN-002`) |
| Android Studio APK Analyzer | Independent APK cross-check | Adopted as occasional manual check, not automation | GUI-only; cannot be scripted into the evidence pipeline |
| Full IDE language server on decompiled output | Navigation across 100k+ classes | Rejected | JADX output is not original source; a language server over reconstructed code produces false confidence in symbol resolution |

---

## 6. Cost and Reliability Notes

| Aspect | Observation |
|---|---|
| Runtime cost driver | Repeated full-directory `find` over decoded trees (Tokopedia Buyer alone has 33 split directories). Prefer targeted globs over recursive scans |
| Cheapest reliable capture | One bounded logcat window per controlled test. Do not re-launch repeatedly without changing the test condition |
| Failure mode to watch | Shell classifier availability in the agent harness can block commands intermittently. Mitigation: put recurring procedure into a committed script so the invocation is a single stable command |
| Evidence value per token | Committed analysis scripts have the highest ratio: written once, re-runnable, auditable, and they produce the artifact that backs the claim |

---

## 7. Standing Rules Derived From This Evaluation

1. No single tool is cited as proof. Every claim has a primary source and a
   cross-check (section 3).
2. A tool output that flags nearly everything is a rule bug until proven
   otherwise.
3. Aggregate compatibility verdicts must be decomposed per component before being
   recorded as findings.
4. Analysis procedures belong in committed scripts, not in conversation.
5. A deferred tool is not a failed tool; record why it is deferred.
6. Runtime claims require a bounded capture window, and the window length is part
   of the evidence.
