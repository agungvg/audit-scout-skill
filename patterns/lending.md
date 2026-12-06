# Pattern library — lending (condensed)

Fourteen lending bug patterns, each condensed to the core idea plus the exact
test a first-pass worker runs. These are **leads**, not findings: every one
still needs an executed proof against the real target. Severity comes from
proven impact, never from the pattern's reputation.

Sources are cited per pattern. The proof sketches are generic — adapt the
function and file names to the target.

## P-01 — EIP-712 domain separator must rebuild when chainId changes

- **Class:** signature replay (cross-chain / cross-contract / fork).
- **Core:** a signature is a bearer token — nothing binds it to a chain except
  the EIP-712 domain separator. If the separator is computed once in the
  constructor and cached, a fork (or a same-address deploy on another chain)
  makes signatures signed for chain A valid on chain B.
- **Test:** record `DOMAIN_SEPARATOR()` on chain A; change `vm.chainId` to a
  fresh chain; record it again; submit the chain-A signature. PROVEN iff the
  separator is unchanged or the old signature executes on the new chainId.

## P-02 — Interest-rate model: preview vs actual diverge, or the cap breaks at extremes

- **Class:** interest-rate model / preview–actual divergence.
- **Core:** stateful rate modules update state inside the execution path while
  the preview path is view-only. If the two disagree, a user is charged a rate
  nobody previewed — or the cap is enforced in preview but not in execution.
- **Test:** deploy each rate module; compare `_previewBorrowRate` against
  `_borrowRate` across utilization extremes (0%, 100%, just above the kink);
  assert the cap holds on the executed path.

## P-03 — Borrow/supply cap never subtracts existing debt

- **Class:** cap bypass.
- **Core:** a cap check that compares the *new* amount against the cap, but
  not `existing + new`, lets a borrower take the cap, then take it again.
- **Test:** borrow up to the cap, then borrow again; assert the second borrow
  reverts once `existing + new > cap`.

## P-04 — Full repayment underflows totalDebt and locks the last borrower

- **Class:** accounting underflow.
- **Core:** if repayment math rounds the remaining debt to a dust amount that
  can never reach exactly zero, the last borrower can never fully repay and
  the position is stuck.
- **Test:** borrow, accrue interest, repay in full; assert `totalDebt == 0`
  and the position closes. Try the smallest and largest loan sizes.

## P-05 — Pool donation / first-depositor share theft

- **Class:** share inflation.
- **Core:** the first depositor's shares set the exchange rate. Without a
  virtual offset (or with a too-small one), a donation before the first mint
  inflates the price per share and steals later depositors' value.
- **Test:** donate directly to the pool before any deposit; deposit as a
  second user; assert the second user's shares are worth what they deposited.

## P-06 — A collateral-lowering or debt-raising path with no health check at the end

- **Class:** missing invariant check (Euler-style enumeration).
- **Core:** every path that lowers collateral or raises debt must end with a
  health check. Enumerate all such paths; the one missing the check is the bug.
- **Test:** for each path, drive the account unhealthy through it and assert
  the call reverts.

## P-07 — Liquidation leaves the position LESS healthy

- **Class:** liquidation math.
- **Core:** if the liquidation bonus exceeds the remaining margin, the
  liquidation makes the position worse — the liquidator profits while the
  protocol's health degrades.
- **Test:** liquidate a barely-unhealthy position; assert health factor
  improves after the call.

## P-08 — 1-wei self-liquidation front-runs the next liquidation

- **Class:** liquidation griefing.
- **Core:** a dust self-liquidation can flip a flag, consume a one-shot
  allowance, or reset a timer so the real liquidation that follows behaves
  differently (or reverts).
- **Test:** self-liquidate 1 wei, then attempt a normal liquidation; assert
  the second behaves identically to a liquidation with no prior dust call.

## P-09 — Underwater liquidation overcharges the liquidator; bad debt stays in totalAssets

- **Class:** bad-debt accounting.
- **Core:** when collateral is worth less than the debt, the liquidator should
  not be charged the full debt — and the leftover bad debt must be written
  down, not left inflating `totalAssets` for remaining depositors.
- **Test:** liquidate a fully underwater position; assert the liquidator pays
  no more than the collateral value and `totalAssets` drops by the bad debt.

## P-10 — Flash-loan cap bypass

- **Class:** cap bypass via same-tx borrow+repay.
- **Core:** if the cap is checked on a balance that is restored within the
  same transaction, a flash loan borrows and repays without ever tripping it.
- **Test:** flash-borrow above the cap and repay in the same tx; assert the
  cap trips (or the design documents why it cannot).

## P-11 — Oracle-boundary real borrow (price 0 / 1 wei / max)

- **Class:** oracle boundary.
- **Core:** prices at the extremes (0, 1 wei, type max) are where the
  borrow math breaks — division by zero, infinite borrowing power, or a
  revert that locks the pool.
- **Test:** set the oracle to 0, 1, and max; attempt a borrow at each; assert
  sane behavior (revert with a clear error, or a bounded borrow).

## P-12 — Vault-share price as collateral

- **Class:** oracle / share-price manipulation (Cream, $130M).
- **Core:** a vault share price read live (`convertToAssets`) can be inflated
  by a donation or a flash loan, letting an attacker borrow against phantom
  collateral.
- **Test:** donate / flash-loan into the vault, then borrow against the
  inflated share price; assert the borrow is bounded by the pre-attack price.

## P-13 — Cached risk params / engine swap desync

- **Class:** stale config.
- **Core:** risk parameters (LTV, evaluator, liquidation engine) cached at
  deploy or swap time go stale when the source changes — the pool enforces
  yesterday's rules.
- **Test:** change the source parameter (or swap the engine), then execute a
  borrow/liquidation; assert the new value is the one enforced.

## P-14 — Thin-market oracle + unrealized profit as collateral

- **Class:** oracle manipulation (Mango, $114M).
- **Core:** an oracle fed by a thin market can be moved with a modest trade;
  if unrealized profit counts as collateral, the attacker borrows against
  profit that vanishes when the price reverts.
- **Test:** move the thin-market price, open a position, borrow against the
  unrealized profit; assert the borrow is capped by realized value.
