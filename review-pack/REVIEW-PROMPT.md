# Review request: the EscrowBurn amendment to the XRP Ledger server

You are asked to review a proposed protocol amendment to the XRP Ledger server (`xrpld`, C++, upstream repository `XRPLF/rippled`). The request comes from the side that wrote it, and the aim is to find faults before it is proposed publicly.

Once validators enable this amendment, it permanently destroys about 31.1 billion XRP held in escrow. A defect in consensus code cannot be undone after activation, so a missed defect costs far more than a false alarm. Report everything you doubt, and say how sure you are of each point.

The project's own documents (proposal, test report, implementation notes) were written by the same side that wrote the code. Treat every statement in them as a claim to check against the code, not as evidence that the code is correct.

## Materials

The material is in the private GitHub repository `xrpmember-ship-it/EscrowBurn`. Either you have been given access to that repository, or the files below are attached to this message under the same file names.

The repository has three branches:

- `escrowburn-docs`, the default branch: the documents, at the paths in the table below. Its `README.md` is a map of everything else in it, including the raw results and logs of every test.
- `feat/escrow-burn`: the code. Its tip is commit `52a8b310b6ec307d24b7bb47e2ce61819e204a11`.
- `develop`: the unchanged upstream base, commit `4d9c95720a323ab9d1618603ff2ccc301d41b105`.

If your access shows only the default branch, that is enough for this review: the two files marked with a star hold all the changed code. If you can read the other branches, read the source files there as well.

| Path on `escrowburn-docs` | What it holds |
|---|---|
| `CODE-CHANGE-52a8b31.diff` ★ | The whole code change as one diff, 2,442 lines. The files the change adds (the account list, its header, and both test files) are complete in it. |
| `review-pack/FULL-SOURCE-52a8b31.txt` ★ | The complete text, with line numbers, of the existing files the change modifies: `EscrowFinish.cpp` after and before the change, then `EscrowCancel.cpp`, `InvariantCheck.cpp`, `InvariantCheck.h` and `features.macro` after it. |
| `PROPOSAL-EscrowBurn.md` | The proposal. Section 4 is the specification, section 9 the security considerations, section 10 the open questions. |
| `ACCOUNT-EVIDENCE.md` | Evidence for the list of 20 accounts. |
| `TEST-REPORT-EscrowBurn.md` | The test report. Section 1 is the verdict, section 10 is what was not tested. The review does not depend on it. |
| `HANDOFF-EscrowBurn.md` | Implementation notes. |

The folder `reviews/` holds two earlier AI reviews and the author's responses to them: one in three rounds, of the commits `25b40bd`, `8f28b0f` and `22a38a2`, and a second, of `22a38a2`. Parts of the code and the documents were changed in answer to that review. The last commit, `52a8b31`, was made in answer to the second, and the first reviewer then read it. Do not read the folder until you have written down your own findings. Then say in your report which of your findings it already covers, and where you disagree with a point those reviews closed.

The upstream repository `XRPLF/rippled` is public. If you can open web links and need the text of a file before the change, it is at `https://raw.githubusercontent.com/XRPLF/rippled/4d9c95720a323ab9d1618603ff2ccc301d41b105/<path>`.

The changed server files:

- `src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp` (the burn)
- `src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp` (refuses to cancel a burn target)
- `src/libxrpl/tx/invariants/InvariantCheck.cpp` and `include/xrpl/tx/invariants/InvariantCheck.h` (supply invariant)
- `src/libxrpl/protocol/BurnedEscrowAccounts.cpp` and `include/xrpl/protocol/BurnedEscrowAccounts.h` (the account list and the rule)
- `include/xrpl/protocol/detail/features.macro` (registers the amendment)

The tests are in `src/test/app/EscrowBurn_test.cpp` and `src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp`.

Before you start, list the files you could read in full, and whether you read them from the repository or as attachments. A search result or a preview of a file is not a full read. If a file is missing or you could only read part of it, say so in your report. Do not reason about a file you have not read.

## What the change is meant to do

All of this applies only while the amendment `EscrowBurn` is enabled. While it is not enabled, nothing may change.

- **Burn target.** An `Escrow` ledger entry whose `Amount` is XRP and whose `Account` (the owner) is one of 20 fixed accounts compiled into the server. Only the owner is tested. A token escrow is never a burn target. An escrow that pays a listed account but is owned by someone else is not a burn target.
- **`EscrowFinish` on a burn target.** Any account may send it. The escrow entry is deleted, removed from the owner's directory and from the destination's directory if it is listed there, and the owner's `OwnerCount` falls by one. The escrow's XRP is destroyed: subtracted from the ledger's total XRP, like a fee. Nobody is credited. Four ordinary failure conditions are skipped: `FinishAfter` not yet reached, `CancelAfter` passed, destination account missing, destination requires deposit authorization. Everything else still applies, including a crypto-condition and its fulfilment.
- **`EscrowCancel` on a burn target.** Refused with `tecNO_PERMISSION`.
- **Supply invariant.** With `F` the fee, `D` the net XRP change over the modified entries and `B` the total amount of burn targets the transaction deleted: an `EscrowFinish` must satisfy `-D = F + B`; every other transaction must satisfy `B = 0` and `-D = F`.
- **`EscrowCreate`** is unchanged.

The proposal's section 4 is the full specification.

## What to check

Read the code first and form your own view before you read the test report.

1. **Nothing changes while the amendment is off, and nothing changes for other escrows.** `EscrowFinish.cpp` was restructured, not only extended. Compare it with the base version line by line. For an escrow that is not a burn target, and for every escrow while the amendment is not enabled, are the same checks made in the same order with the same result codes? A reordering of two checks that return different codes is a consensus change.
2. **The burn path.** Which checks does it skip, and which does it keep? Does that match the list above exactly? Follow the whole transaction: preflight, preclaim, fee calculation, apply. Does any earlier stage still refuse a burn for a reason the specification says is skipped, or let one through that should fail? Are the directory removals, the owner count and the destroyed amount right in every case: destination equal to the owner, destination different, destination account deleted, escrow with a `Condition`, escrow with a `CancelAfter`, a sponsored escrow?
3. **Who can block or dodge a burn.** Can any party make a burn target impossible to finish, or make finishing it deliver XRP to someone? Can a listed owner create an XRP escrow after activation that is neither burnable nor a burn target?
4. **The supply invariant.** How is `B` computed, and can it be wrong: counted twice, missed, or counted for an entry that is not a burn target? Does the new check interact with the other invariant checkers in the same file? What happens when it fails, and can a failure be provoked on purpose? Does it hold for an `EscrowFinish` inside a `Batch`?
5. **The account list.** Do the 20 addresses in `BurnedEscrowAccounts.cpp` match the proposal's section 4.1 and `ACCOUNT-EVIDENCE.md`, character for character? How is the list decoded and looked up, when does the check for a bad or duplicate entry run, and is every part of it the same on every platform and every server? If you have web access, compare the list with Ripple's own published file named in `ACCOUNT-EVIDENCE.md`.
6. **Gating and registration.** Is every behaviour change behind `rules.enabled(featureEscrowBurn)`? Is the `features.macro` entry correct for a new amendment that should be votable but default to No?
7. **Other features.** `Batch`, permission delegation, tickets, sponsored objects (`Sponsor`), token escrows (trust-line tokens and MPT), credentials and deposit preauthorization, `SmartEscrow` (not supported, cannot be enabled), the `simulate` RPC. For each, is there a path that reaches the escrow code in a way the change did not expect?
8. **C++ correctness.** Undefined behaviour, static initialization order, exceptions, integer overflow in the amount arithmetic, anything that could differ between compilers or platforms.
9. **The tests.** Do the test cases assert what their names say? Is there a case that would still pass if the feature were broken? The tests plant escrows of the listed accounts directly in a ledger, because nobody outside can sign for those accounts. Is the planted state realistic? Which behaviours from points 1 to 7 have no test?
10. **Specification against code.** Name every statement in the proposal's section 4 that the code does not implement as written, and every behaviour of the code that section 4 does not mention.

Whether the network should do this at all is a policy question and is not part of this review. Keep to whether the code does exactly what the specification says, and whether it is safe.

## How to report

Write the report in this order.

1. **Findings**, most serious first. For each one:
   - severity: critical (servers could disagree, the wrong XRP could be destroyed, XRP could be created or delivered, a crash), high, medium, or low
   - file and line, using the line numbers printed in `FULL-SOURCE-52a8b31.txt`, or the file and hunk in the diff
   - the exact input or ledger state that triggers it, and what happens
   - how sure you are, and what you read to reach that
   - a suggested fix, if you have one
2. **Checked and found correct.** For each of the ten points above, what you actually read and compared. One or two sentences each.
3. **Could not check.** Files you could not open, points you did not reach, and anything that would need the code to be run.

Do not pad the report with general advice or praise. If you found nothing under a point, say that in one line. Say plainly when something is a guess.

Begin the report with four lines: the name and version of the model writing it, the date, the code commit you reviewed, and whether you read the repository or attachments.

## Delivering the report

Give the whole report as text in your answer. Do not commit or push to the repository, do not open issues or pull requests in it, and do not change any file in it. The repository owner files the report under `reviews/`.

If the owner asks you to commit the report yourself, add exactly one new file, `reviews/<REVIEWER>-REVIEW-52a8b31.md`, to the branch `escrowburn-docs`, change no other file, use `XRP-Member <367032134+xrpmember-ship-it@users.noreply.github.com>` as author and committer, push it, and confirm the commit hash as it appears on GitHub.
