# Independent Codex review of EscrowBurn at 25b40bd

Reviewed: 2026-11-22. Reviewer: OpenAI Codex. Requested by the repository owner as a separate review of Fable 5.2's implementation.

**Disposition: request changes before claiming specification compliance.** This review identifies **two medium and four low findings**: one reachable code/specification mismatch, one material activation-boundary documentation error, and four documentation or validation weaknesses. No critical or high defect was established in the inspected paths. This is a source review with independent static checks, **not** a runtime, consensus, or deployment safety certification.

Code: [25b40bd5781f66f3a149f826bd4a050086ae6c8d](https://github.com/xrpmember-ship-it/EscrowBurn/tree/25b40bd5781f66f3a149f826bd4a050086ae6c8d). Base: [4d9c95720a323ab9d1618603ff2ccc301d41b105](https://github.com/xrpmember-ship-it/EscrowBurn/tree/4d9c95720a323ab9d1618603ff2ccc301d41b105). Documents reviewed at `2e3c11237d5c3b3449d9eb6af94d1b2fc5e47e14`. Findings concern these snapshots; later edits need reassessment.

## Read inventory and method

The attached `Pasted markdown.md` supplied the review request, not implementation source. Implementation and documents were fetched from the repository. The changed code was read before consulting the author's test report. The numbered source pack was also compared mechanically against the actual pinned source files; all six sections matched.

| Material | Read status and source |
|---|---|
| `CODE-CHANGE-25b40bd.diff` | Full, documentation branch; includes all added source and test files and the changed test helpers/changelog |
| `review-pack/FULL-SOURCE-25b40bd.txt` | Full, documentation branch: complete before/after EscrowFinish, after EscrowCancel, invariant implementation/header, feature registry |
| All seven changed production source/header files; both new test files | Full, code branch at pinned commit, also available in the diff/source pack |
| `PROPOSAL-EscrowBurn.md`, `ACCOUNT-EVIDENCE.md` | Full, documentation branch |
| `HANDOFF-EscrowBurn.md` | Partial: implementation, architecture and review-relevant sections; not a full audit of build instructions/status history |
| `TEST-REPORT-EscrowBurn.md` | Partial: verdict, selected final-commit results, review/security and limitations sections; claims were not treated as independently reproduced evidence |
| Supporting files listed below | Full or partial as stated; repository code at pinned commit |
| Ripple's published TOML | Full HTTP download on review date, plus repository evidence copy; exact byte comparison and independent address decoding |

Supporting files read in full: `ApplyContext.cpp/.h`, `InvariantRunner.cpp`, `tx/apply.cpp`, `tx/applySteps.cpp`, `EscrowCreate.cpp`, `AccountRootHelpers.cpp`, `CredentialHelpers.cpp`, `SponsorshipInvariant.cpp`, `EscrowEntry.h`, `ApplyViewBase.cpp`, `OpenView.cpp`, `AccountID.cpp`, `Feature.cpp`, `Permissions.cpp`, RPC `Simulate.cpp`, and `basics/contract.cpp`.

Supporting files read selectively: `Transactor.cpp/.h` (authorization dispatch, execution, tickets, fee-only reset and invariant handling), `Batch.cpp` (preflight and execution handoff), `ApplyStateTable.cpp` (visitation, apply/deletion, destroyed-XRP propagation and account threading), `EscrowHelpers.h` (preclaim helpers and bytecode reserve calculation), `tokens.cpp` (relevant token helpers), `SponsorHelpers.cpp` (sponsor lookup), `SponsorshipTransfer.cpp` (apply), `Ledger.cpp` (construction/acceptance/rules refresh), `Change.cpp` (amendment application), `BuildLedger.cpp` (ledger build/acceptance), and `transactions.macro` (escrow declarations). Downloading a file was not counted as reading it.

[Verification script](verify_review.py) and [captured output](verification.txt) reproduce the source-pack, refactoring, address and amendment-ID checks. These are static checks, not C++ tests.

## 1. Findings

### F1 — Medium: the burn path skips expiration validation of supplied credentials

**Confidence: high; reachable by source trace, not yet reproduced in xrpld.**

**Locations:** [EscrowFinish.cpp:188–193, 324–366, 383–384, 406–424][finish]; supporting [CredentialHelpers.cpp:167–205, 404–436][credentials]. Test gap: [EscrowBurn_test.cpp:708–746][tests]. The EscrowFinish locations use the source-pack line numbers.

**Trigger:** Enable EscrowBurn and Credentials. Use an XRP escrow owned by a listed account, a valid funded submitting account, and an existing destination. The submitter supplies a `CredentialIDs` entry naming its own accepted credential that remains in the ledger but has expired relative to the parent close time. Make the escrow otherwise ordinarily finishable, with no condition, or supply a valid condition/fulfillment.

**Observed source behavior:** Preclaim calls `credentials::valid`, which checks existence, subject and acceptance, but explicitly leaves expiration to apply. Ordinary finishing subsequently calls `verifyDepositPreauth`, whose first step is `cleanupExpiredCredentials`, even if the destination does not require DepositAuth. The burn branch calls neither function. It succeeds, destroys the escrow principal, and leaves the expired credential in place; the corresponding ordinary finish returns `tecEXPIRED` and processes expired-credential cleanup without finishing the escrow.

This is broader than the intended DepositAuth exemption. Proposal §4.3.2 preserves checks on credentials named in the transaction; §10 also expressly describes expired credentials as refused. The new credential test covers unaccepted versus accepted credentials, but never advances past an expiration.

**Impact:** A transaction succeeds and irreversibly burns the targeted escrow where the stated specification requires failure. This does not demonstrate burning an unlisted escrow, stealing XRP, or allowing an otherwise unauthorized sender.

**Suggested fix:** In `burnEscrow`, after successful crypto-condition validation and before directory changes, invoke `cleanupExpiredCredentials(ctx.tx, ctx.view(), ctx.journal)` and return its error. Keep ordinary finishing unchanged. Add a regression with an accepted, expired credential, checking `tecEXPIRED`, preserved escrow/principal, correct fee and credential cleanup; also exercise rollback inside an all-or-nothing Batch. Explicitly document precedence when multiple faults coexist, particularly for the unsupported SmartEscrow configuration.

### F2 — Medium: the specification describes the activation boundary one ledger too early

**Confidence: high; source trace plus an internal contradiction in the proposal. This is a specification defect, not an observed disagreement between servers.**

**Locations:** proposal §4.6, activation-date row; feature guards in [EscrowFinish.cpp:383][finish], [EscrowCancel.cpp:76][cancel] and [InvariantCheck.cpp:236][invariant]. Supporting `Ledger.cpp:261–280, 324–379, 588–595`, `OpenView.cpp:107–115`, `Change.cpp:174–260`, and `BuildLedger.cpp:35–100`.

**Trigger:** Ledger N contains the successful amendment-enabling pseudo-transaction. A listed escrow has already passed FinishAfter, and a valid ordinary finish is included in N. Alternatively, use a valid cancellable target whose CancelAfter has passed.

**Actual behavior:** Ledger N is processed using inherited rules. Writing the amendment object does not replace the current processing view's rules. Rules are refreshed as the completed ledger becomes immutable, and govern the following ledger. Thus the finish in N can still pay normally, or a valid cancel can return principal; the EscrowBurn behavior governs N+1. A time-locked finish remains refused in N.

Proposal §4.6 instead says the rules apply “from the ledger in which the amendment is enabled.” Its own §7 activation account says a locked finish was refused through that ledger and burned afterwards. An implementer or operator relying on §4.6 can misidentify the last opportunity for a normal release.

**Suggested fix:** Define N as the ledger that records EnableAmendment, and state that the changed transaction rules apply when processing N+1. Preserve the normal amendment machinery; do not introduce a special mid-ledger switch. Add/identify an activation-boundary regression for a *mature* escrow and an already-cancellable escrow, as well as a locked one. No network boundary test was independently rerun here.

### F3 — Low: several planted unit-test states are not states EscrowCreate produces

**Confidence: high for the fixture discrepancies; their effect on undetected implementation defects is a validation risk, not a demonstrated production failure.**

**Locations:** [EscrowBurn_test.cpp:116–183, 624–631, 769–777, 930–937][tests], in the added-file diff hunk; supporting [EscrowCreate.cpp:169–179, 299–311, 366–367][create].

**Triggers and consequences:**

- `plantAccount` inserts 1,000 XRP without funding it from another ledger account, and `plantEscrow` inserts principal without debiting the owner. Absolute ledger-entry supply no longer reconciles to the header. Its comment that the account cannot be funded without its signature is incorrect: the payer signs a funding Payment.
- The cancellation and amendment-disabled fixtures set `FinishAfter == CancelAfter`. EscrowCreate rejects that ordering.
- The bytecode fixture has no CancelAfter, although EscrowCreate requires it. The fixture always increments OwnerCount by one, whereas a bytecode escrow over 500 bytes reserves more than one increment; that case is not exercised.
- The token fixtures do not establish the complete locked-token bookkeeping through real creation. A fabricated absent-destination fixture is not a demonstration of an actual create/delete-destination lifecycle.

These fixtures still usefully test local dispatch, directory removal and **supply deltas**. They should not alone support a claim of realistic full-lifecycle or absolute supply correctness. The author's report claims additional signed-wallet/network testing; its scripts and raw outcomes were not independently audited here.

**Suggested fix:** Retain explicitly labelled synthetic probes, and add normal Payment → EscrowCreate → Finish/Cancel scenarios. A test-only RegularKey on the actual listed AccountID can authorize realistic creations without changing the production list. Use valid timestamp ordering, correct sequence/reserve bookkeeping and actual token locks, and reconcile total ledger XRP to the header before and after the scenario.

### F4 — Low: §4.3.3's account-state promises are too absolute

**Confidence: high; ordinary engine effects, not evidence of erroneous principal delivery.**

**Locations:** proposal §4.3.3 and its related §4.7 liquid-balance statement; [EscrowFinish.cpp:353–363][finish]. Supporting `Transactor.cpp:805–848, 933–940`, `ApplyStateTable.cpp:163, 638–665`, `AccountRootHelpers.cpp:359` onward, and `EscrowHelpers.h:595–615`.

**Trigger/result:** A burn whose owner is also the destination necessarily modifies that destination AccountRoot's OwnerCount. If the owner submits and pays the fee, its XRP balance falls by the fee. If it spends a ticket, ticket deletion can reduce OwnerCount in addition to removing the escrow. Even a distinct uninvolved destination can have its previous-transaction fields threaded during closed-ledger metadata application. Sponsored escrows adjust sponsored/sponsoring counters. In a hypothetical enabled SmartEscrow configuration, 501 bytes of bytecode releases two reserve increments.

Consequently “destination account is not modified,” “owner's XRP balance is not modified,” and an unconditional “OwnerCount falls by one” do not accurately describe the complete transaction.

**Suggested fix:** State that **no account receives the escrow principal**, while ordinary fees, sequence/ticket consumption, sponsorship accounting and transaction threading still occur. Describe the escrow's reserve decrement separately from the transaction's other OwnerCount effects. Clarify §4.7 as no direct confiscation of liquid balances, rather than exemption from normal fees. Keep the existing engine bookkeeping.

### F5 — Low: invalid-list validation is lazy, not the claimed startup check

**Confidence: high about initialization timing; hypothetical bad-build trigger, not a defect in the current valid constants.**

**Locations:** [BurnedEscrowAccounts.cpp:40–69, 74–90][owners], added-file diff hunk; [InvariantCheck.cpp:162–163][invariant]; proposal §4.1 and especially §9 (“stops at start-up”).

**Trigger:** Build a modified binary with an invalid or duplicate address in the compiled table. The function-local static validates only on first helper use. No startup-validation call is added by this patch. The invalid binary can therefore reach normal operation before hitting the fail-stop check. Because invariant visitation classifies deleted escrows before its final amendment guard, first use can occur even while EscrowBurn is disabled.

The existing `logicError` path aborts rather than silently dropping an address, which is appropriate fail-stop behavior. The issue is its advertised timing. This is not a remotely supplied list, and the current 20 constants passed independent decoding.

**Suggested fix:** If refusal at startup is the requirement, call a validation/count entry point explicitly during startup after Base58 initialization and before processing ledgers. Otherwise correct the claim to “fails on first use” and decide whether that satisfies §4.1. Test invalid/duplicate variants in a subprocess; keep the list immutable and compiled in.

### F6 — Low: the token no-burn test accepts missing fee destruction or an increased supply header

**Confidence: high; assertion weakness, not a demonstrated server defect.**

**Location:** [EscrowBurn_test.cpp:489–498][tests], `expectTokenEscrowKept`, added-file diff hunk.

**Trigger/result:** The helper expects `tecNO_PERMISSION`, then checks that the escrow exists and that `header.drops >= dropsBefore - baseFee`. An unchanged header, or even an increased one, satisfies that inequality. The helper also does not assert `result.applied`. Therefore this assertion does not establish an exact fee-only supply delta for the rejected token finish.

**Suggested fix:** Assert the expected applied/fee-claim status, and exact header reduction by the actual fee charged for this funded fixture. Assert unchanged relevant locked-token balances as well as escrow existence. The stronger XRP `testSupply` checks elsewhere do not make this particular assertion exact.

## 2. Checked and found correct, with the limits of each check

1. **Amendment off and other escrows.** Read the full before/after EscrowFinish and complete diff. Independently extracted the original crypto-condition statements, checked them against the helper after parameter substitution, and reconstructed the ordinary function to the base after removing the two added includes, helpers and burn dispatch; it matches ignoring whitespace/line comments, including check order and result codes. The off-state invariant equation remains unchanged; F5 distinguishes lazy initialization work from transaction-result gating.

2. **Burn execution.** Traced preflight, preclaim, base-fee calculation and apply: the target branch skips both time locks, destination existence/DepositAuth and the unsupported release-function execution; it preserves condition/fulfillment validation and the usual fulfillment fee. Owner/destination directory removal, optional destination node, reserve/sponsor decrement and explicit `destroyXRP(Amount)` are consistent with the intended principal removal; F1 is the extra unintended omission, and F4 corrects the state-description overstatement.

3. **Blocking or evading a burn.** Targeting uses stored owner and XRP amount, not submitter or destination; no inspected branch allows a target to be paid instead or a listed owner's newly created XRP escrow to evade classification. A new conditional target with withheld fulfillment can remain unfinishable and uncancellable by design: it remains in total XRP supply until actually burned, so permanent illiquidity is not identical to reducing the supply header (also qualify proposal §5.7); this is not an escape into spendable XRP, and no way to add a condition to an existing escrow was identified in the paths read.

4. **Supply invariant.** Read complete invariant implementation/header plus entry visitation, resets and Batch application: B sums the pre-deletion XRP amount once per deleted target, widened arithmetic enforces `-D = F + B` for EscrowFinish and B=0 otherwise, and invariant failure discards business effects before fee-only rechecking. **Limit:** this equation audits entry deltas, not the destruction accumulator/header; deleting the escrow with no credit but omitting `destroyXRP` would not be caught by this invariant alone—current burn code does call it, and exact closed-ledger supply tests are independently necessary.

5. **Account list.** All 20 code literals match proposal §4.1, the wallet-number rows of ACCOUNT-EVIDENCE and Ripple's live [TOML](https://ripple.com/.well-known/xrp-ledger.toml), character for character and in order; historical “In list” flags in ACCOUNT-EVIDENCE describe the old list, not the current target set. Independent Base58/checksum decoding produced 20 distinct AccountIDs; the live download matched the repository evidence byte-for-byte, SHA-256 `0b86130a149e204ab917cb02a585c91418372cc265bef1c145fb5d88e6c5594a`; this establishes the published declaration, not cryptographic proof of ownership or a fresh mainnet balance audit.

6. **Gating and registration.** Finish, Cancel and the changed final invariant rule are guarded by `featureEscrowBurn`; the registry is Supported::Yes/DefaultNo and independent SHA512Half yields `9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90`. Deleted-target counting itself is ungated but not used in the old equation; F2 covers when inherited ledger rules take effect, and F5 the initialization distinction.

7. **Other features.** Batch applies each inner transaction through its own invariant check with inner type EscrowFinish and zero inner fee, while the outer pays; nested views carry destruction and are discarded on all-or-nothing failure, so the outer transaction does not misclassify B as a Batch burn. Delegation and tickets retain ordinary authorization/sequence handling; sponsorship uses existing counter helpers; IOU/MPT escrows are excluded by isXRP; credentials have F1; SmartEscrow is registered unsupported and still has preclaim Gas/voted-limit restrictions even though burn skips execution; simulate uses a temporary view and this implementation rejects outer Batch simulation—these are source traces, not independently executed integration tests.

8. **C++ correctness.** No new undefined behavior or reachable arithmetic overflow was identified in the changed code: local-static initialization is synchronized, the owner set is immutable, and invariant accumulators are widened before sums; valid XRP escrow amounts remain within the existing XRPAmount range. Base58 parsing and existing platform implementations were inspected only to the stated extent; this is not cross-compiler/sanitizer evidence, and lazy fail-stop timing is F5.

9. **Tests.** Read both new test files and modified test helpers; the suite covers core burn/no-burn, disabled amendment, condition, directories, supply, sponsorship and direct invariant cases, with useful exact supply checks in `testSupply`. F3/F6 limit fixture/assertion strength; the new suite lacks an accepted-expired-credential case, dedicated delegated/ticket finish cases, realistic absent-destination lifecycle, >500-byte reserve case, and direct fault/rollback coverage after destruction; broader network coverage claimed by the author is not independently certified here.

10. **Specification against code.** §4.1 targeting, §4.2 principal destruction, §4.3 field/condition requirements, §4.4 cancel ordering and §4.5 equations match the inspected implementation, subject to the findings and the header-invariant limit above. Identified wording/behavior differences are expired credentials (F1), state effects/reserve magnitude (F4), activation ledger (F2), lazy versus startup validation (F5/§9), and retained SmartEscrow preclaim restrictions beyond merely supplying Gas; the latter are inherited “all other failure conditions,” not a supported-network bypass.

## 3. Could not check / not established

- No C++ build, xrpld unit test, proposed regression, sanitizer run, live consensus network or binary differential test was executed for this review. “High confidence” above means source-supported, not reproduced in a server.
- No raw private-network logs, randomized-model implementation, test appendices, historical mainnet scan or binary hashes were audited end to end. The author's large passing-test counts remain **author-reported**, and do not independently settle F1.
- No real mainnet ledger replay or fresh confirmation of the claimed 99 escrows / 31.1 billion XRP was performed. Live external verification was limited to the published account TOML.
- No complete authorization/fee-system audit, exhaustive audit of all other transactors capable of modifying ledger objects, or complete token/WASM implementation audit was performed. The selected generic paths support the conclusions stated, not a whole-repository security assurance.
- `RawStateTable.cpp`, `Rules.cpp` and `BUILD.md` were fetched but not analyzed; they supply no evidence for this report. Unread portions of partial files are explicitly outside the inventory. No required changed implementation file was inaccessible.
- Cross-platform/compiler determinism, invalid-list process termination, every historical amendment combination, corrupted-directory failures, near-limit multi-burn arithmetic and actual activation-boundary scenarios require executable validation.
- First implementation follow-up: fix F1 and reproduce its regression; correct F2/F4/F5 wording or implementation as appropriate; then strengthen F3/F6 tests. A subsequent review should check the resulting diff and runtime evidence rather than treating this document as approval.

## Reproducing the independent static checks

Use Python 3.11+ and separate checkouts at the document, feature and base SHAs above:

```sh
python3 reviews/verify_review.py /path/to/docs /path/to/feature /path/to/base /path/to/fresh-ripple.toml
```

The last argument is optional and must be a fresh download of the official TOML for a current comparison. [verification.txt](verification.txt) records this review's successful run. These checks establish source identity and specified textual/data relationships; they do not prove C++ semantic equivalence or execute consensus rules.

[finish]: https://github.com/xrpmember-ship-it/EscrowBurn/blob/25b40bd5781f66f3a149f826bd4a050086ae6c8d/src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp
[cancel]: https://github.com/xrpmember-ship-it/EscrowBurn/blob/25b40bd5781f66f3a149f826bd4a050086ae6c8d/src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp
[invariant]: https://github.com/xrpmember-ship-it/EscrowBurn/blob/25b40bd5781f66f3a149f826bd4a050086ae6c8d/src/libxrpl/tx/invariants/InvariantCheck.cpp
[credentials]: https://github.com/xrpmember-ship-it/EscrowBurn/blob/25b40bd5781f66f3a149f826bd4a050086ae6c8d/src/libxrpl/ledger/helpers/CredentialHelpers.cpp
[tests]: https://github.com/xrpmember-ship-it/EscrowBurn/blob/25b40bd5781f66f3a149f826bd4a050086ae6c8d/src/test/app/EscrowBurn_test.cpp
[create]: https://github.com/xrpmember-ship-it/EscrowBurn/blob/25b40bd5781f66f3a149f826bd4a050086ae6c8d/src/libxrpl/tx/transactors/escrow/EscrowCreate.cpp
[owners]: https://github.com/xrpmember-ship-it/EscrowBurn/blob/25b40bd5781f66f3a149f826bd4a050086ae6c8d/src/libxrpl/protocol/BurnedEscrowAccounts.cpp
