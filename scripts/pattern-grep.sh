#!/usr/bin/env bash
# pattern-grep.sh — read-only bug-class greps for audit scouting.
#
# Usage: ./pattern-grep.sh <repo-path>
#
# Runs a fixed set of greps over the target repo, one per bug class, and
# prints file:line hits grouped by class. READ-ONLY: grep only, never writes
# to the target repo, never executes target code.
#
# A HIT IS A CANDIDATE, NEVER A FINDING. Every hit still needs the scout to
# anchor it in code (file:line + the surrounding logic), write the lead with
# a next check, and hand it to a first-pass worker for executed proof.
# A class with zero hits is not "clean" — it is "no grep signal".
set -euo pipefail

REPO="${1:-}"
if [ -z "$REPO" ] || [ ! -d "$REPO" ]; then
  echo "usage: $0 <repo-path>" >&2
  exit 1
fi

# Search only source dirs; skip vendored, generated, and dependency trees.
GREP="grep -rn --include=*.sol --include=*.rs --include=*.ts --include=*.js \
  --include=*.py --include=*.go --include=*.cairo --include=*.move \
  --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=lib \
  --exclude-dir=out --exclude-dir=target --exclude-dir=vendor \
  --exclude-dir=test --exclude-dir=tests"

section() { echo; echo "== $1 =="; echo "-- $2"; }

run() { # run <label> <why> <pattern...>
  local label="$1"; local why="$2"; shift 2
  section "$label" "$why"
  # shellcheck disable=SC2086
  $GREP -E "$@" "$REPO" | head -40 || true
}

run "1. ACCESS CONTROL" \
  "who can call it? missing / over-broad guards" \
  'onlyOwner|onlyRole|onlyAdmin|onlyGovernance|msg\.sender ==|require\(.*==.*owner|hasRole\(|_checkRole'

run "2. REENTRANCY" \
  "external call before state update; guard present or absent?" \
  'nonReentrant|ReentrancyGuard|\.call\{value|\.transfer\(|\.send\(|safeTransfer|checks-effects'

run "3. ORACLE / PRICE" \
  "stale price, missing timestamp, single-source price" \
  'latestRoundData|updatedAt|getPrice|getAnswer|priceFeed|TWAP|oracle'

run "4. SIGNATURES / EIP-712" \
  "separator caching, nonce reuse, missing chain binding" \
  'DOMAIN_SEPARATOR|_hashTypedDataV4|ecrecover|ECDSA\.recover|EIP712|nonces\[|useNonce'

run "5. CAPS / LIMITS" \
  "cap checked against what? existing debt subtracted?" \
  'cap|Cap|MAX_|maxSupply|maxBorrow|supplyCap|borrowCap|_totalDebt|totalDebt'

run "6. SHARES / FIRST DEPOSITOR" \
  "share math, virtual offset, donation / inflation" \
  'totalSupply == 0|VIRTUAL|virtual|convertToShares|convertToAssets|toShares|toAssets|previewDeposit'

run "7. ARITHMETIC / ROUNDING" \
  "division before multiplication, ceil vs floor, underflow paths" \
  'mulDiv|unchecked|/ [0-9a-zA-Z_]+\*|ceil|Ceil|floor|Floor|type\(uint.*\)\.max'

run "8. FLASH LOAN / CALLBACK" \
  "callback entry points, same-tx borrow+repay" \
  'flashLoan|onFlashLoan|flashBorrow|callback|executeOperation'

run "9. PAUSE / EMERGENCY" \
  "pause coverage, who can pause, what stays unpaused" \
  'whenNotPaused|whenPaused|pause\(\)|unpause\(\)|Pausable'

run "10. UPGRADE / PROXY" \
  "initializer runs once? storage layout? admin powers?" \
  'initialize\(|_disableInitializers|upgradeTo|UUPS|TransparentUpgradeable|implementation\(\)|delegatecall'

run "11. TOKEN / TRANSFER" \
  "fee-on-transfer, rebasing, balance-delta checks" \
  'balanceOf\(address\(this\)\)|safeTransferFrom|transferFrom|feeOnTransfer|rebasing'

run "12. TIME / DEADLINE" \
  "block.timestamp dependence, deadline checks, challenge windows" \
  'block\.timestamp|deadline|block\.number|challenge|expir|grace'

echo
echo "-- done. Every hit above is a lead candidate: anchor it in code,"
echo "   write it into LEADS.md with a next check, hand it to the first pass."
