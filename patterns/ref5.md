# The two recurring test angles (REF #5)

Two bug classes that keep reappearing across audits. Apply both to every
target during scouting; they catch whole families, not single lines. Written
in our own words from the pattern's public description — a state machine
that forgets, and a pair of checks that disagree.

## Angle A — Orphaned / stale state across transitions

**The shape.** A piece of state is written by one path and read by another.
A transition — upgrade, migration, mode switch, parameter change, channel
close, submission truncation — turns the reader off while the writer stays
on (or the reverse). The state goes stale, accumulates, or is read after it
stopped meaning anything.

**How to hunt it (scouting).**

1. Enumerate every state variable in the in-scope contracts.
2. For each one, list its writer paths and its reader paths (file:line).
3. Flag the mismatches:
   - written by one path, never read by the main logic;
   - written after the reader stopped reading (e.g. set once, then the
     install window closes and a later honest value is ignored);
   - never cleared after the lifecycle it belonged to ends (close, exit,
     finalization) — so a later operation reads a dead value;
   - a set-once value installed by the *first* caller, permanent afterwards,
     with no rotation or revocation path.
4. Record each mismatch as a lead with the writer, the reader, and the
   transition that separates them.

**What the first-pass worker must prove.** Not just that the state is stale —
that the staleness has an end-to-end effect: funds moved to the wrong party,
an honest operation rejected, or the system stuck with no recovery. A
reproduction on a live local instance that confirms accumulation plus
retained-until-restart behaviour is the minimum.

## Angle B — Sibling checks with mismatched strictness (+ poisoned reference)

**The shape.** Two validations guard the same input, but with different
strictness: one checks length / count, the other checks only the endpoint /
ID (or one checks on-chain, the other only in the off-chain circuit, or vice
versa). The weaker check is the test angle — feed it truncated, shortened,
or otherwise minimal input and see what it accepts.

**How to hunt it (scouting).**

1. List all validation pairs on the same input: on-chain check vs circuit
   constraint, L1 check vs satellite check, length check vs endpoint check.
2. For each pair, record both sides with file:line and mark ALIGNED or
   NEEDS VERIFICATION.
3. Where one side is weaker, the lead is: "feed the weaker check the
   truncated input; does the stronger side catch it, or does the pair
   disagree?"

**The poisoned-reference half.** A reference (a hash, a commitment, a
verifier key, a pinned constant) that the system trusts can itself be the
weak link: if the reference is substitutable — a verifier key that is not
pinned to its constant, a commitment computed from caller-supplied padding,
a proof hash that is stored but never validated — then the check that
depends on it verifies the attacker's data instead of the system's. When
scouting, list every trusted reference and ask: what pins it, and what
happens if it is swapped?

**What the first-pass worker must prove.** The FULL chain, not just
acceptance: the weakened input is accepted **and** honest data is rejected
(or funds move, or recovery stalls). Acceptance alone is UNPROVEN.
