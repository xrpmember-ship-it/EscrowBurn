# Follow-up review: are the findings of the review of `25b40bd` resolved?

You reviewed the EscrowBurn amendment at commit `25b40bd` and reported six findings, F1 to F6, in `reviews/CODEX-REVIEW-25b40bd.md`. The author's side has answered each one. This request is to check that answer against the code and the documents, and to look for anything the changes broke.

As before, treat the author's documents as claims to check, not as evidence. A finding is resolved when the code or the document now does what you asked for or something you judge equally sound, not when the response says so. Where you disagree with the response, say so and give your reasons: a rebuttal is as welcome as a confirmation.

## Materials

In the private GitHub repository `xrpmember-ship-it/EscrowBurn`, or attached under the same file names.

| Path on the default branch `escrowburn-docs` | What it holds |
|---|---|
| `reviews/CODEX-REVIEW-25b40bd.md` | Your review |
| `reviews/RESPONSE-CODEX-REVIEW-25b40bd.md` | The response, finding by finding |
| `reviews/CHANGE-25b40bd-to-8f28b0f.diff` | The code change made in answer to the review: commit `8f28b0f979ebb211b33a51e3e298a983c75dd1ca` against `25b40bd`, 419 lines |
| `CODE-CHANGE-8f28b0f.diff` | The whole change against the upstream base at the new commit |
| `review-pack/FULL-SOURCE-8f28b0f.txt` | The complete modified source files at the new commit, with line numbers |
| `PROPOSAL-EscrowBurn.md` | The proposal, with sections 4.1, 4.3.2, 4.3.3, 4.6, 4.7, 5.7 and 9 changed |
| `TEST-REPORT-EscrowBurn.md`, section 7.15 | What was changed and the test results |

The code is on branch `feat/escrow-burn`, whose tip is the new commit.

## What to check

1. **Each finding, F1 to F6.** Is it resolved, partly resolved, or not resolved? Say what you read to decide.
2. **F1 in particular.** The burn path now calls `cleanupExpiredCredentials` after the crypto-condition check. Is that the right call in the right place? Compare the order of checks with the ordinary finish, with and without `SmartEscrow`. Does a `tecEXPIRED` from the burn path leave the escrow, the directories, the owner count and the supply untouched, and does the engine still remove the expired credential? Can the new check be used to block a burn?
3. **Regressions.** Does the diff change anything it should not: the ordinary finish, the behaviour while the amendment is off, the invariant, the account list?
4. **The new tests.** Do the three new cases assert what their names say? Is the supply check in the lifecycle case (`totalXrp`) a sound comparison? Is the planted regular key a fair stand-in for the owner's signature?
5. **The corrected wording.** Do proposal sections 4.3.3, 4.6 and 9 now describe what the code does? Is anything still too absolute, or newly wrong?
6. **The suggestions that were not taken up**, listed at the end of the response. Say for each whether you accept the reason or still consider it necessary.
7. **Anything new** you see in the changed code or text.

## How to report

1. A table with one row per finding F1 to F6: resolved, partly resolved or not resolved, and one sentence on why.
2. New findings, most serious first, in the form you used before: severity, file and line, the input or state that triggers it, how sure you are, a suggested fix.
3. What you could not check.

Give the report as your answer. If you also commit it to the repository, add it as one new file, `reviews/CODEX-REVIEW-8f28b0f.md`, change no other file, and set the commit's author and committer email to `367032134+xrpmember-ship-it@users.noreply.github.com`, so that no private email address enters the history.
