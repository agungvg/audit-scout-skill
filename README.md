# audit-scout-skill

Pre-open scouting for smart-contract audit competitions — a reusable skill
that turns a program announcement into a leads file before submissions open.

## What it is

When a bug-bounty program or audit competition is announced with public scope
and a future open date, the best use of the waiting time is read-only
scouting: confirm the live scope, name the 3–5 invariants the system must get
right, read diff-first, and record every testable lead in `LEADS.md` — so the
first-pass worker starts on day 1 with leads ready instead of scouting from
scratch.

This repo is the skill: the method (`SKILL.md`), fill-in templates, two
read-only helper scripts, and a condensed pattern library.

## Who it is for

- Bug-bounty hunters and auditors who work audit competitions (Immunefi,
  Sherlock, Cantina, HackenProof, and similar).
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
2. The scout writes `LEADS.md` (one row per lead, all OPEN), a scouting
   note, and an `evidence/` folder with the page copy and docs read.
3. On open day, the first-pass worker picks the leads up — CRITICAL / HIGH
   first — and tests each with executed code. A lead becomes a finding only
   when impact is proven end to end.

```text
program announced ──► scout (this skill) ──► LEADS.md ──► first pass ──► finding
                        read-only only            all OPEN        executed proof
```

## What is in here

| Path | What it is |
|---|---|
| `SKILL.md` | The method: hard rules, invariant-first, diff-first, LEADS.md, 4-stage evidence chain, the two recurring test angles, the outsider lens |
| `templates/LEADS.md` | Fill-in leads table (ID, source, status, next check, evidence) |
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

## Status

**v0.1** — first public release. The method was used to scout a real
competition pre-open (35 leads, 2 critical, all OPEN at scouting time). A
live test of the same method on a second audit target is in flight; its
lessons will feed v0.2.

## License

MIT — see `LICENSE`.
