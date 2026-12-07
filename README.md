# audit-scout-skill

Pre-open scouting for smart-contract audit competitions — and for live
bug-bounty programs, scope-first — a reusable skill that turns a program
announcement into a leads file before submissions open.

## What it is

When a bug-bounty program or audit competition is announced with public scope
and a future open date, the best use of the waiting time is read-only
scouting: confirm the live scope, name the 3–5 invariants the system must get
right, read diff-first, and record every testable lead in `LEADS.md` — so the
first-pass worker starts on day 1 with leads ready instead of scouting from
scratch.

On a LIVE bug-bounty program the same skill works scope-first: the program's
live page defines what is in scope, and its published audit reports plus its
known-issues / invalid list define what is already known. Every lead gets a
Novelty check against that published record before it is called NEW — so the
scout finds gaps the audits missed instead of re-deriving duplicates.

This repo is the skill: the method (`SKILL.md`), fill-in templates, two
read-only helper scripts, and a condensed pattern library.

## Who it is for

- Bug-bounty hunters and auditors who work audit competitions (Immunefi,
  Sherlock, Cantina, HackenProof, and similar) and live bug-bounty programs.
- Anyone who wants a disciplined pre-open routine instead of reading a repo
  top to bottom on day 1.

## Install

This repo follows the plain skill layout (a `SKILL.md` at the root). Copy the
whole directory into your skills folder, or point your agent at it:

```text
cp -r audit-scout-skill <your-skills-dir>/
```

No dependencies, no build step, no API keys. The helper scripts need only
`bash`, `grep`, `find`, and `wc`.

## Use it

1. A program is announced. Read `SKILL.md` and run the scout (yourself or an
   agent) against the program's live page and public repo.
2. On a live program, read the scope file and the published audit reports +
   known-issues list FIRST — they are the dedup baseline. A lead matching
   them is KNOWN, not NEW.
3. The scout writes `LEADS.md` (one row per lead, all OPEN, each with a
   Novelty verdict), a scouting note, and an `evidence/` folder with the page
   copy and docs read.
4. On open day, the first-pass worker picks the leads up — CRITICAL / HIGH
   first — and tests each with executed code. A lead becomes a finding only
   when impact is proven end to end.

```text
program announced ──► scout (this skill) ──► LEADS.md ──► first pass ──► finding
                        read-only only            all OPEN        executed proof
                        + published-record dedup  + Novelty check
```

## What is in here

| Path | What it is |
|---|---|
| `SKILL.md` | The method: program discovery (poll public listings, diff against known state, scope-change watch), payout-first gate, hard rules, scope + published-record first, invariant-first with the DeFi checklist, diff-first, LEADS.md with Novelty, 4-stage evidence chain (with a defined scouting-stage-2), the two recurring test angles, the outsider lens, bug-bounty scope-first + dedup |
| `templates/LEADS.md` | Fill-in leads table (ID, source, status, Novelty, next check, evidence) + NEW vs KNOWN comparison table |
| `templates/SCOUTING.md` | Fill-in scouting note (scope, repo, invariants, gaps) |
| `scripts/inventory.sh` | Read-only repo inventory: file list + LoC by language at a pinned commit |
| `scripts/pattern-grep.sh` | Read-only bug-class greps (access control, oracle, reentrancy, EIP-712, caps, …) — hits are candidates, never findings |
| `patterns/lending.md` | 14 lending bug patterns, condensed, each with a test sketch |
| `patterns/chains.md` | 22 vulnerability-chain patterns, condensed, each with a test angle |
| `patterns/ref5.md` | The two recurring test angles (orphaned state, sibling checks) in detail |

## What it does NOT do

- **No findings.** Scouting finds leads. A lead is not a bug until a
  first-pass worker proves the full impact chain with executed code.
- **No PoC, no submission.** Nothing produced by scouting is submittable.
- **No mainnet interaction, no transactions, no wallet.** Read-only by
  design. The scripts never write to the target repo and never execute
  target code.
- **No scanner verdicts.** A tool hit is a lead only after it is anchored in
  code with file:line and a next check.
- **No duplicates by design.** A lead that matches a published finding, an
  accepted risk, or an invalid item is recorded as KNOWN with its reference
  — it is never scouted as a fresh lead.

## Status

**v0.3** — program discovery + payout-first gate + DeFi invariant checklist.
The scout can now FIND new programs itself (poll public listings
newest-first, diff against a local known-state file, watch for scope
expansions) instead of waiting for a URL, gates every candidate on payout
before any code is read (activity from last paid date, fee/deposit hold,
scope-shape check), and names DeFi invariants from a canonical checklist
(token accounting, oracle / NAV, governance / timelock, rounding,
reentrancy — including the 2026 incident shapes) in read-only form. The
fuzzer and formal runs stay in the first pass; discovery never queues or
launches anything on its own.

**v0.2** — bug-bounty use added. The method was used to scout a real
competition pre-open (35 leads, 2 critical, all OPEN at scouting time), then
live-tested on a heavily audited target: it surfaced 2 genuinely new leads
and closed 5 known items by reading alone. That test's seven method gaps
(scope file first, published record first, Novelty column + comparison step,
defined scouting-stage-2, per-contract pattern-A enumeration, repo-size
time budget, already-combed-repo branch) are all folded into this version.

## License

MIT — see `LICENSE`.
