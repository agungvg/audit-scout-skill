---
name: audit-scout
description: Pre-open scouting for smart-contract audit competitions and live bug-bounty programs. Read-only, evidence-based: confirm live scope, read the published audit record first, name the system's invariants first, read diff-first, and build a LEADS.md of testable leads with a Novelty check so a first-pass worker starts on day 1 with leads ready and no duplicates. Scouting finds leads, never findings.
---

# Audit Scout

Scout a smart-contract audit target **before submissions open** and hand the
first-pass worker a leads file it can start testing on day 1.

## When to use it

A bug-bounty program or audit competition is announced with a public scope /
repo and a submissions-open date in the future. You have time to read before
the clock starts. Use this skill then — not during the audit itself.

It also works on a LIVE bug-bounty program — but only scope-first: the
program's live page defines what is in scope, and the program's published
audit reports and known-issues / invalid list define what is already known.
A scout on a live program spends its first effort on dedup, not on reading
code (see "Bug bounties" below). A lead that matches a published finding or
an invalid item is KNOWN, not NEW — never scout it as a fresh lead.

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
- **Published findings are the dedup baseline.** Before deriving leads, read
  the program's published audit reports and its known-issues / invalid list.
  A lead that matches a published finding, an accepted risk, or an invalid
  item is KNOWN — record it with its reference and move on. Scouting that
  ignores the published record produces duplicates, not leads.

## Steps

### 1. Confirm scope from the live page — and the published record

Read the program's own page. Record: repo URL, in-scope contracts/files,
reward pool, KYC requirement, timeline (open / end / results / payment).
Save the page to `evidence/`.

Then, BEFORE deriving any lead, read these two things first:

1. **The scope file.** The program's in-scope list (`scope.json`, the
   program page's scope section, or the repo's scope doc). List the in-scope
   files. A lead outside them is not a lead — discard it, do not spend time
   on it.
2. **The published record.** The program's published audit reports and its
   known-issues / accepted-risks / invalid list (the program context file's
   known-issues section, if one exists). This is the dedup baseline: it
   prunes most candidate angles before you spend time on them (on one
   heavily audited target it pruned ~60%). Record the known items with
   their references — they are the comparison inventory for step 5.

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
status, novelty, next check (the literal next command or test for the
first-pass worker), evidence file. See `templates/LEADS.md`.

- **Novelty (the comparison step).** Before calling a lead NEW, check it
  against the known inventory from step 1: (a) the in-scope list, (b) the
  published audit findings, (c) the program's known-issues / invalid list,
  (d) any prior LEADS.md / gate-checks / refs for this target. Mark the row
  NEW (no match), KNOWN + reference (matches a published finding or a
  prior lead), or RULED OUT BY READING (the code itself closes it — cite
  file:line). On an already-combed target the comparison IS the main work;
  do it before deepening any single lead.
- Scouting leaves every lead **OPEN**. Status changes only after testing.
- Never delete a lead — change its status.
- Update the row after each stage below.

### 6. Four-stage evidence chain (read-only form)

- **Stage 1 — find the code.** file:line + quote, saved to `LEADS.md` and
  `evidence/`.
- **Stage 2 — the literal test (scouting-stage-2).** Write out the exact
  test the first-pass worker runs — the forge test sketch, the setup, and
  the boundary values to try — plus what "proven" means for this lead
  ("PROVEN iff …"). Scouting does not execute it; the test is written so
  the worker runs it verbatim without asking what you meant.
- **Stage 3 — hypothetical impact.** What it WOULD look like if proven
  (funds moved to the wrong party, honest input rejected, system stuck) —
  clearly marked as unproven.
- **Stage 4 — wider system response.** What else breaks, who else is
  affected, does the system recover, is there a retry or poisoned-reference
  loop — in writing, as a hypothesis.

### 7. Two recurring test angles

Apply these to every target; they catch whole bug classes, not single lines.

**(A) Orphaned / stale state across transitions.** Work contract by
contract, not repo-wide: for each contract, list its storage variables,
then grep each variable's readers and writers. Flag a variable written by
one path but never read by the main logic, or read only by a path that
turns off (upgrade, migration, mode switch, parameter change) while the
writer stays on. Each flag is a lead, with the variable, the writer path,
and the reader path named. Record each in the Pattern A table in
`templates/LEADS.md`.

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

## Bug bounties (live programs) — scope-first + published-audit dedup

A bug bounty is not a fresh competition: the target usually has a history.
The scout's job on a live program is mostly dedup.

1. **Scope first.** The live program page is the only scope source. Read
   it, save it, list the in-scope files (step 1). Anything out of scope is
   off-limits — no lead, no test, no exception.
2. **Published record second.** Read the published audit reports for the
   same target and the program's known-issues / invalid list before reading
   code. These are the findings already paid for and the items already
   ruled invalid. A lead that matches any of them is KNOWN, not NEW.
3. **Novelty before depth.** Score every candidate lead against the known
   inventory (step 5) before spending time deepening it. Depth on a
   duplicate is wasted work; a duplicates-only scouting result is still a
   real answer — it says the published record already covers the ground.
4. **Already-combed repos.** If a known-lead inventory exists (prior
   LEADS.md, gate-checks, pattern refs), the scout's first deliverable is
   the comparison table (NEW vs KNOWN), not the leads table. Only after the
   comparison is done does the scout chase new angles — and the angles that
   pay are the ones the audits missed: invariant traces into code paths the
   reports never followed, and sibling-check mismatches between the checks
   the reports verified and the checks they did not.

## Output

In the workdir:

- `LEADS.md` — the pre-open leads file. Write the skeleton first, then fill
  it in. The skeleton budget scales with repo size — the 15-minute skeleton
  assumes a small target:

  | In-scope files | Skeleton budget |
  |---|---|
  | ≤ 20 | ~15 min |
  | 20–60 | ~30 min |
  | 60–120 | ~1 hour |
  | > 120 | ~2 hours |

  A big repo needs the full read to anchor leads with file:line evidence;
  do not rush the skeleton and do not claim leads you have not anchored.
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
- v0.2 adds the bug-bounty dedup rules and the seven gaps found in a live
  test of the method on a heavily audited target (2 new leads, 5 items
  closed by reading alone).
- Templates: `templates/LEADS.md`, `templates/SCOUTING.md`.
- Scripts: `scripts/inventory.sh`, `scripts/pattern-grep.sh` — both read-only.
