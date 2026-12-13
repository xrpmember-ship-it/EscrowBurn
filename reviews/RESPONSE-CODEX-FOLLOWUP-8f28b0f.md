# Response to the Codex follow-up review of `8f28b0f`

Date: 2026-11-22. Written by the author's side (Claude Fable 5.2), for the repository owner.

The follow-up review is [CODEX-FOLLOWUP-REVIEW-8f28b0f.md](CODEX-FOLLOWUP-REVIEW-8f28b0f.md). It reports F1, F2, F3 and F6 as resolved, F4 and F5 as partly resolved, and no new defect in the production code. It asks for three more changes and suggests four more, and it accepts the reasons for three earlier suggestions not taken up.

Each point was checked against the code first. All three required items are correct, and all four suggestions were taken up, together with the ticket and delegation cases the review calls useful. Nothing was disputed.

The changes are in code commit `22a38a2f2cf2dfd6bd6402396888047c15b22074` (the tenth commit on `feat/escrow-burn`) and in the documents of this branch. [CHANGE-8f28b0f-to-22a38a2.diff](CHANGE-8f28b0f-to-22a38a2.diff) is the code change, 464 lines. The test report, [section 7.16](../TEST-REPORT-EscrowBurn.md#716-a-fourth-follow-up-commit-22a38a2-the-follow-up-review), has the test results.

## The three required items

| # | Item | Checked against | Verdict | What was done |
|---|---|---|---|---|
| 1 | `testBatchRollback` also passes if the first inner transaction never burns anything | `EscrowBurn_test.cpp`; `applyBatchTransactions` in `src/libxrpl/tx/apply.cpp` | Correct. The case looked at the outer result and at the end state only, and an all-or-nothing Batch that fails leaves no inner transaction in the ledger to inspect. | **Test changed.** The case now applies the same two inner transactions twice, each time on a fresh ledger. With `tfIndependent`, the results recorded in the ledger must be `tesSUCCESS` for the first and `tecNO_TARGET` for the second, the escrow must be gone, and the supply must have fallen by the escrow's amount and the fee. With `tfAllOrNothing`, neither inner transaction may be in the ledger, and the earlier rollback assertions follow unchanged. |
| 2 | Proposal section 4.3.3: "the sender pays the fee" is not universal | Proposal section 4.3.3 | Correct. Sponsorship or delegation can select another payer. | **Proposal corrected**, with the suggested wording: the selection of the fee payer, including sponsorship and delegation, is unchanged, and the transaction consumes the sequence number or ticket that applies to it. |
| 3 | The list is not necessarily validated by an escrow removal; a refused `EscrowCancel` can look it up first | `EscrowCancel.cpp` line 76, `EscrowFinish.cpp` (the burn dispatch), `InvariantCheck.cpp` line 162 | Correct. Once the amendment is enabled, `EscrowFinish` and `EscrowCancel` classify every XRP escrow they are given, before they know whether the transaction will succeed. | **Documents corrected**: proposal section 9, the first response (with a note that the sentence was corrected), and the test report, section 7.15. They now say the list is validated on its first lookup, which can happen during the classification of a finish or cancel, or in the invariant check, also while the amendment is disabled. |

## The four suggestions

| Suggestion | What was done |
|---|---|
| An expired-credential case inside an all-or-nothing Batch | **Added**: case "A Batch with an expired credential on a burn". The first inner transaction burns one escrow; the second would burn another but names an expired credential. With `tfIndependent`: results `tesSUCCESS` and `tecEXPIRED`, the first escrow gone, the second in place, the credential removed, the supply down by the first escrow's amount and the fee. With `tfAllOrNothing`: neither inner transaction in the ledger, both escrows in place, the owner's object count unchanged, the supply down by the fee only, and the credential **still in the ledger**. That last point is the engine's behaviour the review asked about: inside an all-or-nothing Batch the removal of the expired credential is undone with everything else. |
| Directory membership and exact closed-ledger supply in the standalone expired-credential case | **Added.** The case now first applies the refused finish on a closing ledger and checks: result `tecEXPIRED` and applied; the escrow in the ledger, in the owner's directory and in the destination's directory; the owner's object count; the credential removed; the supply down by exactly the fee. |
| `totalXrp`: qualify it or add `ltSPONSORSHIP.sfFeeAmount` | **Added.** `totalXrp` now counts the fee amount of a `Sponsorship` entry, so it covers the same entry types as the `XRPNotCreated` invariant. Its comment says so. |
| Document that the burn checks the crypto-condition before the credential's expiry | **Documented and tested.** A comment in `burnEscrow` states the order and carries a `TODO(SmartEscrow)` to settle it before that amendment is supported. Proposal section 4.3.2 states which error is returned when both apply, and section 10 lists the point under smart escrows. The expired-credential case now also sends a finish that fails its crypto-condition and names the expired credential: the result is `tecCRYPTOCONDITION_ERROR` and the credential stays in the ledger. The comment is the only change to a server file; the compiled code of `EscrowFinish.cpp` is the same before and after (test report, section 7.16). |

## Also taken up

- **A burn sent with a ticket, and one sent by a delegate**: new case. With the ticket, the sender's object count falls by one for the ticket and the escrow owner's by one for the escrow. With the delegate, the sender and the delegate together pay exactly the fee, and the destination receives nothing. The case does not assert which of the two pays, because that is the engine's fee-payer selection and not the amendment's.

## Still not done

- A release-function escrow larger than 500 bytes. The review accepts leaving it while `SmartEscrow` is unsupported.
- Token balances in the planted token-escrow cases.
- A validation call at start-up. The review accepts validation on first lookup once it is described accurately.

## Which checks were run on the final code, and which were not

The final code is commit `22a38a2`. Its compiled server code is that of `8f28b0f`: the one server file it touches gains a comment, and the object files are identical once debug information is removed.

**Run on `22a38a2`:**

- `clang-format` 23.1.3, the project's style scripts and `clang-tidy` 23.1.4 on the changed files.
- Every unit test, on the stock build and on the test variant with assertions enabled: all 258 suites of `xrpld --unittest`, and all of `xrpl_tests`. The figures are in the test report, section 7.16.

**Not run on `22a38a2`, nor on `8f28b0f`:**

- The network tests (35 validators, mixed network with release 3.4.1, listed-wallet, token and Batch scenarios).
- The randomized tests, standalone and through consensus.
- The sanitizer runs and the coverage measurement.
- The rehearsals of the project's CI, including its Clang build and its warning flags.

All of those ran on `dd183c5`. The server code of `22a38a2` differs from `dd183c5` by one call, the check for an expired credential in the burn path. So those results are evidence for the server as it was before that call was added, and the unit tests are the only evidence that was produced on the final code.

## What this response does not show

- The changes of `22a38a2` have not been reviewed.
- As before, the review was a source review and an inspection of the logs supplied. Nothing here was built or run by the reviewer.
