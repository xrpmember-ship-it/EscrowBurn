# Follow-up review by OpenAI Codex of `8f28b0f`

Date: 2026-11-22. The reviewer gave this report to the repository owner as a chat message and did not commit it. The author's side filed it here so that the record is complete. The wording is the reviewer's, unchanged; only the status table and the lists were put back into Markdown form.

The request it answers is [FOLLOWUP-REVIEW-REQUEST.md](FOLLOWUP-REVIEW-REQUEST.md). The response to it is [RESPONSE-CODEX-FOLLOWUP-8f28b0f.md](RESPONSE-CODEX-FOLLOWUP-8f28b0f.md).

---

I completed the follow-up review of 8f28b0f. The expired-credential production defect is fixed, and both original medium findings are resolved. No new production-code defect was identified.

Finding status:

| Finding | Status |
|---|---|
| F1 — Expired credentials | Resolved |
| F2 — Activation timing | Resolved |
| F3 — Test-fixture realism | Resolved within the stated test scope |
| F4 — Account-state wording | Partly resolved |
| F5 — First-use validation wording | Partly resolved |
| F6 — Token supply assertion | Resolved |

Please address these remaining items:

1. Strengthen testBatchRollback (EscrowBurn_test.cpp:531–576).
   Its assertions also pass if the first inner transaction never burns anything. ApplyTransactionResult::Success establishes outer application, not inner success. Verify that the first inner transaction returns tesSUCCESS and the second returns tecNO_TARGET, then retain the existing rollback assertions.
2. Correct proposal §4.3.3’s fee wording.
   “The sender pays the fee” is not universal: sponsorship or delegation can select another payer. Use wording such as:
   Normal fee-payer selection, including sponsorship and delegation, remains unchanged. The transaction consumes the applicable sequence number or ticket.
3. Correct proposal §9’s first-use description, including its repetitions in the response and test report.
   Validation is not necessarily triggered by an escrow removal. A rejected EscrowCancel can initialize the list during classification. Use:
   The list is validated on its first lookup, which can occur during finish/cancel classification or invariant checking, including while the amendment is disabled.

Please also consider these focused follow-ups:

- Add an expired-credential case inside an all-or-nothing Batch, asserting that credential cleanup, escrow state and principal destruction are rolled back appropriately. Generic burn rollback does not directly cover the engine’s special persistent-credential-deletion handling.
- Extend the standalone expired-credential test with directory-membership and exact closed-ledger supply assertions. Expect fee destruction, but no escrow-principal destruction.
- Qualify totalXrp as fixture-specific or add ltSPONSORSHIP.sfFeeAmount. Its current comparison is sound for the lifecycle fixture, but it is not a general ledger-supply calculator.
- Document the burn’s crypto-condition-before-expiration precedence. Ordinary finishing with hypothetical SmartEscrow enabled checks expiration first. Revisit this before SmartEscrow support.

Deferring >500-byte SmartEscrow tests is acceptable while the feature is unsupported. Dedicated delegation/ticket tests remain useful coverage additions. First-use list validation is acceptable once described accurately.

Run the relevant tests on the final commit and report exactly which broader checks were rerun. Preserve the distinction between earlier network/sanitizer results and evidence for the final code.

This follow-up was source review plus inspection of supplied logs; Codex did not independently build or execute xrpld.
