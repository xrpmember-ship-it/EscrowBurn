# Response to the Gemini review of `22a38a2`

Date: 2026-11-24. Written by the author's side (Claude Fable 5.2), for the repository owner.

The review is [GEMINI-REVIEW-22a38a2.md](GEMINI-REVIEW-22a38a2.md). It reports no critical, high or medium defect and three low findings. Each was checked against the code before anything was changed. The first two are correct. The third is a misreading of the diff, which the reviewer itself suspected.

The first is addressed in code commit `52a8b310b6ec307d24b7bb47e2ce61819e204a11` (the eleventh commit on `feat/escrow-burn`), the second in the proposal and by one more check in the unit tests. The test report, [section 7.17](../TEST-REPORT-EscrowBurn.md#717-a-fifth-follow-up-commit-52a8b31-the-gemini-review), has the test results, and its [section 9.2](../TEST-REPORT-EscrowBurn.md#92-third-review-of-22a38a2) the summary of the review. The code change between the reviewed commit and the answer is [CHANGE-22a38a2-to-52a8b31.diff](CHANGE-22a38a2-to-52a8b31.diff), 179 lines.

## Finding by finding

| # | Finding | Checked against | Verdict | What was done |
|---|---|---|---|---|
| 1 | `XRPNotCreated::finalize` allows the destruction of a burn target's XRP for any `EscrowFinish` and does not look at the transaction's result. A defect that let a failed finish remove a burn target would pass. | `InvariantCheck.cpp` (`XRPNotCreated`), the rules for invariants at the top of `InvariantCheck.h`, `Transactor.cpp` (what happens to a failed transaction before the invariants run) | Correct, and rightly rated low. It cannot happen today: the server discards a failed transaction's changes before the invariants run, and what it applies again (expired offers, expired credentials, deleted trust lines) never touches an escrow. The invariant is the last defence against a defect elsewhere, though, and the header's rules ask that a state change be expected only of a transaction that succeeded. | **Code changed**, as the review suggests. With the amendment, the check allows the destruction only when the transaction is an `EscrowFinish` and its result is `tesSUCCESS`. A failed `EscrowFinish` that removed a burn target fails the invariant, like any other transaction that removes one. Four invariant cases were added. A build with the condition taken out fails the two that matter; with it, all pass. The proposal's sections 4.2.2 and 4.5 say "an `EscrowFinish` that succeeds". |
| 2 | With `SmartEscrow`, `EscrowFinish::preclaim` checks `Gas` before the burn is reached. A burn of an escrow with a release function is refused while the runtime is switched off by fee voting (`tefTEMP_DISABLED`) and when its gas is above the voted limit (`tefEXCEEDS_LIMIT`). The proposal named only the requirement to give `Gas`. | `EscrowFinish.cpp` (`preclaim`), `EscrowHelpers.h` (`isBytecodeExecutionDisabled`), `features.macro`, the proposal's section 4.3.2 | Correct. It cannot be reached on any network: `SmartEscrow` is registered as unsupported and cannot be enabled. The proposal was incomplete on the point. | **Proposal extended; code unchanged.** Section 4.3.2 now lists all three checks and says that such a burn can be held up while the runtime stays switched off. Section 10, item 6, names it as a point to settle before `SmartEscrow` is supported, next to the order of the credential and crypto-condition checks. The release-function unit test now also sends a finish with gas above the limit and expects `tefEXCEEDS_LIMIT` with the escrow left in place. |
| 3 | The diff seems to declare the test helper `cancel(AccountID const&, AccountID const&, std::uint32_t)` twice and to define two overloads with the same parameters. | `src/test/jtx/escrow.h` and `src/test/jtx/impl/escrow.cpp` at `22a38a2`; the file the reviewer was given | **Not a defect.** The two overloads differ in their second parameter: the new one takes `AccountID const& from`, the existing one `Account const& from`, and the existing one now calls the new one with `from.id()`. That is so in the branch and in the attached diff (lines 2233 and 2236 for the declarations, lines 2247 and 2260 for the definitions). The code would not compile otherwise, as the reviewer notes. | Nothing. |

## Why the code was changed for a low finding

Finding 1 changes no outcome on any network, and the review says so. It was taken up because the cost is one condition and the gain is that the invariant states the rule exactly: a burn target leaves the ledger only through an `EscrowFinish` that succeeded. The price is that the server code changed once more after the tests that ran on `dd183c5`.

## Why the code was not changed for finding 2

Exempting a burn from the `Gas` checks would be a decision about a feature that upstream has not finished. The burn path already carries a note of the same kind for the order of two other checks. Both now stand in the proposal's open questions, to be settled when `SmartEscrow` is made supportable.

## The review's "checked and found correct"

These statements were spot-checked and hold: `EscrowCancel` gains one gated check in `doApply`; the amendment is registered as supported and not voted for by default; the two running totals of the supply check are 128-bit; the list stops the server on an invalid or duplicate address. The line numbers the review cites match the files it was given.

## What this response does not show

- When this response was written, no reviewer had read `52a8b31`. The Codex reviewer has since: [CODEX-FOLLOWUP-REVIEW-52a8b31.md](CODEX-FOLLOWUP-REVIEW-52a8b31.md). Its diff against the reviewed commit is 179 lines.
- The network tests, the randomized tests, the sanitizer runs, the coverage measurement and the CI rehearsals ran on `dd183c5`. They were not repeated on `52a8b31`, whose server code differs from `dd183c5` in two places: the check for an expired credential on a burn, and the condition of finding 1. Every unit test was repeated (test report, section 7.17). Since this response was written, the network tests and the randomized tests have been repeated on `52a8b31` as well, on 2026-11-24 and 2026-11-25, and all passed (test report, section 7.18). The sanitizer runs, the coverage measurement and the CI rehearsals have not.
- The reviewer did not build or run the server, did not see the earlier reviews, and did not compare the account list with Ripple's published file. The second review made that comparison (test report, section 9.1).
