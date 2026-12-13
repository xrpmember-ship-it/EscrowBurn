# Final Codex follow-up review of EscrowBurn at 22a38a2

Date: 2026-11-22. Reviewer: OpenAI Codex.

Code reviewed: `22a38a2f2cf2dfd6bd6402396888047c15b22074`.
Documents reviewed: `ad74bc5f69fd531c069c9068e2479003d45add25`.

## Final disposition

**My review is complete. All six original findings and the subsequent follow-up items are closed within the reviewed scope. I found no new actionable defect and have no further code or documentation changes to request.**

The only outstanding items are validation gaps: final-commit network, randomized, sanitizer and cross-compiler testing. Earlier results from `dd183c5` must remain distinguished from testing of the final implementation.

I independently inspected the source changes and supplied test logs, but **did not compile or execute xrpld myself**. Closing the review findings does not mean those unperformed checks have passed.

## 1. Item-by-item result

| Item | Status | Assessment |
|---|---|---|
| Required: strengthen Batch rollback test | Closed | The independent-mode control verifies tesSUCCESS, tecNO_TARGET, escrow deletion and exact principal destruction before the separate all-or-nothing rollback check. |
| Required: correct fee-payer wording | Closed | Proposal section 4.3.3 preserves normal fee selection, including sponsorship and delegation. |
| Required: correct first-use validation wording | Closed | Proposal section 9 includes classification of refused finishes/cancellations and invariant checking. |
| Suggested: expired credential inside Batch | Closed | Independent and all-or-nothing modes assert the appropriate escrow, credential and supply outcomes. |
| Suggested: standalone directory and supply assertions | Closed | The test checks both escrow directory memberships, OwnerCount, credential deletion and an exact fee-only supply reduction. |
| Suggested: include sponsorship funds in totalXrp | Closed | The helper counts ltSPONSORSHIP.sfFeeAmount, matching the entry types counted by XRPNotCreated. |
| Suggested: document and test error precedence | Closed | The comment, proposal and regression specify crypto-condition failure before expiration cleanup, with SmartEscrow explicitly deferred for reconsideration. |
| Additional: ticket case | Closed | The test uses an actual ticket and checks the separate sender-ticket and escrow-owner count reductions. |
| Additional: delegation case | Closed | The test establishes delegation permission, submits through the delegate path, and checks escrow removal, aggregate fee payment and no destination credit. |
| Distinguish final-commit evidence from earlier results | Closed | The response and section 7.16 distinguish current unit-test evidence from network, randomized, sanitizer and CI results belonging to dd183c5. |

### Batch rollback

In [testBatchRollback, lines 565 onward](https://github.com/xrpmember-ship-it/EscrowBurn/blob/22a38a2f2cf2dfd6bd6402396888047c15b22074/src/test/app/EscrowBurn_test.cpp#L565), the independent-mode control fails if the first transaction does not successfully burn: it checks its recorded result, escrow absence, and exact supply reduction.

The all-or-nothing run starts from a fresh copy of the same initial ledger and checks that neither inner transaction survives, the escrow and owner count are restored, and only the outer fee leaves supply.

The recorded inner results come from the independent-mode control, not from an execution trace inside the rolled-back run. I accept this approach alongside the inspected engine code: both modes use the same inner application path, with the mode deciding whether to retain or discard its results.

### Expired credential inside all-or-nothing Batch

Keeping the expired credential is the correct expectation.

The engine first reapplies credential deletion as a persistent effect of the inner tecEXPIRED. That effect is still contained within the Batch's temporary view. When all-or-nothing processing rejects the batch's inner results, it discards that view, including the earlier burn and the credential deletion.

The [new test](https://github.com/xrpmember-ship-it/EscrowBurn/blob/22a38a2f2cf2dfd6bd6402396888047c15b22074/src/test/app/EscrowBurn_test.cpp#L652) distinguishes:

| Outcome | Independent | All-or-nothing |
|---|---|---|
| First escrow | Burned | Preserved |
| Second escrow | Preserved | Preserved |
| Expired credential | Removed | Preserved |
| Supply reduction | First escrow's principal plus outer fee | Outer fee only |

### Check-order comment and authorization helpers

The [comment in burnEscrow](https://github.com/xrpmember-ship-it/EscrowBurn/blob/22a38a2f2cf2dfd6bd6402396888047c15b22074/src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp#L329) accurately describes the relevant ordering:

- Burn: crypto-condition first, then credential expiration.
- Ordinary finish without SmartEscrow: crypto-condition precedes credential expiration.
- Ordinary finish with SmartEscrow: destination/credential checks precede the crypto-condition.

The combined-error case verifies tecCRYPTOCONDITION_ERROR and preservation of the expired credential. Recording the SmartEscrow difference as a future decision is appropriate while that amendment remains unsupported.

The ticket and delegation helpers support the test's claims: ticket use sets the ticket sequence, and the test environment selects the delegate for signing when the Delegate field is present.

## 2. New findings

**None requiring correction in the reviewed change.**

Independently verified:

- The supplied follow-up diff exactly reproduces both changed repository files.
- The only production-source change consists of seven comment lines.
- Removing those comments restores EscrowFinish.cpp at 8f28b0f byte-for-byte.
- All six numbered source-pack sections match the pinned source/base.
- Previously inspected supporting files match the new commit's repository blobs.

The supplied object-comparison script and log are consistent with identical compiled output after removing debug information. I did not independently rebuild those objects.

### Test evidence checked

The supplied logs corroborate:

| Test | Stock build | Assertions-enabled variant |
|---|---|---|
| xrpld --unittest | 258 suites; 5,404 cases; 0 failures | 258 suites; 5,404 cases; 0 failures |
| Checks | 1,305,165 | 1,305,162 |
| xrpl_tests | 1,225 passed; 1 skipped | 1,225 passed; 1 skipped |

Both separate-test summaries also report three disabled tests. “Every unit test” therefore means every enabled test selected by those runs.

The distinction from dd183c5 is correct: its network, randomized, sanitizer, coverage and CI-rehearsal results predate the expiration-check addition. They do not establish that those checks were rerun against the final implementation. Formatting/style/static-analysis runs remain author-reported; I did not independently execute them.

## 3. What I could not check

- I did not compile or run xrpld, rerun these tests, or reproduce the object comparison.
- I did not independently verify binary hashes or prove that the supplied logs were generated by those binaries.
- Final-commit network, randomized, sanitizer and cross-compiler validation remains outstanding.
- The accepted deferred cases remain: bytecode over 500 bytes while SmartEscrow is unsupported, and full token bookkeeping in the synthetic token fixtures.

There are no further code or documentation changes requested by this review.
