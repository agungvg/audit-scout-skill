# <PROGRAM> — PRE-OPEN LEADS (Audit Scout)
**Date:** YYYY-MM-DD
**Program:** <platform> <program name> (opens YYYY-MM-DD)
**Method:** audit-scout (read-only, evidence-based)
**Status:** All leads OPEN — status changes only after testing
**Repo:** <owner/repo> @ <commit> (or: "not public yet")
**Evidence root:** `evidence/`
**Known inventory (dedup baseline):** <published audit reports + known-issues / invalid list + prior LEADS.md / gate-checks, with references — every lead is checked against this before it is called NEW>

---

## Scope Summary (from the program's live page)

- **Repo:** `<owner/repo>` (public)
- **Contracts:** `<in-scope files>`
- **LoC:** <number> (program page)
- **Rewards:** <pool + split>
- **KYC:** <required / not required>
- **Timeline:** Launch <date> / End <date> / Results <date> / Payment <date>

---

## Core Invariants (3–5 the system must get right)

| ID | Invariant | Description | Key Contracts |
|----|-----------|-------------|---------------|
| INV-1 | **<name>** | <what must always hold, in one sentence> | `<file>.sol` `<function>` (Lx–y) |
| INV-2 | **<name>** | <…> | … |

---

## Leads Table

| ID | Source | Title | Description | File:Line Evidence | Next Check (First-Pass Worker) | Evidence File | Confidence | Novelty |
|----|--------|-------|-------------|-------------------|-------------------------------|---------------|------------|---------|
| L-001 | INV-1 | <short title> | <the idea, anchored in code> | `<file>:Lx-y` | <the literal next command or test> | `evidence/<file>` | HIGH / MEDIUM / LOW | NEW / KNOWN + ref / RULED OUT BY READING |
| L-002 | INV-2 | <…> | <…> | … | … | … | … | … |

Rules:
- One row per lead. Never delete a lead — change its status.
- Status: OPEN (scouting) → TESTING → RULED OUT / PROVEN / UNCHECKED.
- Confidence is about the lead's plausibility, not a severity. Severity
  comes from proven impact only.
- Novelty is checked BEFORE depth: NEW (no match in the known inventory),
  KNOWN + reference (matches a published finding, an accepted risk, an
  invalid item, or a prior lead), RULED OUT BY READING (the code itself
  closes it — cite file:line). On an already-combed target the comparison
  IS the main work.
- "Next Check" must be executable by the first-pass worker without asking
  what you meant. It is the literal forge test + the boundary values to try,
  plus what "proven" means ("PROVEN iff …").

---

## Comparison — NEW vs KNOWN (the verdict input)

Do this table FIRST on an already-combed target; on a fresh program it is
usually one line ("no prior inventory — all NEW").

| Scout result | Verdict | Why |
|---|---|---|
| <lead id + title> | **NEW** / KNOWN / RULED OUT BY READING | <what it matches or does not match, with the reference> |
| <known item re-checked> | KNOWN — RULED OUT BY READING | <file:line that closes it> |
| <out-of-scope angle> | OUT OF SCOPE, not a lead | <which scope list excludes it> |
| <accepted config> | KNOWN-ACCEPTED (config) | <known-issues reference; admin-only, outsider cannot trigger> |

---

## Pattern Mapping (if the two recurring angles apply)

### Pattern A — Orphaned / stale state across transitions

Work contract by contract: list storage variables, grep each one's readers
and writers, flag variables written by one path and never read (or read only
by a path that turns off).

| Lead | State Variable | Writer Path | Reader Path | Issue |
|------|---------------|-------------|-------------|-------|
| L-0xx | `<var>` | <who writes it> | <who reads it> | <what goes stale> |

### Pattern B — Sibling checks with mismatched strictness

| Lead | Check 1 | Check 2 | Status |
|------|---------|---------|--------|
| L-0xx | <strict check, file:line> | <weaker check, file:line> | ALIGNED / NEEDS VERIFICATION |

---

## Unknown / Gaps for First-Pass Worker

1. <what scouting could not answer, and why>
2. <…>
