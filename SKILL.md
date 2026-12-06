---
name: audit-scout
description: Pre-open scouting for smart-contract audit competitions. Read-only, evidence-based: confirm live scope, name the system's invariants first, read diff-first, and build a LEADS.md of testable leads so a first-pass worker starts on day 1 with leads ready. Scouting finds leads, never findings.
---

# Audit Scout

Scout a smart-contract audit target **before submissions open** and hand the
first-pass worker a leads file it can start testing on day 1.

## When to use it

A bug-bounty program or audit competition is announced with a public scope /
repo and a submissions-open date in the future. You have time to read before
the clock starts. Use this skill then — not during the audit itself.

## Hard rules (read-only)

- **No submissions, no transactions, no wallet, no signing.** Scouting reads
  public pages and public code. Nothing else.
- **No executed tests against mainnet.** No proof-of-concept that moves funds.
  Scouting reasons from code; the first-pass worker executes.
- **A lead is a LEAD until impact is proven.** Never claim a finding, never
  write PROVEN, never draft a submission from scouting alone.
- **Every claim about a code path cites file:line.** An explanation you cannot
  anchor in code is not understanding yet.
- **Scope comes from the program's own live page only.** Never from mirrors,
  old briefs, or memory. Re-read the live page at scouting time and save a
  copy under `evidence/`.

## Steps

### 1. Confirm scope from the live page

Read the program's own page. Record: repo URL, in-scope contracts/files,
reward pool, KYC requirement, timeline (open / end / results / payment).
Save the page to `evidence/`.

If the repo is not public yet, record that plainly:
"scope/repo not public yet, leads from the program page only" — that is a
valid scouting outcome, not a failure.

### 2. Inventory the repo (read-only)

Clone shallow at the pinned commit. Do not run builds, tests, or any target
code. Run `scripts/inventory.sh` for the file list and lines-of-code by
language, and record the commit hash. Keep the workdir lean.

### 3. Invariant-first

Before reading code line by line, name the 3–5 things the system must get
right — a balance, an escrow's exits, a proof's validity, a finality binding.
For each invariant, trace **every** code path that can change it, file:line
per path. A lead is an (invariant, code path) pair. Start from the invariant
and work backwards to the code; do not read the repo top to bottom.

Write the invariant list in `LEADS.md` as seed leads.

### 4. Diff-first reading

For a follow-up / upgrade target, read the architecture diagram and the
PR / commit diff first and derive leads from the changed lines. For a first
pass, read the architecture doc and the entry points first, not the whole
repo.

### 5. LEADS.md (one row per lead)

Fields: ID, source (invariant / diff / tool / prior report / pattern),
status, next check (the literal next command or test for the first-pass
worker), evidence file. See `templates/LEADS.md`.

- Scouting leaves every lead **OPEN**. Status changes only after testing.
- Never delete a lead — change its status.
- Update the row after each stage below.

### 6. Four-stage evidence chain (read-only form)

- **Stage 1 — find the code.** file:line + quote, saved to `LEADS.md` and
  `evidence/`.
- **Stage 2 — reason in writing.** The idea, the mechanism, and the exact
  test the first-pass worker should run. No executed mainnet tests at this
  stage.
- **Stage 3 — hypothetical impact.** What it WOULD look like if proven
  (funds moved to the wrong party, honest input rejected, system stuck) —
  clearly marked as unproven.
- **Stage 4 — wider system response.** What else breaks, who else is
  affected, does the system recover, is there a retry or poisoned-reference
  loop — in writing, as a hypothesis.

### 7. Two recurring test angles

Apply these to every target; they catch whole bug classes, not single lines.

**(A) Orphaned / stale state across transitions.** Enumerate every state
variable. Find state written by one path but never read by the main logic.
Find transitions (upgrade, migration, mode switch, parameter change) where
the reader turns off while the writer stays on. Record each as a lead.

**(B) Sibling checks with mismatched strictness + poisoned reference.** List
all validation pairs on the same input. Where one checks length / count and
the other checks only the endpoint / ID, the weaker check is the test angle:
feed truncated / shortened inputs to it. A lead here is only a lead — the
first-pass worker must still prove the full chain (acceptance + honest data
rejected + recovery stalls), not just acceptance.

### 8. The outsider lens

Hunt only what an outsider (not a key-holder, not an admin, not the deployer)
can trigger with direct impact on funds or state. Harm done by the program's
own key-holders is by-design unless the program says otherwise. Every lead
should name its attacker: who calls it, with what, and what moves.

### 9. Pattern library

`patterns/` holds condensed, testable pattern summaries — lending invariants
(`lending.md`) and vulnerability chains (`chains.md`). Each pattern gives the
bug class, the core idea in two or three sentences, and the exact test the
first-pass worker runs. Use them as a checklist against the invariant traces,
not as a substitute for reading the code.

## Output

In the workdir:

- `LEADS.md` — the pre-open leads file. Write the skeleton within the first
  15 minutes, then fill it in.
- `SCOUTING-<date>.md` — scope, repo (or "not public yet"), invariants with
  file:line citations, leads, what is still unknown. See
  `templates/SCOUTING.md`.
- `evidence/` — the program page copy + any architecture docs / diffs read.

Do not stop early: if the page + repo read is done and budget remains,
deepen the invariant traces (more writers per invariant, more validation
pairs).

## What this skill is NOT

- Not a first pass. Scouting produces leads; a first-pass worker tests them
  with executed code and proves or rules them out.
- Not a report writer. Nothing here is submittable.
- Not a scanner. No automated scanner output is a lead on its own — a tool
  hit becomes a lead only after a human (or the scout) anchors it in code
  with file:line and a next check.

## References

- Method shaped by a public $100k audit write-up (Alpenglow, 8 days) and by
  the author's own pre-open scouting runs. The patterns in `patterns/` cite
  their sources inline.
- Templates: `templates/LEADS.md`, `templates/SCOUTING.md`.
- Scripts: `scripts/inventory.sh`, `scripts/pattern-grep.sh` — both read-only.
