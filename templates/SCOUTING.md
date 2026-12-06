# <PROGRAM> — SCOUTING REPORT YYYY-MM-DD
**Program:** <platform> <program name> (opens YYYY-MM-DD)
**Method:** audit-scout (read-only, evidence-based, invariant-first, diff-first)
**Status:** Pre-open scouting complete — leads ready for Day 1

---

## 1. SCOPE CONFIRMATION (Program Page)

| Field | Value | Source |
|-------|-------|--------|
| **Repo** | `<owner/repo>` (public) | Program page + hosting |
| **Contracts** | `<in-scope files>` | `<path>` |
| **LoC** | <number> | Program page |
| **Reward Pool** | <pool + split> | Program page |
| **KYC** | <required / not required> | Program page |
| **Timeline** | Launch / End / Results / Payment | Program page |
| **Page snapshot** | `evidence/<page>.md` | Saved YYYY-MM-DD |

---

## 2. REPO STRUCTURE (Shallow Clone @ <commit>)

```text
<repo>/
├── <dir>/
│   ├── <file>              (<n> lines)
│   └── ...
└── ...
```

Inventory output: `scripts/inventory.sh <path>` (paste the summary here).

---

## 3. CORE INVARIANTS (with File:Line Citations)

### INV-1: <name>
**<one-sentence statement of what must always hold.>**
- **<Path>**: `<function>` at `<file>:Lx-y` — <what it does to the invariant>
- **<Path>**: …

### INV-2: <name>
…

---

## 4. PATTERN MAPPING

### Pattern A: Orphaned / Stale State Across Transitions

| Lead | State Variable | Writer Path | Reader Path | Issue |
|------|---------------|-------------|-------------|-------|
| L-0xx | … | … | … | … |

### Pattern B: Sibling Checks with Mismatched Strictness

| Lead | Check 1 | Check 2 | Status |
|------|---------|---------|--------|
| L-0xx | … | … | ALIGNED / NEEDS VERIFICATION |

---

## 5. KEY FINDINGS FROM DEEP READS

<Per-file or per-subsystem notes from the reads that mattered most.
File:line citations only. No severity claims — those belong to the first pass.>

---

## 6. LEADS SUMMARY (from LEADS.md)

**Total: <n> leads** — all OPEN, status changes only after testing

| Priority | Leads |
|----------|-------|
| **CRITICAL** | <ids> |
| **HIGH** | <ids> |
| **MEDIUM** | <ids> |
| **LOW** | <ids> |

---

## 7. UNKNOWN / GAPS FOR FIRST-PASS WORKER

1. <unanswered question + why scouting could not answer it>
2. <…>

---

## 8. EVIDENCE FILES

- `evidence/<page>.md` — program page copy
- `evidence/<spec>.md` — architecture spec / docs read
- Contracts in `<repo>/<path>/`

---

## 9. HANDOFF NOTES FOR FIRST-PASS WORKER

### Start Here (Day 1)
1. Run the test suite — establish baseline, understand test coverage.
2. Read LEADS.md — every lead is OPEN, pick HIGH/CRITICAL first.
3. Set up a local fork / test environment — all testing local, no mainnet.

### Priority Test Angles
1. <lead id>: <the exact test>
2. <…>

### Evidence Chain Discipline
For each lead: Stage 1 (code location + quote), Stage 2 (written reasoning +
exact test command), Stages 3–4 (hypothetical impact + system consequences,
marked UNPROVEN). Never claim PROVEN from scouting.
