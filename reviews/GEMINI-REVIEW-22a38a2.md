# Gemini review of `22a38a2`

*Filing note, not part of the review: the reviewer had no access to the repository. It worked from attached files and delivered this report as text on 2026-11-24. The repository's author filed it here unchanged, apart from this note and the title. The reviewer was not given the folder `reviews/`. The response to it is [RESPONSE-GEMINI-REVIEW-22a38a2.md](RESPONSE-GEMINI-REVIEW-22a38a2.md).*

Model: Gemini
Date: 2026-11-24
Code commit reviewed: `22a38a2f2cf2dfd6bd6402396888047c15b22074` (base: `4d9c95720a323ab9d1618603ff2ccc301d41b105`)
Materials read: Attachments only (no repository access)

### Files read in full (as attachments)

* `CODE-CHANGE-22a38a2.diff.txt` (and identical `CODE-CHANGE-22a38a2.diff`)
* `FULL-SOURCE-22a38a2.txt`
* `FULL-SOURCE-8f28b0f.txt`
* `FULL-SOURCE-25b40bd.txt`
* `PROPOSAL-EscrowBurn.md`
* `ACCOUNT-EVIDENCE.md`
* `TEST-REPORT-EscrowBurn.md`
* `HANDOFF-EscrowBurn.md`
* `REVIEW-PROMPT.md`

The `reviews/` folder and upstream files outside `FULL-SOURCE-22a38a2.txt` were not attached and were not read.

---

## 1. Findings

No critical, high, or medium defects were found in the production consensus code.

### 1. `XRPNotCreated::finalize` does not check `isTesSuccess` before allowing burned escrow drops

* **Severity:** Low (defense in depth)
* **File and line:** `src/libxrpl/tx/invariants/InvariantCheck.cpp`, lines 214–250 (`FULL-SOURCE-22a38a2.txt`)
* **Trigger and effect:** `XRPNotCreated::finalize` leaves its `TER const` parameter unnamed and checks only `tx.getTxnType() == ttESCROW_FINISH`. If a future bug caused a *failed* `EscrowFinish` (e.g., returning a `tec` code) to still delete a burn-target escrow and destroy its XRP, `XRPNotCreated` would pass instead of catching the violation. This runs counter to the invariant contract in `InvariantCheck.h` lines 48–70.
* **Certainty:** High. Verified directly in `InvariantCheck.cpp` lines 214–253 and `InvariantCheck.h` lines 48–70.
* **Suggested fix:** Name the `TER const result` parameter in `XRPNotCreated::finalize` and require `tx.getTxnType() == ttESCROW_FINISH && isTesSuccess(result)` to allow `burned = burnedEscrowDrops_` (otherwise fail if `burnedEscrowDrops_ != 0`).

### 2. Under `SmartEscrow`, `EscrowFinish::preclaim` can still refuse a burn target when bytecode execution is disabled by fee voting

* **Severity:** Low (unreachable today; `SmartEscrow` is `Supported::No`)
* **File and line:** `src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp`, lines 204–229 (`FULL-SOURCE-22a38a2.txt`)
* **Trigger and effect:** If `featureSmartEscrow` is ever enabled and a listed account creates an XRP escrow carrying `sfBytecode`, `EscrowFinish::preclaim` enforces `isBytecodeExecutionDisabled(fees)` (`tefTEMP_DISABLED`) and `ctx.tx[sfGas] > fees.gasLimit` (`tefEXCEEDS_LIMIT`) before `doApply` is reached. Even though `burnEscrow` never runs the bytecode, a burn of such an escrow would be blocked while bytecode execution is disabled by fee voting. `PROPOSAL-EscrowBurn.md` section 4.3.2 states that the transaction must name its `Gas`, but does not mention `tefTEMP_DISABLED` or `tefEXCEEDS_LIMIT`.
* **Certainty:** High. Verified in `EscrowFinish.cpp` lines 204–229 and `PROPOSAL-EscrowBurn.md` section 4.3.2.
* **Suggested fix:** Either document that all `preclaim` gas/runtime checks still apply to burn targets under `SmartEscrow`, or revisit `preclaim` if/when `SmartEscrow` is made `Supported::Yes`.

### 3. Minor diff inconsistency in `src/test/jtx/escrow.h` and `src/test/jtx/impl/escrow.cpp`

* **Severity:** Low (test helper / diff artifact only)
* **File and line:** `CODE-CHANGE-22a38a2.diff.txt`, hunks for `src/test/jtx/escrow.h` and `src/test/jtx/impl/escrow.cpp`
* **Trigger and effect:** In the attached diff, `escrow.h` declares `cancel(AccountID const& account, AccountID const& from, std::uint32_t seq)` twice, and `escrow.cpp` defines two overloads with the same `AccountID const& from` parameter (one calling `from.id()`, which does not exist on `AccountID`). Because `TEST-REPORT-EscrowBurn.md` reports clean builds, the second overload in the actual repository is almost certainly `Account const& from`, and this appears to be a transcription/diff artifact in the attached file.
* **Certainty:** Medium (cannot verify against the git branch directly).
* **Suggested fix:** Verify `src/test/jtx/escrow.h` and `src/test/jtx/impl/escrow.cpp` on `feat/escrow-burn` to ensure the overload signatures are distinct (`AccountID const&` vs `Account const&`).

---

## 2. Checked and found correct

1. **Nothing changes while disabled or for other escrows:** Line-by-line comparison of `EscrowFinish.cpp` BEFORE and AFTER confirms that `preflight`, `preflightSigValidated`, `calculateBaseFee`, `preclaim`, and the entire non-burn path of `doApply` (including the extracted `checkEscrowCondition`) perform the exact same checks in the exact same order with the exact same result codes. `EscrowCancel.cpp` adds only a single gated check in `doApply`.
2. **The burn path:** `burnEscrow` keeps `checkEscrowCondition` and `cleanupExpiredCredentials`, skips `FinishAfter`, `CancelAfter`, destination existence, `verifyDepositPreauth`, and `sfBytecode` execution, removes the escrow from the owner directory and (if `sfDestinationNode` is present) the destination directory, releases reserve via `decreaseOwnerCountForObject`, calls `ctx.destroyXRP`, and erases the entry.
3. **Who can block or dodge a burn:** No party can block burning the 99 existing escrows or divert their XRP to any account. A listed owner can only create an unburnable (and uncancellable) future XRP escrow by attaching a `Condition` whose fulfillment is withheld, which is explicitly documented in `PROPOSAL-EscrowBurn.md` sections 5.7 and 10.
4. **The supply invariant:** `XRPNotCreated::visitEntry` accumulates `burnedEscrowDrops_` using `isBurnTargetEscrow(*before)` on `isDelete`, and `finalize` enforces `-drops_ == fee.drops() + burned` for `ttESCROW_FINISH` and rejects `burnedEscrowDrops_ != 0` for all other transaction types when `featureEscrowBurn` is enabled. No conflict with other invariant checkers in `InvariantCheck.cpp` was found.
5. **The account list:** All 20 addresses in `BurnedEscrowAccounts.cpp` match `src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp`, `PROPOSAL-EscrowBurn.md` section 4.1, and `ACCOUNT-EVIDENCE.md` section 3 (#01–#20) character for character. The list is decoded once into a function-local `static std::set<AccountID> const` on first use and aborts via `logicError` on any invalid or duplicate entry.
6. **Gating and registration:** `EscrowBurn` is registered at the top of `features.macro` as `XRPL_FEATURE(EscrowBurn, Supported::Yes, VoteBehavior::DefaultNo)`. Every consensus behavior change in `EscrowFinish.cpp`, `EscrowCancel.cpp`, and `InvariantCheck.cpp` is gated on `rules().enabled(featureEscrowBurn)`.
7. **Other features:** `Batch` (nested views and rollback), permission delegation, tickets, `Sponsor` (reserve accounting via `decreaseOwnerCountForObject`), token/MPT escrows (excluded by `isXRP`), credentials, and `simulate` all interact cleanly with `burnEscrow`.
8. **C++ correctness:** No undefined behavior, static initialization order hazards, unhandled exceptions, or integer overflow (`drops_` and `burnedEscrowDrops_` use `boost::multiprecision::int128_t`) were found in the changed code.
9. **The tests:** `EscrowBurn_test.cpp` and `BurnedEscrowAccounts.cpp` assert what their names claim, including `testLifecycle` (using real `Payment` and `EscrowCreate` to verify full ledger XRP conservation), `testBatchRollback` and `testBatchExpiredCredential` (checking both `tfIndependent` and `tfAllOrNothing`), and exact fee/supply checks.
10. **Specification against code:** Section 4 of `PROPOSAL-EscrowBurn.md` matches the implementation across burn-target criteria, skipped/retained failure conditions, state changes, `EscrowCancel`, `XRPNotCreated`, and activation boundary, aside from the two minor low-severity items in Findings 1 and 2.

---

## 3. Could not check

* **Earlier AI review (`reviews/`):** The `reviews/` folder was not attached, so I could not compare my findings against the earlier three-round review or check points it closed.
* **Live Ripple `xrp-ledger.toml`:** I do not have a raw URL fetcher to download `[https://ripple.com/.well-known/xrp-ledger.toml](https://ripple.com/.well-known/xrp-ledger.toml)` and independently verify its SHA-256 or contents against the 20 addresses.
* **Upstream files outside the review pack:** Helper implementations (`cleanupExpiredCredentials`, `decreaseOwnerCountForObject`, `calculateAdditionalReserve`, `EscrowEntryW`, `ApplyContext::destroyXRP`, `Batch` outer/inner dispatch) were not attached and were reasoned about from their interfaces and usage in `EscrowFinish.cpp` and `EscrowCancel.cpp`.
* **Compilation and execution:** I did not compile `xrpld`, run unit/network/sanitizer tests, or independently compute the amendment ID hash.
