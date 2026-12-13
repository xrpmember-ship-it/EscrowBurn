# Third follow-up: review of `52a8b31`, the change made after another reviewer's findings

Your review closed at commit `22a38a2` (`reviews/CODEX-FOLLOWUP-REVIEW-22a38a2.md`). Since then a different AI reviewer, Gemini, read `22a38a2` on its own, without your reports. It reported three low findings. One of them led to a change in consensus code: commit `52a8b310b6ec307d24b7bb47e2ce61819e204a11`, now the tip of `feat/escrow-burn`. No reviewer has read that commit.

This request is to review `52a8b31`, and to give your own judgement of the other reviewer's findings and of the answers to them. Rebut either side where you disagree.

As before, treat the author's documents as claims to check against the code. Treat the other reviewer's report the same way.

## Before you start

The history of the branch `escrowburn-docs` was rewritten once on 2026-11-22, after your last report, to correct the metadata of two commits. Contents are unchanged, but the commits have new hashes. Fetch the branch fresh from GitHub. Do not work from an older local copy, do not push from one, and never force-push.

## Materials

In the private GitHub repository `xrpmember-ship-it/EscrowBurn`, default branch `escrowburn-docs`, or attached under the same file names.

| Path | What it holds |
|---|---|
| `reviews/CHANGE-22a38a2-to-52a8b31.diff` | The code change to review: `52a8b31` against `22a38a2`, 179 lines, three files |
| `reviews/GEMINI-REVIEW-22a38a2.md` | The other reviewer's report |
| `reviews/RESPONSE-GEMINI-REVIEW-22a38a2.md` | The response to it, finding by finding |
| `CODE-CHANGE-52a8b31.diff` | The whole change against the upstream base at the new commit, 2,442 lines |
| `review-pack/FULL-SOURCE-52a8b31.txt` | The complete modified source files at the new commit, with line numbers |
| `PROPOSAL-EscrowBurn.md` | Sections 4.2.2, 4.3.2, 4.5 and 10 (item 6) changed |
| `TEST-REPORT-EscrowBurn.md`, sections 7.17 and 9.2 | What was changed, the test results on the new commit, and the summary of the other review |
| `private-network/logs-new-tests/unit-tests-52a8b31-*.log` | The logs of those runs, including one run of the suite with the new condition taken out |

The code is on branch `feat/escrow-burn`, whose tip is the new commit. The upstream base is `4d9c95720a323ab9d1618603ff2ccc301d41b105`.

## What the commit changes

With the amendment enabled, `XRPNotCreated::finalize` used to allow the destruction of a burn target's XRP whenever the transaction was an `EscrowFinish`. It now allows it only when the transaction is an `EscrowFinish` and its result is `tesSUCCESS`. A failed `EscrowFinish` that removed a burn target fails the invariant. The response claims that this changes the outcome of no transaction the server can produce today, because a failed transaction's changes are discarded before the invariants run.

## What to check

1. **The new condition.** Is it correct, and is it the whole of what the other reviewer's first finding asks for? Follow the result that reaches `finalize`:
   - Is there any path on which an `EscrowFinish` that really burned an escrow reaches the invariant check with a result other than `tesSUCCESS`? If there is one, this commit turns a working burn into `tecINVARIANT_FAILED`. Look at `Transactor::operator()`, at what it applies again after a `tec` result, and at the second invariant pass after a first failure.
   - Which transaction and which result does the invariant see for an `EscrowFinish` that is an inner transaction of a `Batch`, in each `Batch` mode?
   - Can a result that is neither `tes` nor `tec` reach `finalize`?
   - Does the `simulate` RPC or any dry-run path behave differently now?
2. **The claim that nothing changes today.** Is it right? Name any transaction whose result differs between `22a38a2` and `52a8b31`.
3. **The four new invariant cases** in `EscrowBurn_test.cpp`. Do they assert what the response says? Is the use of the harness's initial result sound, and are the expected results of a passing check with a `tec` input right? Does the log of the run without the condition show what section 7.17 says it shows?
4. **The other reviewer's second finding.** Is the new text of the proposal's sections 4.3.2 and 10 accurate about the three checks on `Gas`? Is leaving the code unchanged defensible while `SmartEscrow` cannot be enabled? Does the added check in "A burn does not run a release function" test what it claims?
5. **The other reviewer's third finding.** The response calls it a misreading of the diff. Confirm or dispute.
6. **The other reviewer's "checked and found correct" list.** Where does it contradict what you found in your own three rounds?
7. **The statement of evidence** in section 7.17: which checks ran on `52a8b31` and which results belong to `dd183c5`. Is the distinction drawn correctly and completely?
8. **Anything new** in the changed code or text.

## How to report

Begin with four lines: the name and version of the model writing the report, the date, the code commit reviewed, and whether you read the repository or attachments.

1. One row per item above: correct, partly correct or not correct, with one sentence on why.
2. New findings, most serious first: severity, file and line, the input or state that triggers it, how sure you are, a suggested fix.
3. What you could not check.

Give the whole report as text in your answer. Do not commit or push to the repository, and do not change any file in it. The repository owner files the report as `reviews/CODEX-FOLLOWUP-REVIEW-52a8b31.md`.
