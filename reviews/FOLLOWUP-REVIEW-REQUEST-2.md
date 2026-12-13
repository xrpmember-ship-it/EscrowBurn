# Second follow-up: are the remaining items of the follow-up review closed?

Your follow-up review of `8f28b0f` is filed as `reviews/CODEX-FOLLOWUP-REVIEW-8f28b0f.md`. It asked for three more changes and suggested four. The answer is `reviews/RESPONSE-CODEX-FOLLOWUP-8f28b0f.md`. This request is to check that answer, and to rebut it where you disagree.

As before, treat the author's documents as claims to check against the code.

## Materials

In the private GitHub repository `xrpmember-ship-it/EscrowBurn`, default branch `escrowburn-docs`, or attached under the same file names.

| Path | What it holds |
|---|---|
| `reviews/RESPONSE-CODEX-FOLLOWUP-8f28b0f.md` | The response, item by item, and the list of checks run and not run on the final code |
| `reviews/CHANGE-8f28b0f-to-22a38a2.diff` | The code change made in answer: commit `22a38a2f2cf2dfd6bd6402396888047c15b22074` against `8f28b0f`, 464 lines |
| `CODE-CHANGE-22a38a2.diff` | The whole change against the upstream base at the new commit |
| `review-pack/FULL-SOURCE-22a38a2.txt` | The complete modified source files at the new commit, with line numbers |
| `PROPOSAL-EscrowBurn.md` | Sections 4.3.2, 4.3.3, 9 and 10 changed |
| `TEST-REPORT-EscrowBurn.md`, section 7.16 | What was changed, and the test results on the new commit |
| `private-network/logs-new-tests/unit-tests-22a38a2-*.log` | The logs of those runs |

The code is on branch `feat/escrow-burn`, whose tip is the new commit.

## What to check

1. **Your three required items.** Is each closed? In particular, does `testBatchRollback` now fail if the first inner transaction does not burn the escrow?
2. **Your four suggestions and the ticket and delegation case.** Do the new assertions establish what the response says they do? Is the expectation that an all-or-nothing Batch leaves the expired credential in the ledger the right reading of the engine?
3. **The comment in `burnEscrow`.** Is the statement about the order of the two checks accurate, with and without `SmartEscrow`?
4. **The statement of evidence** at the end of the response: which checks ran on the final code and which results belong to `dd183c5`. Is the distinction drawn correctly and completely?
5. **Anything new** in the changed code or text.

## How to report

1. One row per item: closed, partly closed or not closed, with one sentence on why.
2. New findings, most serious first: severity, file and line, the input or state that triggers it, how sure you are, a suggested fix.
3. What you could not check.

Give the report as your answer. If you also commit it, add it as one new file, `reviews/CODEX-FOLLOWUP-REVIEW-22a38a2.md`, change no other file, and set the commit's author and committer email to `367032134+xrpmember-ship-it@users.noreply.github.com`, so that no private email address enters the history.
