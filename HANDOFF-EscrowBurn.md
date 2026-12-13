# Agent handoff: `EscrowBurn` amendment for xrpld

Written against `XRPLF/rippled` branch `develop` as read on 2026-11-17. The repository moves fast (files were recently split and relocated), so **the repository is the source of truth, not this document**. Where a code quote below no longer matches, find the equivalent code and apply the same intent.

> **Status, 2026-11-19.** Sections 5 to 7 are done. The amendment was first written as `BurnTheEscrow` and is now named `EscrowBurn`. The code is in the local clone `rippled/`, branch `feat/escrow-burn`, on top of `develop` commit `4d9c957`, and is pushed to the private GitHub repository `xrpmember-ship-it/EscrowBurn` (remote `private`; pushes to `origin` are blocked). Commit `521a37697` (still under the old name, registered `Supported::No`) was built with GCC 15 in WSL and passed every test: `xrpl.app.EscrowBurn` (936 checks), all 258 Beast suites (0 failures) and all `xrpl_tests` gtest cases. Commit `12dc6e79a` renames it to `EscrowBurn` and switches it to `Supported::Yes`; it was rebuilt and passed the same full run again (258 Beast suites, 0 failures; all `xrpl_tests` cases) and is pushed. Commit `39d1e3e07` replaces the account list with Ripple's 20 declared escrow wallets (section 3); it passed the same full run and is pushed. Commit `065cda152` adds a stricter supply invariant and more tests after an independent review; it passed all unit tests and a three-validator private-network run of 29 scenarios. Commit `e2f4f1ba8` (the current tip, 2026-11-19) applies `clang-format` and `clang-tidy` fixes, with no production logic change; it passes the project's formatter, linter, spelling and levelization checks, all unit tests on two builds (one with assertions enabled), and a 35-validator private-network run with a 4-hour majority period (38 of 38 cases). See `TEST-REPORT-EscrowBurn.md`, its two appendices, `ACCOUNT-EVIDENCE.md` (sections 5 and 6: full-history trace and whole-ledger scan of the account list) and `private-network/`. The public proposal is drafted in `PROPOSAL-EscrowBurn.md` (2026-11-19, XLS proposal format, not posted anywhere). Still to do: the owner's review of that draft, and the public release. The project's CI has not run: it needs a public pull request against `XRPLF/rippled`. One deviation from the plan below: all behaviour and invariant tests are in a new suite, `src/test/app/EscrowBurn_test.cpp` (`xrpl.app.EscrowBurn`), instead of being added to `Escrow_test.cpp` and `InvariantsEscrowNFT_test.cpp`, so the helper that writes a listed account's escrow into a test ledger exists once.
>
> **Status, 2026-12-13, the release 3.5.0.** Upstream published 3.5.0 on 2026-12-04 (tag `3.5.0`, commit `fc46e966d`). The thirteen commits of `feat/escrow-burn-3.5.0-rc1` were cherry-picked onto it as branch `feat/escrow-burn-3.5.0`, tip `1cb8ea4`; one conflict, in `API-CHANGELOG.md`, both entries kept; the per-file change is identical to the release candidate's. Upstream's own change to `EscrowFinish.cpp` between the two tags is a fulfillment check in preflight under `fixCleanup3_5_0`; it does not touch the amendment's code. `build/wsl_release350.sh` built the three servers (`base`, `stock`, `variant`); all unit tests passed on each (268 suites without the amendment, 269 with it; 1,319 and 1,322 `xrpl_tests`). `private-network/run_stage_350.sh` ran the six network and randomized tests and the 35-validator run on 2026-12-13: all passed at the first attempt, with no error line on a server that has the amendment. The first variant build was stopped by a full drive C: and repeated; the release-candidate servers and older test data were deleted to make room, so `wsl_release350.sh variant` now needs `RC1_GONE=1`. Test report section 7.21. Not repeated on 3.5.0: the CI and sanitizer rehearsals, coverage, `clang-tidy`.
>
> **Status, 2026-12-01, the escrow figures.** After that day's escrow release the listed wallets own **97 escrows holding 30,800,000,000 XRP** (ledger 108702369; before: 99 and 31,100,000,000). Four escrows of wallets #02 and #03 (1,000,000,000 XRP) were finished at 00:00:10 UTC; 700,000,000 XRP was locked again in two new escrows of wallets #08 and #09 (unlocking 2029-07-01) and 300,000,000 XRP left the listed accounts. Ripple's file is unchanged, and the transactions of all 40 related accounts account for every change. The proposal, the README, the publishing drafts, `ACCOUNT-EVIDENCE.md` (new section 8) and test report section 8 carry the new figures; the test results keep the figures of the copy of 2026-11-18. The whole-ledger scan was repeated at the same ledger (80 minutes, 20,245 requests): 14,646 XRP escrows holding 30,945,128,200 XRP, 99.5% of it in the listed wallets; the same 32 accounts with the identical signer list and the same 36 sharing two signers, of which only the 8 listed wallets own an XRP escrow; no outside escrow pays a listed wallet (`ACCOUNT-EVIDENCE.md`, section 8.3). To refresh again after a later release: `node private-network/fetch-mainnet-escrows.js evidence/ripple-xrp-ledger.toml <new.json>`, then `node evidence/compare-escrow-snapshots.js evidence/mainnet-escrows-ledger-108702369.json <new.json>` and `node evidence/list-wallet-transactions.js <new.json> 108702370 <new ledger> <out.json>`. For the whole ledger, in `evidence/`: `node scan-ledger.js ledger-scan-<new ledger>.json <new ledger>`, then `node compare-ledger-scans.js ledger-scan-108702369.json ledger-scan-<new ledger>.json`. `private-network/mainnet-escrows.json` is the copy the tests used and is not replaced.
>
> **Status, 2026-12-01, the rehearsals on the release candidate.** The included GitHub Actions minutes came back with the new month, and both workflows were run on the tip of `feat/escrow-burn-3.5.0-rc1`, `3f1d326`: `gh workflow run ci-rehearsal.yml --ref escrowburn-docs` (run 46641920171), the sanitizer workflow with `-f configs="ubuntu-clang-debug-amd64-ubsan ubuntu-gcc-debug-amd64-ubsan"` (run 46643075135) and with `-f configs="ubuntu-clang-release-amd64-asan" -f test_jobs=1 -f test_split=suite` (run 46643151663). All five jobs passed every step at the first attempt: 265 suites, 0 failures, 0 sanitizer reports from the embedded tests, and 71 of 71 added lines executed in the coverage report. They used about 850 minutes (job times: 168, 173, 170, 222 and 113 minutes). The results are in test report section 7.20, the logs in `private-network/logs-ci-rehearsal-350rc1/` and `private-network/logs-ci-rehearsal-sanitizers-350rc1/`. Afterwards the address-sanitizer job was run once on the tag commit without the amendment (the same command with `-f commit=3608433514e6b622da7454ff4b8890d75e672e31`, run 46685425864, 167 minutes): 264 of 264 suites with exit code 0, and the same leak report from `xrpl_tests` as the patched build (372 records, 3,467,026 bytes in 43,166 allocations). Not done on this base: the other five sanitizer configurations. Upstream's newest 3.5 tag was still `3.5.0-rc1` on that day. Still open: the redo on the final 3.5.0 tag (builds, all tests, and these rehearsals again, about 850 minutes), and the escrow figures after the December release.
>
> **Status, 2026-11-28, `clang-tidy` on the release candidate, and a follow-up commit.** `build/wsl_release35.sh tidy` ran `clang-tidy` 23.1.4 on the seven changed translation units at `6fc9450`. One finding in the amendment's files: the include line that `6fc9450` added lacked `// IWYU pragma: keep`. Commit `3f1d326` adds that comment and is now the tip of `feat/escrow-burn-3.5.0-rc1`. The object file is byte-identical before and after for both builds (`build/wsl_compare_object.sh`), and no server was rebuilt: the two build trees and the tested servers are still `6fc9450`. Three more reports are one line of the upstream header `ApplyContext.h`, which the amendment does not change and which is reported for upstream's own `EscrowCreate.cpp` too. The two rehearsal workflows are set up for this base (default commit `3f1d326`, image tag `sha-3d526d4`, `prepare-runner` at `8e98d61f`) but not run; the included GitHub Actions minutes come back on the first day of each month at 00:00 UTC. Still open on this base: the CI rehearsal, the sanitizer rehearsals and the coverage measurement. The network folder of the cut-off 35-validator attempt, `~/xrpburn/net35.old-1795793730`, was deleted on 2026-11-28; its run log and facts are in `private-network/logs-35-validators-350rc1-6fc9450/`. Test report, section 7.19.
>
> **Status, 2026-11-27, release candidate on `3.5.0-rc1`.** The goal is now a published build that validator operators can run, so the code was moved onto the upstream release branch: `feat/escrow-burn-3.5.0-rc1`, the eleven commits replayed onto tag `3.5.0-rc1` plus `6fc9450`, which adds `#include <xrpl/protocol/STAccount.h>` to `BurnedEscrowAccounts.cpp` (without it the file does not compile on that base). `feat/escrow-burn` is unchanged at `52a8b31`. `build/wsl_release35.sh all` built unpatched `3.5.0-rc1`, the stock build and the test variant, with versions `3.5.0-rc1` and `3.5.0-rc1+escrowburn.6fc9450`, and ran every unit test on each: 0 failures (264 suites without the amendment, 265 with it). `private-network/run_stage_350rc1.sh` ran the five network and randomized tests and a new one, `mixed-same` (patched with unpatched `3.5.0-rc1`): all passed. The first 35-validator attempt was cut off when the computer went to sleep; the second passed with 20 error lines from one machine stall, about an empty ledger. Everything is in the test report, section 7.19. Not repeated on this base: sanitizers, coverage, `clang-tidy`, CI rehearsals (GitHub Actions minutes were used up). To do when upstream tags the final 3.5.0: replay the branch onto that tag and run both scripts again. The `52a8b31` binaries are kept in `~/xrpburn/kept-52a8b31/`; the two build trees now hold `6fc9450`; the unpatched server is `~/xrpburn/xrpld-350rc1`. The network folder of the attempt that was cut off is kept as `~/xrpburn/net35.old-1795793730`.
>
> **Status, 2026-11-25, network tests repeated on `52a8b31`.** The five network and randomized tests were run again on the tip, with the same scripts and settings, on the two binaries that passed the unit tests (`~/xrpburn/rippled/.build/xrpld`, the test variant, and `~/xrpburn/rippled-base/.build/xrpld`, the stock build): listed-wallet scenarios 58 of 58, mixed network with release 3.4.1 46 of 46, randomized 400 runs and 600,329 transactions, randomized through consensus 26,106 and 9,196 transactions, 35 validators 38 of 38. No run was stopped, and no server with the amendment logged an error line (test report, section 7.18). The driver used was one stage per call: bootstrap with `net.sh`, then the run script inside `in_netns.sh`, as section 12 of the test report gives them. Run them one after another and leave the machine alone during the 35-validator run. Still open: sanitizer runs, coverage and the CI rehearsals on the final code (they need GitHub Actions minutes), and review by a human `xrpld` engineer.
>
> **Status, 2026-11-24, `52a8b31` reviewed.** The Codex reviewer read `52a8b31`, the Gemini report and our response (`reviews/CODEX-FOLLOWUP-REVIEW-52a8b31.md`, given as text and filed by us): the production change is correct, no reachable transaction changes its result, no new defect in the code. Its one finding was an outdated paragraph in the proposal's section 7, now corrected. The code tip is unchanged, `52a8b31`. Open after that: network, randomized, sanitizer and cross-compiler tests on the final code, and review by a human `xrpld` engineer.
>
> **Status, 2026-11-24, after the Gemini review.** The tip of `feat/escrow-burn` is now `52a8b31` (eleven commits), pushed to the private repository. Gemini reviewed `22a38a2` from attached files (`reviews/GEMINI-REVIEW-22a38a2.md`, delivered as text and filed by us): no critical, high or medium defect, three low findings. `52a8b31` answers the first: `XRPNotCreated::finalize` now allows the destruction only for an `EscrowFinish` whose result is `tesSUCCESS`, and the invariant test has four more cases. The second is answered in the proposal (the `Gas` checks precede a burn under `SmartEscrow`) and by one more check in the release-function test. The third was a misreading. The answer is `reviews/RESPONSE-GEMINI-REVIEW-22a38a2.md`; the tests are in the test report's section 7.17, the review in its section 9.2. Every unit test passed on both builds at `52a8b31`. The network, randomized, sanitizer and CI-rehearsal results still belong to `dd183c5`, whose server code now differs from the tip in two places. `52a8b31` has not been reviewed.
>
> **Status, 2026-11-22, review closed.** The reviewer's final follow-up on `22a38a2` is committed as `reviews/CODEX-FOLLOWUP-REVIEW-22a38a2.md`: every item closed, no new finding, no further change requested. It did not build or run the server. It names what is left as validation: network, randomized, sanitizer and cross-compiler tests on the final code, whose server differs from `dd183c5` by the one expired-credential check. The code tip is unchanged, `22a38a2`. On 2026-11-22 the history of the documents branch `escrowburn-docs` was rewritten once, from the commit that added the first review on, to correct the metadata of two commits. Contents, dates and commit messages are unchanged, but the commits from there on have new hashes. The final review names the documents commit it read as `ad74bc5f6`; that commit is now `e890ff35c`. The code branch was not touched. The old commits can stay stored on GitHub for some time although no branch leads to them, so publish from a fresh repository (a fork of `XRPLF/rippled`, which a pull request needs anyway) and not by switching this one to public.
>
> **Status, 2026-11-22, after the follow-up review.** The tip of `feat/escrow-burn` was then `22a38a2` (ten commits), pushed to the private repository. The reviewer's follow-up on `8f28b0f` (`reviews/CODEX-FOLLOWUP-REVIEW-8f28b0f.md`, given in chat and filed by us) found no new defect in the production code and asked for three more changes; the answer is `reviews/RESPONSE-CODEX-FOLLOWUP-8f28b0f.md`, and `reviews/FOLLOWUP-REVIEW-REQUEST-2.md` asks for a check of it. `22a38a2` changes `EscrowBurn_test.cpp` and adds one comment to `burnEscrow` in `EscrowFinish.cpp` (compiled code identical, shown with `build/wsl_compare_object.sh`). In the test file: `testBatchRollback` applies its two inner transactions once with `tfIndependent`, reading their results from the ledger with the new helper `resultIn`, and once with `tfAllOrNothing`; new `testBatchExpiredCredential` (all-or-nothing leaves the expired credential in the ledger); `testExpiredCredential` also runs on a closing ledger, checks the directories with the new helper `inOwnerDir`, and checks that a crypto-condition error is returned before the expiry is looked at; new `testTicketAndDelegate`; `totalXrp` counts `Sponsorship` fee amounts. The suite has 62 cases. The proposal's sections 4.3.2 (which error wins), 4.3.3 (fee payer), 9 (the list is validated on its first lookup) and 10 were corrected. Every unit test passed on both builds (258 suites, 5,404 cases, 0 failures on each; test report, section 7.16, which also lists what was and was not run on the final code). `CODE-CHANGE-22a38a2.diff` is the whole change at the new tip. In WSL both build trees hold the source and the build of `22a38a2`. The repository is still private.
>
> **Status, 2026-11-22, after the second review.** The tip of `feat/escrow-burn` was then `8f28b0f` (nine commits), pushed to the private repository. OpenAI Codex reviewed `25b40bd` (`reviews/CODEX-REVIEW-25b40bd.md`): no critical or high defect, six findings, all confirmed against the code. The answer to each is in `reviews/RESPONSE-CODEX-REVIEW-25b40bd.md`, and `reviews/FOLLOWUP-REVIEW-REQUEST.md` asks the reviewer to check it. `8f28b0f` changes the server code in one place: `burnEscrow` in `EscrowFinish.cpp` calls `cleanupExpiredCredentials` after the crypto-condition check, so a burn that names an expired credential returns `tecEXPIRED` like any other finish (it succeeded before). It also adds three cases to `xrpl.app.EscrowBurn` (the suite now has 56 cases): the expired credential; `testLifecycle`, in which the listed account is funded by a `Payment`, gets a regular key planted (`plantRegularKey`), creates its escrow with a real `EscrowCreate`, and after the burn `totalXrp` adds up every ledger entry and compares the sum with the ledger header; and an all-or-nothing `Batch` whose burn is taken back. `expectTokenEscrowKept` now expects the exact fee, and planted escrows have valid time ordering. The proposal's sections 4.1, 4.3.2, 4.3.3, 4.6, 4.7, 5.7 and 9 were corrected (the rules apply from the ledger after the enabling one; what a burn changes on accounts; the list check runs at first use, not at start-up). Format, style scripts and `clang-tidy` are clean, and every unit test passed on both builds (258 suites, 5,398 cases, 0 failures on each; test report, section 7.15). The network, randomized, sanitizer, coverage and CI-rehearsal tests were not repeated, although the server code now differs from `dd183c5` by that one call. `CODE-CHANGE-8f28b0f.diff` is the whole change at the new tip; the `25b40bd` diff files are kept because the review read them. In WSL both build trees hold the source and the build of `8f28b0f`. The repository is still private.
>
> **Status, 2026-11-22.** The tip of `feat/escrow-burn` was then `25b40bd` (eight commits), pushed to the private repository. It changes test files only: a new case in `xrpl.app.EscrowBurn`, "A listed owner's MPT escrow is not a burn target" (the suite now has 47 cases; the trust-line-token case and the new one share the helper `expectTokenEscrowKept`, which expects `tecNO_PERMISSION`), and one more check in `src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp` that `isBurnTargetEscrow` is false for an MPT escrow of a listed owner. Format, style scripts and `clang-tidy` are clean, and every unit test passed on the stock build and on the test variant (258 suites, 5,389 cases, 0 failures on each; test report, section 7.14). Nothing else was repeated. `CODE-CHANGE-25b40bd.diff` is the whole change at the new tip; the diff files of `ca1a06f` were removed. In WSL both build trees now hold the source and the build of `25b40bd`. The repository is still private.
>
> **Status, 2026-11-21, last.** The tip of `feat/escrow-burn` was then `ca1a06f` (seven commits), pushed to the private repository. It adds one case to `xrpl.app.EscrowBurn`, "A burn releases the reserve of a sponsored escrow" (the suite now has 44 cases; `plantEscrow` in the test file accepts a sponsor), and puts the project's `LCOV_EXCL_START`/`LCOV_EXCL_STOP` marks around the two list checks in `BurnedEscrowAccounts.cpp`. The compiled code of that file is identical before and after once debug information is stripped (`build/wsl_compare_object.sh`). Format, style scripts and `clang-tidy` are clean on both files, and every unit test passed on the stock build and on the test variant (258 suites, 5,386 cases, 0 failures on each; test report, section 7.13; script `build/wsl_followup.sh`). The network, randomized, sanitizer, coverage and CI-rehearsal tests ran on `dd183c5` and were not repeated; the account's free GitHub Actions minutes for the month are used up. `CODE-CHANGE-ca1a06f.diff` is the whole change at the new tip. In WSL both build trees (`~/xrpburn/rippled`, `~/xrpburn/rippled-base`) now hold the source and the build of `ca1a06f`. The repository is still private.
>
> **Status, 2026-11-21, end of day.** The whole-server sanitizer builds of the project's CI were rehearsed on GitHub's machines with the workflow `.github/workflows/ci-rehearsal-sanitizers.yml` on the documents branch, at `dd183c5` (test report, section 7.12; logs in `private-network/logs-ci-rehearsal-sanitizers/`). Three of the eight configurations passed every step with no sanitizer report: Clang 23 Debug and GCC 15 Debug with the undefined-behaviour sanitizer (runs 44902366702 and 44916381513), and Clang 23 Release with the address sanitizer (run 44931998859). An address-sanitizer build cannot run `xrpld --unittest` as one process on GitHub's 8 GB machine, on the base commit `4d9c957` either: memory and swap run out after about 30 minutes. The run that passed was started with `-f test_jobs=1 -f test_split=suite`, which runs each of the 258 suites in a process of its own, `xrpl.app.EscrowBurn` first. Two suite names are also the beginning of other suites' names, so three suites ran twice and the step's total is 5,404 cases; counted once it is 5,384. Five jobs did not finish: three address-sanitizer test runs killed for memory (one of them the control run on the base commit), the GCC Release undefined-behaviour build (compiler killed for memory), and the GCC Debug address-sanitizer job, which GitHub lost without a log. `xrpl_tests` prints a leak report on exit under the Clang address sanitizer (373 records), identical on the base commit and unsymbolized, because the container image has no `llvm-symbolizer` that the workflow could find. Not started: GCC Release and Clang Debug with the address sanitizer, Clang Release with the undefined-behaviour sanitizer. The repository is still private.
>
> **Status, 2026-11-21, later.** The CI's two no-build jobs, `check-rename` and `check-autogen`, were run locally on `dd183c5` and pass (test report, section 4.4). GitHub Actions was then enabled in the private repository, and the workflow `.github/workflows/ci-rehearsal.yml` on the documents branch ran the two Linux build-and-test jobs the project's CI starts by default (GCC 15 Debug with coverage, Clang 23 Release, `-Dwerr=ON -Dwextra=ON -Drust=ON`) in the CI's own container image, on GitHub's machines, at `dd183c5`. Both passed every step (run 44877103557; test report, section 7.11; logs in `private-network/logs-ci-rehearsal/`). It is started by hand with `gh workflow run ci-rehearsal.yml --ref escrowburn-docs` and takes about three and a half hours. The project's CI itself still needs a public fork, signed commits (the six commits are unsigned) and a pull request against `XRPLF/rippled`; its macOS and Windows jobs cannot be rehearsed this way. The repository is still private.
>
> **Status, 2026-11-21.** The stock build of `dd183c5` was made with the unit tests compiled in and passed every unit test in two complete runs (258 suites, 1,304,305 checks, 0 failures; `xrpl_tests` 1,225 passed, 1 skipped). A first run was stopped by the upstream test runner's watchdog on a stalled machine; the test report, section 7.10, has the evidence. The 3-check difference between the stock and variant totals is traced to `xrpl.protocol.STAccount` (section 7.3). The documents branch `escrowburn-docs` is now the repository's default branch and its `README.md` is the front page. `build/` holds the build scripts, the test variant's patch and the hashes of the tested binaries; `CODE-CHANGE-dd183c5.diff` is the whole code change in one file. On the test machine the finished test-network folders were deleted (their results and logs are in the repository). The builds are kept: `~/xrpburn/rippled` (test variant with tests), `~/xrpburn/rippled-base` (stock build with tests), `~/xrpburn/rippled-341`, and the stripped servers beside them. The repository is still private.
>
> **Status, 2026-11-20, end of day.** Every test has now been run on the tip `dd183c5`, and the branch is pushed to the private repository. Results: all unit tests on the test variant (258 suites, 0 failures; `xrpl.app.EscrowBurn` has 42 cases); mixed network with two validators on release 3.4.1 (46 of 46); listed-wallet, token and `Batch` scenarios with six new cases (58 of 58); randomized test on three builds (600,355 transactions, no difference from the model); randomized test through consensus on two networks (36,566 transactions); AddressSanitizer and UndefinedBehaviorSanitizer on the escrow, `Batch` and invariant suites (no report); coverage of the added lines (67 of 82 executed, the other 15 listed in the test report); and a third 35-validator run with a 4-hour majority period (38 of 38). Everything that went wrong during testing is in the test report, section 7.10, with its cause; none was in the amendment's code. New scripts: `private-network/run_random_net.sh` and the scripts in `private-network/logs-sanitizers-coverage/`. `private-network/results-to-markdown.js` now reads large integers exactly. In WSL, `~/xrpburn/xrpld-variant2` is the test variant of `dd183c5`, and the 3.4.1 build is kept beside the base build. Still open for the owner: the review of `PROPOSAL-EscrowBurn.md`; whether to mark the two list-check lines in `BurnedEscrowAccounts.cpp` with `LCOV_EXCL` (a comment-only change that would make a new commit); the refresh of the escrow figures after the release of 2026-12-01; and the public release, which has not been made. The repository is still private.
>
> **Status, 2026-11-20, later.** The tip is now `dd183c5`: `EscrowFinish` was restructured so that the burn is one branch (section 5.3), three unit tests were added and `API-CHANGELOG.md` has its entry. The test report says which tests ran on which commit.
>
> **Status, 2026-11-20.** No code change at that point; the tip was still `e2f4f1ba8`. Five more tests were run on it and all passed: a repeat of the 35-validator run on an undisturbed machine (38 of 38 cases, no error line in any log); a mixed network in which three of eleven servers ran a build of the base commit `4d9c957` without the amendment (46 of 46); a five-validator run with transactions signed by listed wallets, token escrows and `Batch` burns (52 of 52); a finish attempted ledger after ledger until activation (refused through the activation ledger, burned in the next); and a randomized test of 450,282 transactions against an independent model, with the amendment-not-enabled runs compared between the two builds (no difference). The new network tests start from the main network's 98 enabled amendments (`private-network/mainnet-amendments.json`); the earlier ones started from a fresh ledger. New scripts in `private-network/`: `run_mixed.sh`, `run_listed.sh`, `run_random.sh`, `scenarios_extra.py`, `scenarios_mixed.py`, `random_test.py`, `standalone.sh`. Results are in `TEST-REPORT-EscrowBurn.md` sections 5.9 and 6 and four new appendices. In WSL, `~/xrpburn/xrpld-base` is the build without the amendment (source in `~/xrpburn/rippled-base`).

Before writing any code, read these files in the repository and follow them:

- `AGENTS.md` (root), `src/libxrpl/tx/AGENTS.md`, `src/libxrpl/tx/transactors/AGENTS.md`, `src/test/AGENTS.md`
- `BUILD.md`, `CONTRIBUTING.md`, `docs/CodingStyle.md`
- The "How to add new features" comment block at the top of `include/xrpl/protocol/Feature.h`

---

## 1. What the amendment does

When `featureEscrowBurn` is enabled, an **XRP escrow whose owner (`sfAccount`) is in a fixed set of accounts** (section 3) is a *burn target*. There is no date condition of any kind: the rules apply from the ledger in which validators enable the amendment, and an escrow's unlock date does not matter.

For a burn target:

1. **`EscrowFinish` ignores the time locks.** `sfFinishAfter` and `sfCancelAfter` are not checked, so anyone can finish it immediately.
2. **`EscrowFinish` destroys the XRP instead of delivering it.** The escrowed amount is removed from the ledger's total coin count. The destination account is not credited, not required to exist, and its Deposit Authorization setting is not consulted.
3. **`EscrowCancel` is refused** with `tecNO_PERMISSION`.
4. Everything else about finishing is unchanged: the escrow entry is erased, it is removed from the owner's and destination's directories, and the owner's reserve count is released.

Escrows that are not burn targets, and all escrows while the amendment is disabled, behave exactly as today.

### Deliberate differences from the earlier draft of this handoff

| Earlier draft | This version | Why |
|---|---|---|
| Match on owner **or** destination | Match on **owner only** | Destination matching would burn any third party's escrow sent to a listed address, with no way to cancel. On the live ledger every targeted escrow has a listed owner anyway (section 3), so nothing is lost. |
| Destination checks left in place | Destination existence and Deposit Authorization skipped for burn targets | Otherwise enabling Deposit Authorization on the destination accounts during the voting window would block every burn. |
| Add a test account or test hook to the production account set | No test-only entries in production code | A test account's key is publicly derivable. See section 6 for how to test without it. |
---

## 2. Process and governance (read before coding)

- **The standards discussion comes first.** Open a discussion in `XRPLF/XRPL-Standards` and draft the XLS before, or at least alongside, the code. The code only matters if validators want the change.
- Activation requires more than 80% of trusted validators voting yes continuously for two weeks.
- A hard-coded list of accounts whose funds are destroyed has no precedent in the protocol. Expect this, not the C++, to be the main objection. The XLS must make that case on its own terms.
- If the change is not merged upstream, shipping it means a fork binary. Servers that do not run a binary supporting the amendment become amendment-blocked if it activates.
- **Do not push branches, open pull requests, or post discussions without the project owner's explicit go-ahead.**

---

## 3. The account set (verified on-ledger)

Checked against the public XRP Ledger at validated ledger **108393988** (2026-11-17):

- All 20 addresses below are valid and exist.
- **99 XRP escrows, totalling 31,100,000,000 XRP**, are owned by 8 of them. Total coins at that ledger: 99,985,546,579 XRP.
- Every one of those 99 escrows has a destination that is also in the list.
- **None has `CancelAfter`. None has a `Condition`.** `FinishAfter` ranges from 2026-12-01 to 2029-07-01.
- **Release schedule** (re-checked at ledger 108394393): 32 monthly releases from 2026-12-01 to 2029-07-01, unlocking at 00:00:00 UTC on the first of the month. The next, 2026-12-01, is 4 escrows holding 1,000,000,000 XRP; the other 95 escrows hold 30,100,000,000 XRP.
- **After the release of 2026-12-01** (ledger 108702369): 97 escrows, 30,800,000,000 XRP, in the same 8 wallets; 31 monthly releases from 2027-01-01 to 2029-07-01 (one billion XRP each, 800 million in the last). The next, 2027-01-01, is 3 escrows holding 1,000,000,000 XRP. Details in `ACCOUNT-EVIDENCE.md`, section 8.
- No escrow owned by an outside account points at a listed address.
- None of the 20 accounts currently has Deposit Authorization enabled.

| Address | Escrows owned | XRP in escrow |
|---|---|---|
| `rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK` | 17 | 5,000,000,000 |
| `rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5` | 16 | 5,000,000,000 |
| `rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op` | 16 | 5,000,000,000 |
| `rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o` | 16 | 5,000,000,000 |
| `rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn` | 12 | 4,000,000,000 |
| `r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp` | 12 | 4,000,000,000 |
| `rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T` | 5 | 1,600,000,000 |
| `rNASJdZjY9dToHnNURi3HAUku3duPwbtD1` | 5 | 1,500,000,000 |

The other 12 own no escrows today. They are kept in the set so that escrows they create later are covered.

```
r9NpyVfLfUG8hatuCCHKzosyDtKnBdsEN3  rfWPPQBYqYmoFMdVnjzXCagJbz5uajSBXL
rh2EsAe2xVE71ZBjx7oEL2zpD4zmSs3sY9  rhEwsCWDCVxDiKxGJAKM6VuXC8EFtJP5gQ
rncKvRcdDq9hVJpdLdTcKoxsS3NSkXsvfM  rp6aTJmW3nq1aKt3Jmuz4DPRxksT5PBjpH
rsjFB8mPWqiZgPUaVh8XYqdfa59PE2d5LG  rw2hzLZgiQ9q62KCuaTWuFHWfiX7JWg3wY
rDqGA2GfveHypDguQ1KXrJzYymFZmKxEsF  rGKHDyj4L6pc7DzRB6LWCR4YfZfzXj2Bdh
rHGfmgv54kpc3QCZGRXEQKUhLPndbasbQr  rMhkqz3DeU7GUUJKGZofusbrTwZe6bDyb1
```

**Where the list comes from (changed 2026-11-18).** The set is the 20 accounts Ripple declares as "Ripple Escrow Wallet #01" to "#20" in `https://ripple.com/.well-known/xrp-ledger.toml`; the evidence is in `ACCOUNT-EVIDENCE.md` and `evidence/`. The original draft list differed: it contained three exchange-labelled accounts (`rJ9Ey7Hb…`, `rPyCQm8E…`, `rPz2qA93…`) and two Ripple-linked accounts that Ripple does not declare (`rMQ98K56…`, `rKveEyR1…`), and lacked wallets #10, #11, #12, #13 and #16. The owner chose the 20 declared wallets. All 99 escrows sit in 8 of them, so the figures above are unchanged. Re-run the on-ledger check before submission; the numbers change monthly.

---

## 4. Files to change

| File | Action |
|---|---|
| `include/xrpl/protocol/detail/features.macro` | Register the amendment |
| `include/xrpl/protocol/BurnedEscrowAccounts.h` | **New.** Declares the lookup |
| `src/libxrpl/protocol/BurnedEscrowAccounts.cpp` | **New.** Defines the account set || `src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp` | Bypass locks, skip destination checks, burn |
| `src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp` | Refuse cancel for burn targets |
| `include/xrpl/tx/invariants/InvariantCheck.h` | New member on `XRPNotCreated` |
| `src/libxrpl/tx/invariants/InvariantCheck.cpp` | Teach `XRPNotCreated` about the burn |
| `src/tests/libxrpl/protocol/…` | **New** gtest for the account set |
| `src/test/app/Escrow_test.cpp` | Behaviour tests |
| `src/test/app/invariants/InvariantsEscrowNFT_test.cpp` | Invariant tests |
| `API-CHANGELOG.md` | Entry, if `src/xrpld/rpc/AGENTS.md` requires one for this change |

Paths that appeared in the earlier draft and **do not exist**: `src/xrpld/app/tx/detail/Escrow.cpp`, `src/xrpld/app/tx/detail/InvariantCheck.cpp`, `src/libxrpl/protocol/features.macro`. The namespace is `xrpl`, not `ripple`. Headers use `#pragma once`. Check that new files satisfy the header levelization rules in `CONTRIBUTING.md` and are picked up by the CMake build.

---

## 5. Implementation

All snippets are sketches that have **not been compiled**. Match the surrounding style and names in the repository.

### 5.1 Register the amendment

Add to the **top** of the list in `include/xrpl/protocol/detail/features.macro`:

```cpp
XRPL_FEATURE(EscrowBurn,                  Supported::Yes, VoteBehavior::DefaultNo)
```

- Start with `Supported::No`. Change to `Supported::Yes` only when the implementation and tests are complete (Feature.h, steps 1 and 3).
- Keep `VoteBehavior::DefaultNo`. Never `DefaultYes`.
- Do not touch `kNumFeatures`; it is computed from the macro file.
- The amendment ID is the first 256 bits of SHA-512 of the name. For `EscrowBurn`, computed independently: `9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90`. Confirm it against the built server's `feature` command.

### 5.2 The account set

`include/xrpl/protocol/BurnedEscrowAccounts.h`:

```cpp
#pragma once

#include <xrpl/protocol/AccountID.h>
#include <xrpl/protocol/STLedgerEntry.h>

#include <cstddef>

namespace xrpl {

/**
 * @brief Whether XRP escrows owned by this account are destroyed, rather than
 * delivered, once featureEscrowBurn is enabled.
 */
[[nodiscard]] bool
isBurnTargetEscrowOwner(AccountID const& owner);

/** @brief Number of accounts in the burn-target set. */
[[nodiscard]] std::size_t
burnTargetEscrowOwnerCount();

/**
 * @brief Whether this escrow entry is destroyed, rather than delivered, once
 * featureEscrowBurn is enabled.
 *
 * True for an XRP escrow owned by a burn-target account. The amendment itself
 * is not consulted here; callers check it.
 */
[[nodiscard]] bool
isBurnTargetEscrow(SLE const& escrow);

}  // namespace xrpl
```

```cpp
bool
isBurnTargetEscrow(SLE const& escrow)
{
    return isXRP(escrow[sfAmount]) && isBurnTargetEscrowOwner(escrow[sfAccount]);
}
```

`isBurnTargetEscrow` is the only place the two conditions are combined. `EscrowFinish`, `EscrowCancel` and the invariant all call it, so they cannot disagree.

`src/libxrpl/protocol/BurnedEscrowAccounts.cpp` builds a `static const` set once from the 20 base58 strings in section 3. Requirements:

- **A string that fails to parse, or a duplicate, must abort** using `logicError(...)` from `xrpl/basics/contract.h`. It must never be silently skipped: a dropped entry changes consensus behaviour without any visible error.
- No mutable state, no registration function, no test-only entries.

### 5.3 `EscrowFinish::doApply`

The time-lock checks are in `doApply`, not `preclaim`. `preclaim` needs no change.

Per `transactors/AGENTS.md`, the amendment is checked in one place. Right after the `if (!escrow)` block:

```cpp
if (ctx_.view().rules().enabled(featureEscrowBurn) && isBurnTargetEscrow(*escrow))
    return burnEscrow(ctx_, escrow);
```

Everything after that line is the upstream code for an ordinary finish, with one refactoring: the crypto-condition block is a file-local function, `checkEscrowCondition(ApplyContext const&, SLE const&)`, because both paths need it. (An earlier version, up to commit `e2f4f1ba8`, tested a `burnTarget` boolean in five places inside the ordinary path. Commit `dd183c5` replaced that with the single branch. The behaviour is the same except under the unsupported `SmartEscrow` amendment, see below.)

`burnEscrow(ApplyContext&, EscrowEntryW&)` is a file-local function that does, in order:

1. **Crypto-condition.** `checkEscrowCondition`; return its error if any.
2. **Directory removal.** From the owner's directory, and from the destination's if the escrow has `sfDestinationNode`. The destination account is never read: it may not exist.
3. **Reserve release.** One `decreaseOwnerCountForObject` call. The `recycleReserve` ordering of the ordinary path does not matter here, because a burn creates no holding.
4. **Destruction.** `ctx.destroyXRP(amount.xrp())`. The call is on the `ApplyContext`; `ctx.view()` returns an `ApplyView`, which has no such method.
5. **`escrow.erase()`.**

A burn therefore skips the time locks, the destination checks (`tecNO_DST`, `verifyDepositPreauth`) and the release-function block. The last matters only under `SmartEscrow`, which is `Supported::No`: before `dd183c5` a burn target carrying bytecode returned `tecFAILED_PROCESSING` like any other such escrow, and now it is burned. `preclaim`'s rules for such an escrow (the transaction must carry `sfGas`, and so on) still apply to a burn.

The credential check in `preclaim` (`credentials::valid`) also still applies to a burn. That is deliberate: every transaction that names a credential is refused if the credential is not valid, and a burn is not made a special case.

### 5.4 `EscrowCancel::doApply`

Immediately after the `if (!escrow)` block, before the `sfCancelAfter` checks:

```cpp
if (ctx_.view().rules().enabled(featureEscrowBurn) && isBurnTargetEscrow(*escrow))
    return tecNO_PERMISSION;
```

This has no effect on the current escrows (none has `CancelAfter`, so they are already uncancellable). It only matters for escrows a listed account creates in future.

### 5.5 `XRPNotCreated` invariant

Current behaviour: `drops_` is a `boost::multiprecision::int128_t` running total of XRP change across account roots, payment channels, escrows and sponsorships. `finalize` fails if `drops_ > 0`, then fails if `-drops_ != fee.drops()`.

Changes:

- **Header:** add `boost::multiprecision::int128_t burnedEscrowDrops_ = 0;`
- **`visitEntry`, `case ltESCROW` in the `before` switch:** when `isDelete` and `isBurnTargetEscrow(*before)`, also add the amount to `burnedEscrowDrops_`. Keep the existing `drops_ -= …` line.
- **`finalize`:** name the `tx` and `view` parameters and replace the second check:

  ```cpp
  // A finished burn-target escrow destroys its XRP on top of the fee.
  boost::multiprecision::int128_t expected = fee.drops();
  if (view.rules().enabled(featureEscrowBurn) && tx.getTxnType() == ttESCROW_FINISH)
      expected += burnedEscrowDrops_;

  if (-drops_ != expected)
  {
      // existing failure log and return false
  }
  ```

Because the comparison stays an exact equality, the invariant now also *requires* the burn: an `EscrowFinish` that deleted a burn target but credited the XRP somewhere would fail. Any other transaction type deleting a burn-target escrow without returning the XRP still fails. Update the class's Doxygen comment to describe the exception.

### 5.6 Interaction checklist (from `src/libxrpl/tx/AGENTS.md`)

Confirm and, where relevant, test each: invariants (5.5), fees, Deposit Authorization (5.3 step 2), Batch inner transactions, Permission Delegation, Credentials on the submitting account, numeric overflow, and the Sponsor reserve path (`recycleReserve`). Token escrows are out of scope: the `isXRP` test excludes them.

---

## 6. Tests

Test accounts cannot be burn targets, because their addresses are not in the set and must not be added. Tests therefore need a ledger that already contains an escrow entry whose `sfAccount` is one of the real addresses. Nobody needs that account's key: the `EscrowFinish` is signed by an ordinary test account.

**Recommended approach** (the existing pattern is in `src/test/app/Regression_test.cpp`: it builds `next` with `std::make_shared<Ledger>(*closed, …)`, wraps it in `OpenView accum(&*next)`, calls `xrpl::apply(env.app(), accum, tx, TapNone, env.journal)`, then `accum.apply(*next)` and reads `next->header().drops`; see also `src/test/app/invariants/InvariantsBase.*`, which manipulates state through an `ApplyContext`):

1. Build the next ledger from `env.closed()`.
2. Insert an account root for a listed address, an owner directory, and an escrow entry (`sfAccount` = listed address, `sfFinishAfter` far in the future) using a sandbox so directory bookkeeping is correct.
3. Apply an `EscrowFinish` from a normal test account and inspect the result.

Changes made to the open ledger with `OpenLedger::modify` do **not** survive `env.close()`, so do not rely on that.

### Cases to cover

In `Escrow_test.cpp` (suite `xrpl.app.Escrow`):

- Amendment **disabled**, burn-target escrow, before `FinishAfter` → `tecNO_PERMISSION`.
- Amendment **enabled**, same escrow, before `FinishAfter` → `tesSUCCESS`, and:
  - escrow entry is gone, owner's `OwnerCount` dropped by one;
  - destination balance unchanged;
  - after applying the view to the ledger, `header().drops` fell by exactly the escrow amount plus the fee. (The open view does not update the header's coin count; read it from the applied ledger.)
- Enabled, destination has Deposit Authorization → still `tesSUCCESS`.
- Enabled, destination account does not exist → still `tesSUCCESS`.
- Enabled, `EscrowCancel` on a burn target with an elapsed `CancelAfter` → `tecNO_PERMISSION`.
- Enabled, **non-target** escrow → unchanged behaviour (time lock enforced, destination credited).
- Enabled, burn-target escrow whose `sfFinishAfter` has **already passed** → still burned, destination not credited.
- Add `testWithFeats(all - featureEscrowBurn);` to `run()` so the existing suite runs both ways.

In `InvariantsEscrowNFT_test.cpp` (suite `xrpl.app.InvariantsEscrowNFT`), using `doInvariantCheck`:

- Enabled, `ttESCROW_FINISH`, a **non-target** XRP escrow erased without crediting anyone → fails with `XRP net change of … doesn't match fee`.
- Enabled, a burn-target escrow erased under a transaction type **other than** `ttESCROW_FINISH` → fails.
- **Disabled**, burn-target escrow erased under `ttESCROW_FINISH` → fails.
New gtest under `src/tests/libxrpl/protocol/`:

- `burnTargetEscrowOwnerCount() == 20`.
- Each of the 20 addresses parses and is a member; an unrelated address is not.
- `isBurnTargetEscrow` on hand-built entries: true for a listed owner with an XRP amount, with or without `sfFinishAfter`; false for an unlisted owner and for a non-XRP amount.

---

## 7. Build and verify

Follow `BUILD.md` exactly (compiler, Conan profile and remote setup). The commands it gives for a single-configuration release build, run from a build directory inside the checkout:

```bash
conan install .. --output-folder . --build missing --settings build_type=Release
```

```bash
cmake -DCMAKE_TOOLCHAIN_FILE:FILEPATH=build/generators/conan_toolchain.cmake -DCMAKE_BUILD_TYPE=Release -Dxrpld=ON -Dtests=ON ..
```

```bash
cmake --build . --parallel 8
```

Then:

```bash
./xrpld --unittest=xrpl.app.Escrow
```

```bash
./xrpld --unittest=xrpl.app.InvariantsEscrowNFT
```

```bash
./xrpld --unittest --unittest-jobs 8
```

Also run the gtest binaries (`xrpl_tests`, `xrpld_tests`), `pre-commit`, and `clang-tidy` as described in `CONTRIBUTING.md`. The full `--unittest` run matters: other escrow suites (`EscrowToken`, `EscrowSmart`) and every invariant suite must still pass.

The project owner's machine is Windows. Build on Linux (WSL2 or the repository's Nix shell) unless `BUILD.md` says the Windows toolchain is currently supported.

---

## 8. Done means

- [ ] Full unit-test run passes with the amendment both enabled and disabled.
- [ ] All cases in section 6 exist and pass.
- [ ] `pre-commit` and `clang-tidy` are clean on changed files.
- [ ] Amendment ID from the built server matches section 5.1.
- [x] Commits on the local branch `feat/escrow-burn`, message per `CONTRIBUTING.md`, pushed only to the private repository `xrpmember-ship-it/EscrowBurn`.
- [ ] `XLS-XXXX-burn-the-escrow.md` draft containing: motivation, the exact rule changes from section 1, the account list with its sourcing, the amendment ID, the invariant argument from section 5.5, and the on-ledger figures from section 3 with their ledger index.
- [ ] A short report listing anything in this handoff that did not match the repository and how it was resolved.

---

## 9. Decisions still open for the project owner

These are choices, not bugs. The handoff takes the first option in each case.

1. **Escrows with a crypto-condition.** Left as-is: a burn target with a `Condition` still needs its fulfillment. None of the current 99 has one, but a listed account could create such escrows in future. The alternative is to bypass conditions for burn targets too.
2. **New escrows from listed accounts after activation.** Allowed, and immediately burnable by anyone. The alternative is to refuse `EscrowCreate` from listed accounts.
3. **The 12 listed accounts that own no escrows.** Kept. The alternative is to list only the 8 current owners.
4. **Timing.** There is no date in the code; the rules apply from the ledger in which validators enable the amendment. Until then, each monthly release that unlocks (next on 2027-01-01) can be finished normally by its owner, so the amount burned is whatever listed-owner escrow remains at enablement: 30.8 billion XRP as of 2026-12-01, less about 1 billion for each month that passes first.
5. **Escrows already unlocked but unfinished at enablement.** Treated as burn targets like any other. The alternative is to exempt escrows whose `sfFinishAfter` has already passed.
