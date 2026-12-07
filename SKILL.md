---
name: audit-scout
description: Pre-open scouting for smart-contract audit competitions and live bug-bounty programs. Read-only, evidence-based: find new programs by polling public listings, gate them on payout, confirm live scope, read the published audit record first, name the system's invariants first (with a canonical DeFi checklist), read diff-first, and build a LEADS.md of testable leads with a Novelty check so a first-pass worker starts on day 1 with leads ready and no duplicates. Scouting finds leads, never findings.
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

It also works in **discovery mode**: run a sweep over public listings to
FIND new programs, reopened programs, and scope expansions — instead of
waiting for a program to be handed to you (see step 0). Discovery feeds the
same pipeline: every candidate it finds still goes through the payout-first
gate (step 2) and scope confirmation (step 1) before any code is read.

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
- **Discovery polls public listings only.** No accounts, no API keys, no
  deposits, no webhooks, no data sent out. State lives in local files only.

## Steps

### 0. Discovery sweep — find new programs

Run this as a sweep, not a tight loop. Once a day is the standing cadence.
Run it again the same day only when the user reports a new launch or a
platform announces one.

- **Poll the public sources, newest first.** Tier 1: Cantina public API
  (`https://cantina.xyz/api/v0/bounties` — no auth, JSON, includes id, name,
  status, pool, fee, and KYC flag); HackerOne directory
  (`https://hackerone.com/directory/programs?order_direction=DESC&order_field=launched_at`)
  and the opportunities UI (`https://hackerone.com/opportunities/all` — use
  the UI card when a team page is bot-blocked or returns a shell); HackenProof
  programs listing; Immunefi programs list; Sherlock contests and bounties
  index; Bugcrowd public programs; self-hosted programs through the
  `bugbounty.fyi` new-program feed plus the project's own `SECURITY.md` or
  docs page.
- **Tier 2 — poll these too, do not limit detection to Tier 1:** YesWeHack
  programs, Inspectiv programs, Intigriti programs, BugRap programs, Mantis
  live bounties (`https://mantis.inverse.finance`), CodeHawks audit contests
  (`codehawks.cyfrin.io`), Hats Finance vaults (`app.hats.finance`), AuditOne
  contests (`auditone.io`), Huntr OSS bounties (`huntr.com`), Cobalt programs
  (`cobalt.io`), Guardian Defender contests
  (`https://defender.guardianaudits.com/contests` — watch the PLATFORM, not
  just one program on it). Kaggle hackathons
  (`https://www.kaggle.com/competitions?requireHackathons=true`) are
  **WATCH-ONLY**: the identity-verification gate blocks joining any
  competition — report new ones, never queue or launch one.
- **Code4rena is DEAD** (wound down May 2026) — never list it as a source.
- **Discovery beyond platforms.** New self-hosted programs also surface
  through `bugbounty.fyi`, a project's `SECURITY.md` / docs page, and public
  launch announcements — when a new name appears anywhere, confirm it on the
  program's own page before calling it new. A platform that needs an account
  just to SEE its program list is not a public source — note it and report
  it; never create the account.
- **Diff every poll against the local known-state file** (one entry per
  program: platform, id or handle, `first_seen`, status, pool, fee, gate
  notes; in the author's setup:
  `~/workspace/hackenproof/bounty-sniper-state.json` — adapt the path to
  your own workspace). A program is NEW when its id or handle is absent
  from state, REOPENED when a known program flips from closed or paused
  back to live, and EXPANDED when a known program gains assets, repos, or a
  higher pool. Record `first_seen` as the poll date. Never trust a launch
  date from an aggregator alone. Confirm it on the program's own page
  before calling it new.
- **Scope-change watch.** Re-poll known live programs for scope additions:
  new assets, new repos, a raised pool, a new chain. A scope addition is a
  fresh hunting surface on a program whose gate is already known — it
  triggers a re-scout as a follow-up, not a full re-audit. Update the state
  file on every poll, including removals and closures. A program that
  disappears for one poll and returns on the next is an API hiccup, not a
  closure — confirm on the program page before marking it closed.
- **A discovered program is only a candidate.** It still goes through the
  payout-first gate (step 2) and scope confirmation (step 1) before any code
  is read. Discovery never queues or launches a first pass on its own.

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
   their references — they are the comparison inventory for step 6.

If the repo is not public yet, record that plainly:
"scope/repo not public yet, leads from the program page only" — that is a
valid scouting outcome, not a failure.

### 2. Payout-first gate — before reading code

Verify the program live on its own page before any code reading. Record
the reward tiers per asset, the fee or deposit to file, the KYC gate, and
any Signal or reputation gate.

- **Classify activity from the last paid date, not from impressions.**
  Paid within 6 months is active, 6 to 18 months is stale, over 18 months
  is cold. A program with zero paid reports is unproven, not free money.
- **Park the program** when the fee or deposit is anything above $0 (the
  deposit hold: never pay without the user's explicit decision), or when the
  gate is invite-only, rep-gated above the user's standing, or Signal-gated
  above it with no trial-report path. Do NOT park a program for a small
  reward alone — a low ceiling is fine.
- **Check the scope shape before ranking it.** Open-source or self-hostable
  code is the biggest multiplier for a solo audit. Closed SaaS with no docs
  is the weakest. Never trust a program-level stack tag. Check the per-repo
  languages on the actual in-scope repos before deciding the fit.
- **When the payout table is hidden behind login,** the
  aggregator-published ceiling plus the last-paid date is enough to rank it.
  Verify the exact table at gate time, never before.
- **Gate outcome:** GO (proceed to step 3), PARK (record the reason and
  move on), or CONDITIONAL (record the condition that would unblock it).
  A parked program is not a failed scout — it is a scout that saved a
  first-pass slot.

### 3. Inventory the repo (read-only)

Clone shallow at the pinned commit. Do not run builds, tests, or any target
code. Run `scripts/inventory.sh` for the file list and lines-of-code by
language, and record the commit hash. Keep the workdir lean.

### 4. Invariant-first

Before reading code line by line, name the 3–5 things the system must get
right — a balance, an escrow's exits, a proof's validity, a finality binding.
For each invariant, trace **every** code path that can change it, file:line
per path. A lead is an (invariant, code path) pair. Start from the invariant
and work backwards to the code; do not read the repo top to bottom.

Write the invariant list in `LEADS.md` as seed leads.

**For DeFi targets, use this canonical checklist when naming the
invariants** — one checklist row per invariant, each becoming a lead seed
plus a stage-2 test sketch ("PROVEN iff …"). The checklist is read-only
here: the fuzzer and formal runs (Echidna, Medusa, Halmos, Forge) belong
to the first pass, not the scout. Do not write a lead whose "PROVEN iff"
is trivially true.

- **Token accounting (always required).** `totalSupply ==
  sum(balanceOf(all_holders))` — no spurious minting or burning.
  `reserve0 * reserve1 >= k` for constant-product AMMs — k never decreases
  except via fee accrual. `totalBorrow <= totalDeposit` for all lending
  pools — the protocol cannot lend out more than deposited.
  `sum(userShares) == totalShares` for yield vaults — share accounting is
  consistent.
- **Access control.** Only authorized roles can set oracle addresses, fee
  parameters, or pause state. `onlyOwner` / `onlyGovernance` functions
  cannot be called by arbitrary external accounts. Upgradeable proxy
  implementation slots cannot be modified except through the upgrade
  pathway.
- **Economic / oracle (highest-priority economic class).** A price used for
  collateral, borrowing, liquidation, minting, or redemption must reject or
  clamp a same-block spot price when `abs(spot - TWAP) / TWAP >
  maxDeviation`; no value-affecting path may silently fall back to the
  divergent spot. Within the protocol's configured manipulation budget, an
  atomic trade against a thin market cannot increase an account's
  borrowable value or liquidation proceeds by more than the attacker's net
  cost plus the configured safety margin — reject collateral whose
  observable depth cannot support the valuation notional. Absent external
  profit or loss, a deposit / reprice / redeem round trip across any
  supported asset must not return more value than entered after fees and
  rounding tolerance, and one manipulable component price must not move
  total NAV beyond its configured exposure and deviation caps. These are
  the 2026 incident shapes: Moonwell (2026-08-27), Lazy Summer
  (2026-07-06), Makina (2026-01-20), Edel (2026-07-01). Flash-loan
  callbacks cannot leave the protocol in a net-loss state after repayment,
  and liquidation proceeds must cover the borrowed amount plus protocol
  fee — no bad-debt accrual from liquidations.
- **Governance / timelock.** For every queued privileged operation,
  `executedAt - queuedAt >= max(delayAtQueue, protocolMinimumDelay)`.
  Changing the delay, executor, proposer, or role graph after queueing
  cannot accelerate that operation, and a delay change itself becomes
  effective only after the pre-change delay. A role or executor change
  cannot authorize its own proposal or execution; every privilege
  expansion must be queued and executed by the pre-change authority after
  the full pre-change delay. These are the 2026 shapes: Term Finance
  timelock-zeroing (2026-08-24), TOP (2026-06-26), BonkDAO (2026-07-26).
- **Rounding / precision.** Exercise zero-supply initialization, one-unit
  deposits / withdrawals, values immediately below and above every division
  boundary, and repeated dust operations. No non-zero asset input may mint
  zero shares unless the transaction reverts or the loss is explicitly
  bounded; no positive supply or assets may exist without corresponding
  claimable shares. A deposit / redeem or mint / withdraw round trip, with
  no external profit or loss, must return the starting economic value
  within the documented fee and rounding bound; splitting one operation
  into many dust-sized operations cannot improve that bound. (Dust /
  zero-supply class seen twice at Thetanuts, June 2026.)
- **Reentrancy.** Protocol state (balances, reserves, shares) after any
  external call must equal the state written before the call (checks-effects-
  interactions). No re-entrant call can increase the caller's balance beyond
  their pre-call entitlement.

### 5. Diff-first reading

For a follow-up / upgrade target, read the architecture diagram and the
PR / commit diff first and derive leads from the changed lines. For a first
pass, read the architecture doc and the entry points first, not the whole
repo.

### 6. LEADS.md (one row per lead)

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

### 7. Four-stage evidence chain (read-only form)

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

### 8. Two recurring test angles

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

### 9. The outsider lens

Hunt only what an outsider (not a key-holder, not an admin, not the deployer)
can trigger with direct impact on funds or state. Harm done by the program's
own key-holders is by-design unless the program says otherwise. Every lead
should name its attacker: who calls it, with what, and what moves.

### 10. Pattern library

`patterns/` holds condensed, testable pattern summaries — lending invariants
(`lending.md`) and vulnerability chains (`chains.md`). Each pattern gives the
bug class, the core idea in two or three sentences, and the exact test the
first-pass worker runs. Use them as a checklist against the invariant traces,
not as a substitute for reading the code.

**Index (author's local workspace — adapt the paths to your own).** Deeper
references for the same method live at
`~/workspace/hackenproof/refs/lending-bug-refs-2026-12-06.md` (lending bug
references) and
`~/workspace/hackenproof/refs/vuln-chains-verylazytech-2026-12-06.md`
(vulnerability chains). For non-EVM targets the invariant-first method is
the same but the pattern pointers differ — use the chain-specific scanner
skills (Solana and Substrate vulnerability scanners) as the pattern source
instead of `patterns/`.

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
   inventory (step 6) before spending time deepening it. Depth on a
   duplicate is wasted work; a duplicates-only scouting result is still a
   real answer — it says the published record already covers the ground.
4. **Already-combed repos.** If a known-lead inventory exists (prior
   LEADS.md, gate-checks, pattern refs), the scout's first deliverable is
   the comparison table (NEW vs KNOWN), not the leads table. Only after the
   comparison is done does the scout chase new angles — and the angles that
   pay are the ones the audits missed: invariant traces into code paths the
   reports never followed, and sibling-check mismatches between the checks
   the reports verified and the checks they did not.
5. **Scope-expansion re-scout.** When a known live program gains scope
   (new assets, new repos, a raised pool, a new chain — step 0's
   scope-change watch), re-scout the ADDED surface only, as a follow-up,
   not a full re-audit. The added scope gets the same payout-first check
   (step 2) as a new program before any code is read.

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
- Not a launcher. Finding a new program (step 0) or passing the payout
  gate (step 2) does not queue or launch a first pass on its own — that
  decision belongs to the user / queue owner.

## References

- Method shaped by a public $100k audit write-up (Alpenglow, 8 days) and by
  the author's own pre-open scouting runs. The patterns in `patterns/` cite
  their sources inline.
- v0.2 adds the bug-bounty dedup rules and the seven gaps found in a live
  test of the method on a heavily audited target (2 new leads, 5 items
  closed by reading alone).
- v0.3 adds program discovery (poll public listings newest-first, diff
  against a local known-state file, scope-change watch), the payout-first
  gate before code reading, and the DeFi invariant checklist in read-only
  form (token accounting, access control, oracle / NAV, governance /
  timelock, rounding, reentrancy — including the 2026 incident shapes).
- Templates: `templates/LEADS.md`, `templates/SCOUTING.md`.
- Scripts: `scripts/inventory.sh`, `scripts/pattern-grep.sh` — both read-only.
