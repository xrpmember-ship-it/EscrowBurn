# Follow-up review by OpenAI Codex of `52a8b31`

*Filing note, not part of the review: the reviewer gave this report to the repository owner as text on 2026-11-24 and did not commit it, as the request asked. The author's side filed it here. The wording is the reviewer's, unchanged. The request it answers is [FOLLOWUP-REVIEW-REQUEST-3.md](FOLLOWUP-REVIEW-REQUEST-3.md).*

Model: OpenAI Codex (GPT-6)  
Date: 2026-11-24  
Code reviewed: `52a8b310b6ec307d24b7bb47e2ce61819e204a11`  
Materials: Repository, fetched fresh from GitHub; no attachments.

**The production change is correct. I found no reachable transaction whose result changes because of the new condition, and no new production-code defect.** Gemini’s first finding is valid defensive hardening, its second identifies a real restriction of the unsupported SmartEscrow configuration, and its third is a misreading.

There is **one low-severity documentation finding**: the proposal’s testing-history paragraph was not fully updated. Broader validation of the final code remains outstanding.

I reviewed documentation at `1cfc1b0698e9745f75b6243125fae61c9d67decc`, after the history rewrite. I verified the three-file incremental diff against freshly retrieved old and new source, and the numbered source pack against the pinned code and upstream base. **I did not change, commit or push any repository file.**

**1. Item-by-item results**

| # | Item | Verdict | Reason |
|---|---|---|---|
| 1 | New condition and execution paths | Correct | The success requirement implements G1 fully, and the transaction engine does not present a retained burn to the invariant with a failed result. |
| 2 | No currently reachable outcome changes | Correct | I found no transaction produced by the inspected engine whose result differs between `22a38a2` and `52a8b31`; the changed outcome requires an artificially inconsistent failed-transaction state. |
| 3 | Four invariant cases and condition-removed run | Correct | The initial result reaches the checker correctly, passing checks preserve `tecNO_PERMISSION`, and the six logged failures match the two rejecting cases. |
| 4 | Gas restrictions, documentation and added test | Correct | The proposal describes the three relevant preclaim checks accurately, and the added test exercises the voted-limit refusal; runtime-disabled refusal remains explicitly untested. |
| 5 | Alleged duplicate helper overloads | Correct rebuttal | Both the source and supplied diff distinguish `AccountID const&` from `Account const&`; there is no duplicate signature. |
| 6 | Gemini’s “checked and found correct” list | Partly correct | Its principal conclusions agree with the repaired implementation, but several blanket statements omit previously identified limitations and the SmartEscrow exception identified by Gemini itself. |
| 7 | Evidence statement in §7.17 | Correct, with provenance limits | It separates current unit-test results from `dd183c5` integration, sanitizer, coverage and CI evidence, although I did not independently reproduce the runs or authenticate the binaries. |
| 8 | Anything else in the changed code or text | Partly correct | I found no additional code defect, but proposal §7 still describes four follow-up commits while later text and the repository establish five. |

**Execution-path analysis**

The condition in [InvariantCheck.cpp:240](https://github.com/xrpmember-ship-it/EscrowBurn/blob/52a8b310b6ec307d24b7bb47e2ce61819e204a11/src/libxrpl/tx/invariants/InvariantCheck.cpp#L240) permits the additional destruction only for `EscrowFinish` with `tesSUCCESS`. The existing `burnedEscrowDrops_ != 0` rejection also rejects a failed finish that delivers the principal instead of destroying it. This addresses both forms of G1.

The relevant paths through `Transactor::operator()` are:

- **Successful burn:** `burnEscrow` destroys the principal, erases the escrow and returns `tesSUCCESS`. That is the result passed to the first invariant check.
- **Failure before burning:** Credential or condition failures do not reach the destruction. A fee-claiming failure is reset before invariants.
- **Success subsequently changed to `tecOVERSIZE`:** The engine resets the tentative changes before checking invariants, restoring the escrow and discarding its destruction accumulator.
- **Persistent effects of a `tec`:** The engine can reapply selected offer, NFT-offer, trust-line and credential deletions after resetting. It does not reapply escrow deletions.
- **First invariant failure:** All checkers in that pass receive the original result. If the pass fails, the engine resets before the second, protocol-only pass. That pass normally receives `tecINVARIANT_FAILED` with the burn already removed and `B = 0`.
- **Other result families:** No normal production path feeds a `tem`, `tef`, `tel` or `ter` result into `finalize`. The engine’s application checks exclude them, and the invariant runner asserts a success-or-`tec` input.

These conclusions follow from [Transactor.cpp](https://github.com/xrpmember-ship-it/EscrowBurn/blob/52a8b310b6ec307d24b7bb47e2ce61819e204a11/src/libxrpl/tx/Transactor.cpp#L1470), including reset and both invariant passes.

The author’s shorthand that failed changes are discarded is therefore correct **for the burn**. It should not be interpreted as saying failed transactions have no persistent effects: fees, sequence/ticket consumption and permitted cleanup remain.

**Batch**

In every mode, an executed inner finish is checked as **that inner `EscrowFinish`, with its own result and zero inner fee**. It is not checked as the outer `Batch`, and the outer result does not replace its result.

| Mode | What happens after the inner checks |
|---|---|
| `tfIndependent` | Processing continues; applicable inner effects are retained. |
| `tfAllOrNothing` | Any non-success discards the entire inner batch view, including earlier successful burns. |
| `tfUntilFailure` | Processing stops at the first non-success; preceding successful burns remain, together with applicable effects of the failing transaction. |
| `tfOnlyOne` | Processing stops at the first success; earlier applicable `tec` effects can remain. |

A successful burn later discarded by all-or-nothing processing is **not** rechecked as a failed burn. The temporary view is discarded. The outer Batch’s invariant check precedes inner execution.

**Simulation**

`simulate` uses `TapDryRun` and the same invariant processing. A simulated successful finish still reaches the checker with `tesSUCCESS`; `applied = false` is returned afterward and does not turn that result into failure. Dry-run application produces metadata without committing the state.

This implementation already rejects outer Batch simulation and top-level transactions carrying the inner-Batch flag. Those restrictions are unchanged.

**Outcome comparison**

I cannot name a reachable transaction with a different result between these commits, because I found none.

The demonstrably different input is synthetic: an amendment-enabled `EscrowFinish`, supplied to the invariant checker with `tecNO_PERMISSION`, after deleting a target without crediting its principal. Previously the checker accepted that inconsistent state; now it rejects it. That establishes useful defense in depth, not a previously reachable failed burn.

**Invariant tests and the mutation log**

The four added rows correctly exercise:

| Input state, all with `tecNO_PERMISSION` | Expected checker results |
|---|---|
| Enabled amendment; target removed; principal destroyed | `tecINVARIANT_FAILED`, then `tefINVARIANT_FAILED` |
| Enabled amendment; target removed; principal delivered | `tecINVARIANT_FAILED`, then `tefINVARIANT_FAILED` |
| Ordinary escrow removed and principal delivered | `tecNO_PERMISSION` on both checks |
| Listed escrow delivered with amendment disabled | `tecNO_PERMISSION` on both checks |

The harness explicitly initializes `terActual` from `initialResult` and passes it to `checkInvariants`. Its `ApplyContext` having a successful preclaim result does not override that supplied checker argument.

The runner returns its input unchanged when all invariants pass. Consequently, expecting `tesSUCCESS` for the two passing `tec` cases would have been wrong; `{c.result, c.result}` is correct.

The harness deliberately checks the same manipulated view twice. Its `tec`-then-`tef` expectations test enforcement and escalation; they do **not** represent production’s intervening reset.

The condition-removed log supports §7.17:

- The destruction row contributes four failures: two wrong returned results and two missing expected diagnostic matches.
- The delivery row contributes two diagnostic failures; its result checks still pass because the existing supply equation rejects delivery.
- Total: **6 failures, 62 cases, 2,381 checks**.

The restored-condition total is two checks higher because the harness performs additional logging assertions when the checker changes the input result. The differing totals are therefore consistent with its implementation.

**Gas restrictions and Gemini’s other findings**

The three bytecode-related preclaim checks are correctly described:

1. Missing `Gas` → `tefBYTECODE_NOT_INCLUDED`.
2. `fees.gasLimit == 0` → `tefTEMP_DISABLED`.
3. Requested gas above the voted limit → `tefEXCEEDS_LIMIT`.

These are the three relevant **preclaim** checks, not an exhaustive description of Gas validation: preflight also rejects zero gas and gas above the protocol ceiling.

The added test uses voted limit plus one, first verifies that this remains within the protocol ceiling, supplies the corresponding fee, expects `tefEXCEEDS_LIMIT`, and checks escrow preservation. It tests the stated restriction. It does not test the runtime-disabled case, which the report correctly acknowledges.

Leaving production code unchanged is defensible while `SmartEscrow` remains `Supported::No`. The choice of whether burns should bypass those checks is correctly recorded for reconsideration before support.

For G3, the new helper takes `AccountID const& from`; the existing overload takes `Account const& from` and forwards using `from.id()`. This is clear in both the actual files and `CODE-CHANGE-22a38a2.diff`. The author’s rebuttal is correct.

**Comparison with my previous three rounds**

There is no contradiction between Gemini finding the repaired credential handling and strengthened tests correct at `22a38a2`, and my earlier findings against older commits. Those defects and weaknesses had been addressed.

However, its broad conclusions require these qualifications:

- **G1 is a valid additional finding I did not raise previously.** Closing my earlier findings did not establish that no further defensive improvement existed.
- **SmartEscrow restrictions were already identified in my original review**, under “Other features” and “Specification against code.” Gemini’s description that only a withheld condition can prevent a future target’s burn needs the unsupported-SmartEscrow qualification established by its own G2.
- **“Other features … interact cleanly” is too broad without qualifications.** My prior review expressly recorded SmartEscrow’s different credential/condition precedence and the lack of Batch simulation.
- **The supply invariant checks entry-value deltas, not the destruction accumulator or ledger header directly.** The implementation calls `destroyXRP`, and separate supply assertions matter; the invariant equation alone is not proof of header correctness.
- **The tests retain accepted scope limits**, including synthetic token fixtures and deferred larger-bytecode reserve coverage. “Assert what their names claim” should not imply exhaustive integration coverage.

These qualifications do not reopen the resolved production findings.

**Evidence on `52a8b31`**

The supplied logs corroborate:

| Run | Stock | Assertions-enabled variant |
|---|---:|---:|
| `xrpld --unittest` suites / cases | 258 / 5,404 | 258 / 5,404 |
| Checks | 1,305,275 | 1,305,272 |
| Failures | 0 | 0 |
| `xrpl_tests` passed / skipped | 1,225 / 1 | 1,225 / 1 |

Both separate-test logs also report **three disabled tests**. Section 7.16’s definition of “every unit test,” incorporated by §7.17, excludes upstream manual suites and disabled tests.

Section 7.17 correctly attributes network, randomized, sanitizer, coverage and CI-rehearsal results to **`dd183c5`**, before both the credential-expiration addition and this result condition. The condition-removed run is explicitly a modified build, not an unmodified `52a8b31` run.

Formatting, style, static-analysis results, binary identities and build configurations remain author-reported rather than independently reproduced here.

**2. New findings**

**N1 — Low: proposal §7 has an outdated testing-history paragraph.**

- **Location:** [PROPOSAL-EscrowBurn.md:294](https://github.com/xrpmember-ship-it/EscrowBurn/blob/escrowburn-docs/PROPOSAL-EscrowBurn.md#L294).
- **Trigger/state:** Reading the current proposal’s testing summary after `52a8b31`.
- **Issue:** It says “Four further commits followed,” describes only those four, and says unit tests were repeated on each of four. Line 301 correctly says five; the preceding summary omits the new production invariant change.
- **Impact:** Internal inconsistency in the proposal’s account of which implementation was tested; the detailed test report itself makes the distinction correctly.
- **Confidence:** High.
- **Suggested fix:** Update that paragraph to name `dd183c5`, describe all five follow-ups, and include the success-result condition as the second production behavior change since that baseline. Preserve the statement that broader tests were not repeated.

**No new production-code finding. No production-code correction is requested by this review.**

**3. What I could not check**

- I did not compile or execute `xrpld`, independently rerun the tests, or reproduce the condition-removed experiment.
- I did not independently authenticate the reported binaries, hashes or log provenance.
- Final-commit network, randomized, sanitizer, coverage and cross-compiler/CI validation remains unperformed in the supplied evidence.
- I did not independently exercise runtime-disabled SmartEscrow, deferred larger-bytecode cases, or full token bookkeeping in synthetic fixtures.
- I did not perform a fresh mainnet escrow inventory or repeat the earlier external account-list verification.
