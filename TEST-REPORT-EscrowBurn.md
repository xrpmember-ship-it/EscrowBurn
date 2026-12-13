# EscrowBurn amendment: test report

Date: 2026-11-19; updated 2026-11-20 with the tests in sections 5.9 and 6, and again with the final commit and its tests in section 7. On 2026-11-21 the unit tests of the stock build at the final commit were added (section 7.3), a rehearsal of the two default Linux jobs of the project's CI (section 7.11), and a rehearsal of its whole-server sanitizer builds (section 7.12). Code under test: branch `feat/escrow-burn`, final commit `dd183c5`, in the private repository `xrpmember-ship-it/EscrowBurn` (six commits on top of `XRPLF/rippled` `develop` at `4d9c957`).

The tip of the branch is now five commits further: `ca1a06f`, made on 2026-11-21, `25b40bd`, `8f28b0f` and `22a38a2`, made on 2026-11-22, and `52a8b31`, made on 2026-11-24. The first two add unit-test cases and coverage marks and do not change the compiled server code. The third answers a second independent review: it adds one check to the burn, for an expired credential, and more unit tests, so it does change the compiled server code. The fourth answers that reviewer's follow-up with stronger unit tests and one comment, and leaves the compiled server code as the third made it. The fifth answers a third review: it makes the supply invariant accept a burn only from an `EscrowFinish` that succeeded, so it changes the compiled server code a second time. All unit tests were repeated on each (sections 7.13 to 7.17). On 2026-11-24 and 2026-11-25 the network tests and the randomized tests were repeated on the tip, `52a8b31` (section 7.18); the sanitizer runs, the coverage measurement and the CI rehearsals were not. Everywhere else in this report, "the final commit" means `dd183c5`.

On 2026-11-25 the code was moved onto the upstream release branch: tag `3.5.0-rc1`, branch `feat/escrow-burn-3.5.0-rc1`, commit `6fc9450`. The unit tests, the network tests and the randomized tests were run again on servers built from it, with one network test added, from 2026-11-25 to 2026-11-27 (section 7.19). On 2026-11-28 `clang-tidy` was run on that code. A follow-up commit, `3f1d326`, then added one comment and is the branch's tip; its compiled code is the same. On 2026-12-01 the CI rehearsal and the sanitizer rehearsal were repeated on that tip, on GitHub's machines, and all five jobs passed (section 7.20); the network tests were not repeated on it. A server offered to validator operators would be built from an upstream release, not from `feat/escrow-burn`.

On 2026-12-04 upstream published the final release 3.5.0, and the code was moved onto that tag: branch `feat/escrow-burn-3.5.0`, commit `1cb8ea4`, with no change to the amendment's source. On 2026-12-12 and 2026-12-13 the unit tests, the six network and randomized tests and the 35-validator run were repeated on servers built from it, and all passed (section 7.21). A server offered to validator operators would now be built from this branch. The CI and sanitizer rehearsals were not repeated on it.

Sections 4 to 6 report the tests of the previous commit, `e2f4f1ba8`. After them one function was restructured, without changing behaviour on any network; section 7 describes that change and the tests repeated on the final commit, with further tests that had not been done before.

## 1. Verdict

Every test in the final runs passed, and an independent review of the code found no consensus-breaking defect. A second independent review, of a later commit, found one difference between the code and the specification and five weaknesses in the tests and the documents. None was critical, and all six are addressed (section 9.1). A third independent review, of the commit after that, found no critical, high or medium defect and reported three low findings: two were taken up, and one was a misreading (section 9.2). The second reviewer then read the commit made in answer and found no new defect in the code.

Some things went wrong along the way, and all of them are recorded in this report: one unit-test run and two network attempts were stopped, the first 35-validator run logged 23 error lines during one minute, and the first attempt at the randomized test had runs that failed or did not start. On the final commit, two more unit-test runs and one network randomized run were stopped, a sanitizer run raised an alarm the tool itself announces as false, and seven error lines were logged: one in a network randomized run and six in the 35-validator run. **None of these was caused by the amendment's code.** The causes were the test machine (short of memory and disk space while another program was using it, and twice a disk that stalled for about ten seconds), the test setup, an upstream test, the upstream test runner (which ends its test processes when the machine stalls for a few seconds), and faults and wrong expectations in the test scripts. One fault was in the script that formats the appendices, which rounded some supply figures; it is corrected (section 7.10). In the rehearsal of the project's sanitizer builds on GitHub's machines, five of eight jobs did not finish: GitHub's machine, which has 8 GB of memory, killed the test process or the compiler in four of them, and was lost without leaving a log in the fifth. One of the four was a control run on the base commit without the amendment, and it stopped at the same place as the final commit. The eighth job ran every test suite in a process of its own and completed the address-sanitizer tests with no report (section 7.12). Sections 4.3, 5.6, 5.7, 6.8, 7.9, 7.10 and 7.12 give the evidence for each. When the 35-validator run was repeated on an undisturbed machine, the logs contained no error line. When the network and randomized tests were run again on the tip of the branch, `52a8b31`, no run was stopped, and no server that has the amendment logged an error line (section 7.18). When the code was moved onto upstream `3.5.0-rc1`, the first build failed for want of one include line in the amendment's source, which was added; the 35-validator run was cut off once when the computer went to sleep, and passed when repeated; and 21 error lines were logged by servers that have the amendment, all while the machine was stalling and none in a ledger that held a transaction (section 7.19).

| Evidence | Result |
|---|---|
| New unit tests for the amendment (`xrpl.app.EscrowBurn`) | 34 cases, 0 failures |
| Account-list unit tests (`BurnedEscrowAccounts`) | 3 of 3 passed |
| All existing `xrpld` unit-test suites, on two builds | 258 suites, 1.3 million checks, 0 failures on each |
| All separate `xrpl_tests` unit tests, on two builds | 1,225 passed, 1 skipped (an upstream test unrelated to escrows) |
| Unit tests with the server's internal assertions enabled | Passed (the second of the two builds) |
| Formatter, linter, spelling and module-dependency checks | All pass (section 4.4) |
| Private network of 35 validators, 4-hour majority period | 38 of 38 cases passed, 184 checks, 50 individually verified transactions plus 98 burns |
| Voting on that network | 28 of 35 is not a majority; 29 is; the majority was lost, regained, and then held for 4 hours 6 minutes until activation |
| Whole-ledger audit after burning every escrow | Supply equals all balances plus all escrows; all 35 validators agree; no invariant failure or fatal message in any log |
| Errors in the 35 server logs | 23 lines, all within one minute, hours before activation, while the machine was overloaded; not caused by the code (section 5.6) |
| The same 35-validator run repeated with nothing else running | 38 of 38 cases passed; **0 error lines** in the 35 logs (section 5.9) |
| Network with servers that do not have the amendment (10 validators and one other server; main-network amendments) | 46 of 46 cases passed. Those servers work normally until activation, warn their operators from the majority on, stop at activation, and rejoin within seconds once upgraded; the rest of the network carries on (section 6.2) |
| A finish attempted ledger after ledger until activation, in two runs | Refused every time up to and including the activation ledger; burned in the next ledger (section 6.3) |
| Transactions signed by a listed wallet, token escrows, Batch (5 validators, assertions enabled, main-network amendments) | 52 of 52 cases passed; 0 error lines. Escrows a listed wallet creates after activation are burned at once; its token escrows are not burned; burns inside a Batch are accounted for (sections 6.4 to 6.6) |
| Randomized test against an independent model | 450,282 random transactions in 300 runs: no result, balance or supply figure differed from the model (section 6.7) |
| Build with the amendment against the build without it, amendment not enabled | Identical results and identical ledgers: 150,089 random transactions in 100 paired runs, and the mixed network's ledgers before activation |
| Account list checked against the ledger's full history and the whole current ledger | The 20 listed wallets are the only accounts under those signers that have ever owned an escrow (section 8) |
| **Final commit `dd183c5`:** all unit tests, on two builds (the source as committed, and with assertions enabled) | 258 suites, 1.3 million checks, 0 failures on each; the amendment's suite now has 42 cases (section 7.3) |
| Final commit: network in which two validators run the released server 3.4.1 | 46 of 46 cases passed. The 3.4.1 validator warns its operator, stops at activation and rejoins within 10 seconds once upgraded (section 7.4) |
| Final commit: listed-wallet, token and Batch scenarios, with six new cases (signer-list signing, two more Batch modes, credentials, three token settings) | 58 of 58 cases passed; 0 error lines (section 7.5) |
| Final commit: randomized test on three builds | 600,355 random transactions in 400 runs, no difference from the model. With the amendment not enabled, identical to the base build and to release 3.4.1 (section 7.6) |
| Final commit: randomized test on a network | 36,566 random transactions through consensus, no difference from the model. Six validators on three builds stayed in agreement with the amendment not enabled (section 7.7) |
| Final commit: memory-error and undefined-behaviour checks on the escrow, Batch and invariant suites; coverage | 0 sanitizer reports. Every line of the amendment's own logic is executed by the unit tests (section 7.8) |
| Final commit: 35 validators, 4-hour majority period | 38 of 38 cases passed, with the same votes and the same amount burned as on the previous commit. 6 error lines, all at one moment 65 minutes before activation, when the test machine's disk stalled for ten seconds (section 7.9) |
| Final commit: rehearsal of the two Linux build-and-test jobs the project's CI starts by default (GCC 15 Debug with coverage, Clang 23 Release; warnings treated as errors), on GitHub's machines | Both jobs passed every step: 258 suites and 0 failures on each, 1,226 separate tests passed and 1 skipped on each. Of the 70 added lines the coverage report counts, 68 are executed (section 7.11) |
| Final commit: rehearsal of the project's whole-server sanitizer builds, on GitHub's machines | Undefined-behaviour sanitizer, Clang 23 Debug and GCC 15 Debug: both passed every step, 258 suites and 0 failures on each, **0 sanitizer reports**. Address sanitizer, Clang 23 Release, every suite in a process of its own: passed every step, 258 suites, 0 failures, **no memory-error report**. Run as one process the same build ran out of the machine's memory, and so did the base commit without the amendment (section 7.12) |
| **Follow-up commit `ca1a06f`** (a test that burns a sponsored escrow; coverage marks): all unit tests, on the same two builds | 258 suites, 5,386 cases, 0 failures on each; the amendment's suite now has 44 cases. The compiled server code is identical to that of `dd183c5` (section 7.13) |
| **Second follow-up commit `25b40bd`** (tests that an MPT escrow of a listed wallet is not burned): all unit tests, on the same two builds | 258 suites, 5,389 cases, 0 failures on each; the amendment's suite now has 47 cases. Only test files changed (section 7.14) |
| **Third follow-up commit `8f28b0f`** (the findings of the second review: one check added to the burn, stronger unit tests): all unit tests, on the same two builds | 258 suites, 5,398 cases, 0 failures on each; the amendment's suite now has 56 cases. The server code differs from that of `dd183c5` by one check; the other tests were not repeated on it (section 7.15) |
| **Fourth follow-up commit `22a38a2`** (the follow-up review: the Batch rollback case checks the inner results, and four more cases and checks): all unit tests, on the same two builds | 258 suites, 5,404 cases, 0 failures on each; the amendment's suite now has 62 cases. The compiled server code is that of `8f28b0f` (section 7.16) |
| **Fifth follow-up commit `52a8b31`** (the third review: only an `EscrowFinish` that succeeded may destroy a burn target's XRP; four more invariant cases): all unit tests, on the same two builds | 258 suites, 5,404 cases, 0 failures on each; the amendment's suite has 62 cases and 110 more checks. The server code differs from that of `dd183c5` by one check and one condition (section 7.17) |
| **Tip `52a8b31`:** the network and randomized tests again, with the same scripts and settings (35 validators with a 4-hour majority period; mixed network with release 3.4.1; listed-wallet, token and Batch scenarios; randomized test on three builds; randomized tests through consensus) | All passed at the first attempt: 38 of 38, 46 of 46 and 58 of 58 cases; 600,329 random transactions in 400 runs and 35,302 through consensus, with no difference from the model. No error line, fatal message or invariant failure on any server that has the amendment. The sanitizer runs and the CI rehearsals were not repeated (section 7.18) |
| **Release candidate `6fc9450`:** the code on upstream `3.5.0-rc1`. All unit tests on three builds (upstream without the amendment, the stock build, the test variant); the five network and randomized tests of the row above; and a mixed network in which the validators without the amendment run unpatched `3.5.0-rc1` | Unit tests: 0 failures on each build, 264 suites without the amendment and 265 with it. Network: 38 of 38, 46 of 46, 46 of 46 and 58 of 58 cases; 600,341 random transactions in 400 runs and 36,490 through consensus, with no difference from the model. One 35-validator attempt was cut off by the computer's sleep and repeated. 21 error lines on servers that have the amendment, from two machine stalls. `clang-tidy` found one include line without its "keep" comment; the follow-up commit `3f1d326` adds the comment and leaves the compiled code identical (section 7.19) |
| **Release candidate, tip `3f1d326`:** the CI rehearsal and the sanitizer rehearsal repeated on GitHub's machines (Clang 23 Release; GCC 15 Debug with coverage; undefined-behaviour sanitizer on Clang 23 Debug and GCC 15 Debug; address sanitizer on Clang 23 Release with every suite in a process of its own) | All five jobs passed every step at the first attempt: 265 suites and 0 failures on each, 1,284 separate tests passed and 1 skipped on each, 0 sanitizer reports from the embedded tests. All 71 added lines the coverage report counts are executed. `xrpl_tests` of the address-sanitizer build prints a leak report on exit, as in section 7.12; a sixth job, the same build of `3.5.0-rc1` without the amendment, printed the same report (section 7.20) |
| **Release `1cb8ea4`:** the code on upstream `3.5.0`, the final release. All unit tests on three builds (upstream without the amendment, the stock build, the test variant); the six network and randomized tests; the 35-validator run | Unit tests: 0 failures on each build, 268 suites without the amendment and 269 with it. Network: 38 of 38, 46 of 46, 46 of 46 and 58 of 58 cases; 600,346 random transactions in 400 runs and 36,709 through consensus, with no difference from the model. No test run was stopped, and no server that has the amendment logged an error line. One build was stopped because the test computer's drive was full, and was repeated (section 7.21) |
| Independent code review | No consensus-breaking defect; one hardening item fixed, test gaps closed. The four items first left open are resolved in the final commit (section 9) |
| Second independent review, by another AI, of `25b40bd` | No critical or high defect; six findings, two rated medium and four low. All six were confirmed and addressed in commit `8f28b0f` and in the documents. In two follow-up rounds the reviewer asked for three more corrections, which were made in `22a38a2`, and then closed every item with no further change requested. It did not build or run the server (sections 7.15, 7.16 and 9.1) |
| Third independent review, by a third AI, of `22a38a2` | No critical, high or medium defect; three low findings. One led to a change in the supply invariant (`52a8b31`), one to an addition to the proposal, and one was a misreading of the diff. It worked from attached files and did not build or run the server. The second reviewer then read the commit made in answer to it: no transaction changes its result, no new defect in the code, and one outdated paragraph in the proposal, now corrected (sections 7.17 and 9.2) |

**What this does and does not establish.** The amendment behaved exactly as specified in every case tried. Testing cannot prove a consensus change is free of defects. Section 10 lists what was not tested; the most important gaps are that there has been no review by a human protocol engineer and that the project's own CI has not run. Its two default Linux jobs passed in a rehearsal (section 7.11), and so did three of its eight whole-server sanitizer builds: two with the undefined-behaviour sanitizer, and one with the address sanitizer, which had to run every test suite in a process of its own to fit the machine's memory (section 7.12). Its other five sanitizer builds and its macOS, Windows, ARM and packaging jobs remain untested. Those rehearsals ran on the code as built on `develop`; the same five jobs passed again on the release candidate (section 7.20).

## 2. What the amendment does

Once validators enable `EscrowBurn` (amendment ID `9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90`):

1. An escrow is a *burn target* if it holds XRP and its owner is one of the 20 accounts Ripple declares as "Ripple Escrow Wallet #01" to "#20".
2. `EscrowFinish` on a burn target destroys the escrowed XRP instead of delivering it. The total supply falls by that amount.
3. For a burn target, the unlock time, the cancel time and every check on the destination are ignored. A crypto-condition must still be fulfilled.
4. `EscrowCancel` on a burn target is refused (`tecNO_PERMISSION`), so the XRP cannot return to its owner.
5. Every other escrow behaves as before. That includes token escrows owned by a listed wallet, and escrows that pay a listed wallet.
6. The supply invariant accepts the reduction only for an `EscrowFinish` that removes a burn target, and rejects any other transaction that removes one.
7. Until the amendment is enabled, nothing changes.

Two consequences worth stating plainly, both demonstrated in section 5:

- **Anyone can trigger the burn.** `EscrowFinish` can be submitted by any account, and the time locks no longer apply, so all listed escrows can be burned immediately after activation. In the test, the last 98 escrows (30.6 billion XRP) were burned across 9 ledgers, in under a minute.
- **Escrows that have already unlocked are burned too.** An escrow whose release date has passed but which nobody has finished is still a burn target.

## 3. The build that was tested

| Item | Value |
|---|---|
| Source | commit `e2f4f1ba8`, branch `feat/escrow-burn` |
| Change size | 11 files, 1,192 lines added, 20 removed (about 965 of the added lines are tests) |
| Compiler | GCC 15.2.0, C++23, Linux x86-64 (Ubuntu under WSL 2) |
| Build type | Release, with tests (`-Dxrpld=ON -Dtests=ON`) |
| Dependencies | Built with Conan 2.33.0 from the project's own recipe list |
| Reported version | `0.0.0-dev+4d9c957`. The suffix names the upstream base commit, because the build copy has no git metadata; the code is `e2f4f1ba8`. |

Commit `e2f4f1ba8` differs from the previously tested `065cda152` only in formatting and in the test file (section 4.4). No production logic changed.

This section and sections 4 to 6 describe commit `e2f4f1ba8` and its builds. The final commit, `dd183c5`, restructured one function after those tests; its change, its builds and the tests repeated on it are in section 7.

Two builds of this commit were made and tested, and a third build without the amendment was made for comparison:

| Build | What it is | Used for |
|---|---|---|
| **Stock** | The source exactly as committed | All unit tests; a 5-validator and a 12-validator rehearsal; the mixed network (section 6.2); the randomized test (section 6.7) |
| **Test variant** | The same source with two differences, described below | All unit tests again; both 35-validator runs (section 5); the listed-wallet, token and Batch run (sections 6.3 to 6.6) |
| **Base** | The upstream commit `4d9c957` the amendment is built on, with none of the amendment's changes. Same compiler, dependencies and Release settings; the server only, without the unit tests. Reports version `0.0.0-base+4d9c957` | The servers "without the amendment" in the mixed network; the comparison runs of the randomized test |

The test variant differs from the stock build in two ways, neither of which is in the code branch. The source difference is `build/test-variant.patch` in the documents branch:

1. **Assertions are enabled** (`-Dassert=ON`). The server's internal consistency checks, normally compiled out of a Release build, are active and abort the process if one fails.
2. **Smaller memory blocks.** `xrpld` reserves fixed blocks of 40 to 60 MB for ledger items (`SlabAllocatorSet` in `include/xrpl/shamap/SHAMapItem.h`), about 320 MB per process whatever the size of the ledger. Thirty-five such processes need about 11 GB and do not fit in the 7.8 GB available on the test machine. The variant reserves 2 to 3 MB per block instead, which brings a validator to between 90 and 150 MB. This changes how memory is requested from the operating system and nothing else; no transaction, ledger or consensus code is touched. It is still a difference from the stock build, which is why every unit test was run again on the variant.

## 4. Unit tests

### 4.1 New suite: `xrpl.app.EscrowBurn`

The tests cannot sign for the real listed accounts, so they write a listed account's escrow directly into a test ledger and then finish or cancel it from an ordinary account. Each behaviour test runs under three amendment combinations (all amendments; without `SmartEscrow`; without the two reserve-accounting amendments), because those change code paths the burn passes through.

| Test | What it establishes |
|---|---|
| Finish burns a locked escrow | A ten-year-locked listed escrow is removed; neither owner nor destination receives XRP; owner's object count drops; a second finish fails |
| Burn reduces the XRP supply | In a closing ledger, total supply falls by exactly the escrow amount plus the fee |
| Burns inside a Batch | Two burns as inner transactions of one batch; supply falls by both amounts plus the batch fee (destroyed XRP passes through two nested views) |
| Token escrow is not a burn target | A listed wallet's locked token escrow is not finished, stays in the ledger, and no XRP is destroyed |
| Deposit Authorization does not block a burn | Destination requires authorization the sender lacks; the burn still succeeds, while an ordinary escrow to the same destination is refused |
| No destination account needed | Destination does not exist; the burn succeeds |
| Cancel is refused | Cancel fails even after the cancel time; finish then burns it |
| Already-unlocked escrow is burned | Finish time in the past; burned |
| Condition still applies | Without the fulfilment the finish fails; with it, the escrow is burned |
| Other escrows unchanged | Ordinary locked, unlocked and cancellable escrows behave as before; an escrow paying a listed wallet is delivered |
| Amendment disabled | A listed wallet's escrows are ordinary: locked ones cannot be finished, unlocked ones are delivered, expired ones can be cancelled |
| Supply invariant, 9 cases | Allows the burn; rejects delivering a burn target, removing one with any other transaction (whether the XRP is destroyed or returned), and destroying an ordinary escrow; unchanged behaviour when disabled |

### 4.2 Account list: `BurnedEscrowAccounts`

The list is stated a second time in the test, so an edit to the production list fails until the test is changed too. The tests also check that an unlisted account is not matched, and that only an XRP escrow *owned* by a listed account is a burn target.

### 4.3 Existing suites

All 258 suites pass, including the ones that exercise escrows and invariants directly:

| Suite | Checks | Failures |
|---|---|---|
| `xrpl.app.Escrow` | 9,516 | 0 |
| `xrpl.app.EscrowToken` | 28,923 | 0 |
| `xrpl.app.InvariantsEscrowNFT` | 517 | 0 |
| `xrpl.app.InvariantsMisc` | 2,562 | 0 |

The test framework enables every registered amendment by default, so the existing suites ran with `EscrowBurn` switched on and still passed unchanged.

Results at commit `e2f4f1ba8`:

| Build | `xrpld --unittest` | `xrpl_tests` |
|---|---|---|
| Stock | 258 suites, 5,376 cases, 1,304,057 checks, 0 failures | 1,225 passed, 1 skipped |
| Test variant (assertions on) | 258 suites, 5,376 cases, 1,304,054 checks, 0 failures | 1,225 passed, 1 skipped |

The skipped test and three disabled tests are upstream's and unrelated to escrows. The two totals differ by 3 checks out of 1.3 million. The suite responsible was traced on the final commit (section 7.3): `xrpl.protocol.STAccount` has three checks that are compiled only when assertions are off. Both runs report zero failures.

**One run was discarded: cause in the test machine, not in the code.** The first unit-test run of the stock build at this commit aborted: four AMM suites did not complete and two test processes crashed. At that same moment a 1.8 GB file was being copied inside the same virtual machine, which has 7.8 GB of memory. One of the four suites passed when run alone straight afterwards, and the complete run repeated with nothing else running passed in full, as did the later run on the variant. The suites concerned are unrelated to escrows. Its log is `private-network/logs-35-validators/unit-tests-disturbed-run.log`. In it all four test processes print `Assuming parent died, exiting.`: the upstream test runner ended them because their parent process had stalled. Section 7.10 describes this mechanism for a second occurrence.

### 4.4 Formatter, linter and other project checks

The project's own checks were run locally on the change, with the tool versions the project pins.

| Check | Tool | Result at `e2f4f1ba8` |
|---|---|---|
| Formatting | `clang-format` 23.1.3 (the version in `.pre-commit-config.yaml`) | No differences in any changed file |
| Include style, `#pragma once`, doc-comment style, test names | The project's scripts in `bin/pre-commit/` | No changes required |
| Static analysis | `clang-tidy` 23.1.4 with the project's `.clang-tidy`, warnings as errors | 0 diagnostics in all 7 changed translation units |
| Spelling | `cspell` with the project's dictionary | 0 issues in 11 files |
| Module dependencies | The project's levelization script | Output unchanged from upstream |

Getting there needed one commit (`e2f4f1ba8`): the formatter re-wrapped the two address lists and three other lines, and `clang-tidy` reported 21 findings, all in the new test file (three unchecked `optional` accesses in test helpers, the rest initializer style). All were fixed. None was in production code.

Two more of the CI's jobs need no build. They were run locally on 2026-11-21, on a clean copy of the source tree of the final commit `dd183c5`:

| CI job | What it does | Result at `dd183c5` |
|---|---|---|
| `check-rename` | Runs the project's eight naming scripts and fails if they change any file | All eight exit 0; no file changed |
| `check-autogen` | Regenerates the protocol wrapper classes and fails if a generated file differs from the committed one | Generation completed; of the 224 generated files in the commit it wrote 214 again, and none differs. The amendment changes none of the generator's inputs |

The log is `private-network/logs-new-tests/ci-checks-dd183c5.log`; the scripts are `build/wsl_ci_checks.sh` and `build/wsl_ci_autogen.sh`. The generator ran under Python 3.14, the version on the test machine; the CI uses 3.13.

**The project's CI itself has not run.** It runs on XRPLF's own build machines (Linux, macOS and Windows, several compilers, sanitizers) and starts only for a pull request against `XRPLF/rippled`, which is a public step that has not been taken. The local checks above cover the CI's formatting, lint, module-dependency, naming and generated-code jobs. Of its build-and-test jobs, the default set for a pull request is GCC Debug with coverage and Clang Release on Linux, a Release build on macOS and one on Windows; the full set adds ARM, whole-server sanitizer builds and packaging. The two Linux jobs of the default set were rehearsed on GitHub's machines and passed (section 7.11), and so did three of the eight sanitizer builds of the full set (section 7.12). The others remain untested.

## 5. Private network demonstration

This is a real XRP Ledger network in miniature, not a simulation of one: 35 separate `xrpld` server processes, each with its own validator key and its own databases, exchanging proposals and validations over the peer protocol and reaching consensus exactly as main-network servers do. It is private in that the 35 trust only each other and are not connected to the main network. The main network's default validator list has about 35 validators, which is why that number was used.

### 5.1 Setup

- 35 validators on one machine, all running the test variant described in section 3. Each validator is connected to eight others (four neighbours on either side of a ring), so messages are relayed, as on a real network.
- The starting ledger contains Ripple's 20 declared escrow wallets with their main-network balances, and an **exact copy of all 99 XRP escrows** those wallets owned on the main network at ledger 108414176: same owners, amounts, unlock dates and ledger indexes, totalling 31,100,000,000 XRP in 8 wallets.
- 13 extra escrows were added on wallets that own none, one per edge case, plus three ordinary test accounts.
- Total supply was set to 100,000,000,000 XRP (the main network's was 99,985,546,579 at the time).
- The majority period was set to **4 hours**. On the main network it is two weeks.
- A simple transaction was submitted every 4.5 seconds in the background throughout the run, so that ledgers were not empty.
- The validators ran inside a private network namespace in which each has its own IP address (`private-network/in_netns.sh`), so that every server sees its peers at distinct addresses, as on a real network (section 5.7).

### 5.2 Voting

With 35 validators the server requires **more than 28** yes votes (28 is exactly 80%).

| Ledger | Time (UTC) | Event | Outcome at the vote count |
|---|---|---|---|
| 205 | 08:50:34 | Validators 1 to 28 vote yes | |
| 257 | 08:53 | Count: 28 of 35 | **No majority.** Exactly 80% is not enough |
| 259 | 08:53:23 | Validator 29 votes yes | |
| 513 | 09:06:11 | Count: 29 of 35 | **Got majority** (recorded in the ledger) |
| 515 | 09:06:20 | Validator 29 withdraws its vote | |
| 769 | 09:19:02 | Count: 28 of 35 | **Lost majority** (recorded in the ledger); the waiting period is abandoned |
| 770 | 09:19:10 | Validators 29 to 33 vote yes | |
| 1025 | 09:31:53 | Count: 33 of 35 | **Got majority** again; the 4-hour wait starts from here |
| 1281 | 09:44 | Count with validator 34 (a no voter) offline | 33 of 35; majority stands |
| 1537 | 09:57 | Count with validator 5 (a yes voter) offline | 33 of 35; majority stands |
| 5889 | 13:38:02 | First count after 4 hours of unbroken majority | **Enabled**, 4 hours 6 minutes after the majority was regained |

Validators 34 and 35 voted no from start to finish. The amendment was enabled over their votes, and both carried on validating the same ledgers as everyone else.

While the amendment had a majority but was not yet enabled, a listed wallet's locked escrow still could not be finished or cancelled: a majority alone changes nothing.

### 5.3 Validators going offline and coming back

| Case | Outcome |
|---|---|
| A no-voting validator (34) offline across a vote count | Its last vote stays in the count: still 33 of 35, and more than 28 still needed |
| The same validator restarted **with empty databases**, before activation | Back on the network's ledger within 5 seconds; same ledger hash and total XRP as validator 1 |
| A yes-voting validator (5) offline across a vote count | Its last vote stays in the count: still 33 of 35 |
| The same validator restarted with its databases | Caught up within 5 seconds and still votes yes |
| A validator (10) restarted **with empty databases after all the burns** | Caught up within 5 seconds; same ledger hash and total XRP; reports the amendment enabled |

The first and third rows show standard server behaviour that matters to anyone counting votes: a server keeps a trusted validator's last vote for 24 hours after it was last heard from, so an outage does not make an amendment lose its majority.

### 5.4 Scenarios

Every transaction's result was read back from a validated ledger, and for each one the XRP destroyed in that ledger beyond transaction fees was computed and compared with the expected amount.

**Before the amendment (9 cases, all passed)**

| Case | Outcome |
|---|---|
| Listed wallet, locked escrow (a test escrow and a real copy) | Finish and cancel both refused; nothing destroyed |
| Listed wallet, unlocked escrow | Delivered to its destination; nothing destroyed |
| Listed wallet, expired escrow | Cancelled back to its owner; nothing destroyed |
| Listed wallet, conditional escrow | Refused without the fulfilment, delivered with it |
| Listed wallet, unlocked escrow paying another account | Delivered to that account |
| Ordinary escrows: finish, cancel, conditional, and one paying a listed wallet | All behave normally |

**After the amendment (16 cases, all passed)**

| Case | Outcome |
|---|---|
| Amendment state | All 35 validators report it enabled |
| Dry run (`simulate`) of a burn | Reports success; the escrow is still in the ledger afterwards |
| Locked escrow, finished by an unrelated account | Burned: 7,000 XRP destroyed; owner's balance unchanged; second finish and a later cancel both fail with "no such escrow" |
| Escrow past its cancel time | Cancel refused; finish burns 2,000 XRP |
| Conditional escrow | Refused without the fulfilment; burned (3,000 XRP) with it |
| Escrow paying an account that requires Deposit Authorization | Burned (4,000 XRP); destination's balance unchanged and the escrow no longer listed under it |
| Escrow paying an account that does not exist | Burned (5,000 XRP); the account still does not exist |
| Escrow with a cancel time in the future | Cancel refused; finish burns 6,000 XRP |
| One-drop escrow | Burned: exactly 1 drop destroyed |
| Escrow already unlocked before activation | Burned (8,000 XRP) |
| Same escrow finished twice | First burns 9,000 XRP; second fails |
| Copy of a real main-network escrow | Cancel refused; finish burns 500,000,000 XRP |
| Ordinary escrows: finish, cancel, conditional, and one paying a listed wallet | All behave exactly as before the amendment; nothing destroyed |

**Burning everything, and the audit (2 cases, both passed)**

- The remaining 98 real escrow copies were finished by an ordinary account: 98 of 98 succeeded, across 9 ledgers (5966 to 5976), destroying exactly 30,600,000,000 XRP.
- No escrow owned by a listed wallet remained. The listed wallets' liquid balances were untouched.

### 5.5 Supply accounting

| | XRP |
|---|---|
| Supply at the start | 100,000,000,000.000000 |
| Real escrow copies burned (99) | 31,100,000,000.000000 |
| Test escrows burned (9) | 44,000.000001 |
| Transaction fees destroyed during the run | 0.060250 |
| **Supply at the audit (ledger 5976)** | **68,899,955,999.939749** |

At ledger 5976 the supply recorded in the ledger header equalled the sum of every account balance plus every remaining escrow, to the drop. All 35 validators reported the same hash for that ledger (`F6B2AEFCB960BEC9D198D756D8966F26ACBAD6EF75399DD68867F01DBF822B4E`).

Full per-transaction results, with ledger numbers and transaction hashes, are in `TEST-REPORT-appendix-35-validators.md`.

### 5.6 Errors in the server logs: caused by the test machine, not by the code

Across the 35 server logs for the whole run: **0 invariant failures, 0 fatal messages, 23 error lines.** No assertion fired (the build had them enabled).

**None of the 23 error lines was caused by the amendment's code.** They were caused by the test machine being overloaded by another program: it ran short of memory, and Windows then used up most of the free disk space. The evidence:

- **Timing.** All 23 lines fall within 66 seconds, 10:58:45 to 10:59:51 UTC, around ledger 2741. The amendment was enabled at ledger 5889, more than two and a half hours later. Until then the burn code does not run at all.
- **What was happening on the machine.** A software build unrelated to this project had started ten minutes earlier on the same computer. It used up most of the memory, and Windows took several gigabytes of the system drive for its page file, leaving between 1 and 2 GB free. Three minutes before the errors, the test's file cache had been released to relieve the memory pressure. The servers logged that they had stalled for seconds at a time, and 19 of 35 were reported as lagging.
- **5 lines, validator 35: a ledger mismatch, in a timing flag only.** It built ledger 2741 with a different hash from the one the network validated. The two ledgers were compared field by field: same parent, same transactions, same resulting account state, same total XRP, same close time. The only difference was the flag that records whether validators agreed on the close time: validator 35 thought they had, and the network had recorded that they had not. It adopted the network's ledger in the same second and carried on. No transaction was processed differently.
- **18 lines, nine validators: a stalled dispute.** One background transaction had reached some validators and not others during the slowdown, and for several rounds neither side changed its vote. The servers reported the dispute as stalled, which is how the consensus code ends such a round, and the network carried on.

The whole-ledger audit and the last restart check came after this, and all 35 validators ended on the same ledger hash. The raw lines are in `private-network/logs-35-validators/`.

### 5.7 Runs that were stopped: causes in the test setup and the test script, not in the code

The 35-validator run reported above was the third attempt. The first two were stopped. **Neither was stopped by a fault in the amendment's code or in the server's handling of it.** Their logs are in `private-network/logs-35-validators/`.

| Attempt | Stopped after | Cause | Where the cause was | What changed |
|---|---|---|---|---|
| 1 | 53 minutes | After 40 minutes one validator aborted on an internal assertion in the peer-connection code (`PeerFinder`, `onConnected : local and remote endpoints do match`) | Test setup: all 35 servers shared one IP address | The network now runs in a namespace where each validator has its own IP address |
| 2 | 69 minutes | Two checks were marked failed | Test script: its expected values were wrong; the server was right | The two expected values in the script |

**Attempt 1.** All 35 servers shared one IP address, so a server told its peers apart by port number only. `xrpld` detects a connection to itself by looking up a new outgoing connection's own address and port among its peers' addresses and ports. With one shared address, the port the operating system picks for a new connection can equal the port an existing peer connected from; the server takes that for a self-connection, and a build with assertions enabled aborts. On a real network every peer has its own address and this cannot happen. It is in upstream code the amendment does not touch, and it only appeared because assertions were on. A 12-validator check and the whole final run then ran without it.

**Attempt 2.** The script expected a validator that goes offline to drop out of the vote count (33 of 34). The server reported 33 of 35, because it keeps an offline validator's last vote for 24 hours (`TrustedVotes` in `AmendmentTable.cpp`). The server was right and the script was corrected. Everything else in attempt 2 up to that point had passed.

**Disk space during the final run.** Free space on the system drive fell from 6 GB to about 1 GB because of the other program described in 5.6. The run script's own disk-space check (stop below 1,500 MB) was paused for the 4-hour wait and replaced by one with a lower limit, so that a brief dip would not end the run. The validators were not touched, the lowest free space seen was 995 MB, and space was freed before the wait ended.

### 5.8 Earlier three-validator runs

Before the 35-validator run, the same scenarios were run on three validators with a 15-minute majority period, at commits `39d1e3e07` and `065cda152` (2026-11-18). On the second, 29 of 29 cases passed: two of three validators voting yes gave no majority, three of three did, and all 99 escrow copies were burned with the supply reconciled to the drop. Those results are in `TEST-REPORT-appendix-network-results.md` and `private-network/results-final-commit-065cda1.json`. In the first, the server behaved identically, and one case was marked failed because the test script looked for the majority in the wrong place; the script was corrected. Those results are in `private-network/results-run1-commit-39d1e3e.json`.

### 5.9 The same run repeated on an undisturbed machine

Because the run above was disturbed for about a minute (section 5.6), the whole 35-validator test was run a second time on 2026-11-19 and 20 (21:12 to 02:06 UTC), from a new starting ledger, with nothing else running on the machine. Same build (the test variant), same script, same 4-hour majority period.

| | First run | Repeat |
|---|---|---|
| Cases passed | 38 of 38 | 38 of 38 |
| Invariant failures, fatal messages | 0, 0 | 0, 0 |
| **Error lines in the 35 server logs** | 23, within one minute (section 5.6) | **0** |
| 28 of 35 voting yes | No majority | No majority |
| 29 of 35 voting yes | Got majority (ledger 513) | Got majority (ledger 513) |
| Vote withdrawn | Lost majority (ledger 769) | Lost majority (ledger 769) |
| 33 of 35 voting yes | Got majority (ledger 1025) | Got majority (ledger 1025) |
| Enabled | Ledger 5889, 4 hours 6 minutes later | Ledger 5889, 4 hours 5 minutes later |
| Burned | 31,100,044,000.000001 XRP | 31,100,044,000.000001 XRP |
| Supply at the audit | 68,899,955,999.939749 XRP | 68,899,955,999.939729 XRP |

The two supply figures differ by 0.000020 XRP because the runs destroyed slightly different amounts in transaction fees. In the repeat, all 35 validators agreed on the audit ledger (6003, hash `816FFD25BA77D4BAE44B4CB7206436B6C2D89D3F5990F882F6C17DF7A625DAB9`), and no escrow owned by a listed wallet remained.

With the machine left alone, the logs are clean. That supports the explanation in section 5.6: the 23 error lines of the first run came from the overloaded machine.

Per-transaction results are in `TEST-REPORT-appendix-35-validators-repeat.md`; the run's own log is `private-network/logs-35-validators/repeat-run.log`.

## 6. Further tests: other builds on the network, listed-wallet signatures, tokens, Batch, random transactions

The first version of this report listed tests that had not been done. Four of them were done on 2026-11-20, besides the repeat in section 5.9.

| Test | What it answers | Result | Section |
|---|---|---|---|
| Mixed network | What happens to servers that do not have the amendment | 46 of 46 cases passed | 6.2 |
| A finish attempted in every ledger around activation | Whether a burn is possible one ledger early, and how soon it is possible | Refused in every ledger up to and including the activation ledger; burned in the next one | 6.3 |
| Transactions signed by a listed wallet | Whether escrows a listed wallet creates are burnable, and whether its other transactions still work | 12 cases passed: such escrows are burned at once and cannot be cancelled; payments and settings are unaffected | 6.4 |
| Token escrows and Batch transactions on a network | Two cases that had been unit-tested only | 4 token cases and 4 Batch cases passed: token escrows are not burned; burns inside a Batch work and are accounted for | 6.5, 6.6 |
| Randomized test | Whether any sequence of escrow transactions gives a result the specification does not predict | 450,282 transactions, no difference | 6.7 |

### 6.1 Setup common to these tests

**Main-network amendments.** The networks in section 5 started from a fresh ledger, and a fresh ledger has very few amendments switched on. The networks in this section start with **the same 98 amendments that were enabled on the main network** at ledger 108440052 (2026-11-19), read from a public main-network server (`private-network/mainnet-amendments.json`).

| | Section 5 runs | Runs in this section | Main network |
|---|---|---|---|
| Amendments enabled in the starting ledger | 3 | 98 | 98 |
| Of these, amendments that still switch code on or off | 3 | 37 | 37 |
| `TokenEscrow`, `BatchV1_1`, `Credentials`, `MPTokensV1`, `DeepFreeze` | Off | On | On |

The other 61 of the 98 are "retired": their code is always active in current servers whatever the ledger says, so the section 5 runs had them too. The difference that matters is the 34 switchable amendments that were off in section 5, among them `TokenEscrow`, which changes the code path `EscrowFinish` takes. Every scenario of section 5 was run again under the main network's rules in the two network runs below, and all passed. The unit tests (section 4) always run with every supported amendment enabled.

**A test key for the listed wallets.** On the main network nobody outside Ripple can sign for a listed wallet. In these test ledgers each of the 20 wallets is given a regular key that belongs to the test, so the test can send transactions signed by a listed wallet. This changes who can sign in the test ledger and nothing else: the wallets' addresses, balances and escrows are the same copies as before.

**Builds.** The mixed network and the randomized test use the stock build of the amendment and the base build without it. The listed-wallet run uses the test variant, which has assertions enabled (section 3).

### 6.2 Mixed network: servers that do not have the amendment

An amendment is enabled by validators that run software containing it. Servers still running older software cannot follow the new rule. This test shows what such a server does, and what its operator sees, at each stage.

**Setup.** Ten validators and one server that follows the network without validating (as an exchange's or an explorer's server would), 15-minute majority period.

| Servers | Build at the start | Changed during the run |
|---|---|---|
| Validators 1 to 8 | With the amendment; vote yes | |
| Validator 9 | **Without** the amendment | Upgraded before the majority, then votes yes |
| Validator 10 | **Without** the amendment | Upgraded only after the amendment was enabled, keeping its databases |
| Server 11 (not a validator) | **Without** the amendment | Upgraded last, with empty databases |

**What happened**

| Ledger | Time (UTC) | Event |
|---|---|---|
| 203 | 04:39 | Validators 1 to 8 vote yes. All 11 servers agree on the ledger; the nine pre-activation cases pass |
| 257 | 04:42 | Vote count: 8 of 10. **No majority.** More than 8 are needed, and a validator that does not know the amendment counts as a no |
| 270 | 04:42 | Validator 9 upgraded: back on the network's ledger within 5 seconds, votes yes |
| 513 | 04:54:50 | Vote count: 9 of 10. **Got majority** |
| 519 | 04:55 | Servers 10 and 11 warn their operators (below). All 11 servers still agree on the ledger |
| 1025 | 05:20:40 | **Enabled**, at the first vote count after the 15 minutes. Servers 10 and 11 become amendment blocked |
| 1026 | 05:20:41 | First burn (section 6.3) |
| 1056 to 1126 | | All 16 post-activation cases and 4 Batch cases pass, with servers 10 and 11 still blocked |
| 1127 to 1132 | 05:26 | Validator 10 and server 11 upgraded: each back on the network's ledger within 5 seconds |
| 1143 | 05:26 | The remaining 98 real escrow copies burned; audit; all 11 servers agree |

**1. Before activation, a server without the amendment is a full member of the network.** At ledgers 266 and 519 all eleven servers returned the same ledger hash, the same state hash and the same XRP total. The two validators without the amendment validated normally. This also shows that the amendment's code does nothing until it is enabled: two different builds produced identical ledgers for the whole time before activation.

**2. Once the amendment has a majority, an old server tells its operator.** Both servers showed this in `server_info`, and wrote the equivalent to their logs:

> One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked.

The warning carried the earliest time the amendment could be enabled: 05:09:42, exactly the time the majority was recorded plus the 15-minute period. On the main network that period is two weeks. Both servers kept working normally during it.

**3. At activation, an old server stops.** From the ledger in which the amendment was enabled, servers 10 and 11:

- reported `amendment_blocked: true` and the warning "This server is amendment blocked, and must be updated to be able to stay in sync with the network";
- dropped from `proposing` (validator 10) and `full` (server 11) to `connected`;
- refused to accept a transaction, with the error `amendmentBlocked`;
- still reported the network's latest validated ledger number (1026, and 1035 thirty seconds later), so an operator can see the network is moving while their server is not taking part.

**4. The network does not need them.** With validator 10 blocked, the other nine validators carried on: 20 ledgers validated in the next minute, validator 1 seeing all 8 other upgraded validators proposing, quorum 8 of 10. Every post-activation scenario and the Batch cases passed in this state, and the nine agreed on the ledger afterwards.

**5. An old server computes different ledgers exactly where the burn rule applies, and nowhere else.** While blocked, servers 10 and 11 went on building each ledger for themselves and logged a mismatch whenever their result differed from the network's. They logged a mismatch for 15 ledgers. Those are exactly the ledgers in which the amendment changes a transaction's outcome:

| Ledgers | Transaction there | Without the amendment | With it |
|---|---|---|---|
| 1026 | Finish of a time-locked listed escrow (section 6.3) | Refused | Burned |
| 1057, 1061, 1065, 1069, 1071, 1075, 1076, 1077, 1079, 1082 | The ten burns of section 5.4's post-activation cases | Refused or delivered | Burned |
| 1060 | Cancel of a listed wallet's expired escrow | Returned to the owner | Refused |
| 1123, 1124, 1126 | Batch transactions containing burns | Burns refused | Burned |

In the 18 other ledgers that contained test transactions in the same period (ordinary escrows, a cancel refused for the ordinary reason, a second finish of an escrow already burned, a Batch that burned nothing), the old servers logged no mismatch. This is the reason an old server must stop: it would otherwise disagree with the network about balances.

**6. Upgrading brings a blocked server back.** Validator 10, restarted on the build with the amendment and keeping its databases, was validating on the network's ledger within 5 seconds. Server 11, restarted with empty databases, caught up within 5 seconds as well. Both then reported the amendment enabled and the same ledger hash and XRP total as validator 1.

**7. End state.** All eleven servers agreed on audit ledger 1143 (hash `2BC8FC55A65E4DB6EB0F9917AF0E0A1CB95E5ACD4B682E6900CA3A28DAE13E09`). No escrow owned by a listed wallet remained. Supply: 68,899,934,999.967679 XRP, which is the starting 100,000,000,000 less 31,100,065,000.000001 burned (the 99 real copies, 9 scenario escrows, the 6,000 XRP of section 6.3 and 15,000 XRP in Batch transactions) and 0.032320 in fees.

**Server logs.** Servers 1 to 9: no error lines, including validator 9 before and after its upgrade. Servers 10 and 11: 84 and 88 error lines, all written while they ran the build without the amendment. Five on each are that build's messages about the amendment (three warnings to upgrade, "Unsupported amendment ... activated", "server blocked"). The rest are its reports of the 15 ledger mismatches in point 5 and of switching to the network's ledger afterwards. None is from the build that contains the amendment. No invariant failure and no fatal message on any server.

Per-transaction results, the warnings as the servers gave them, and the log lines are in `TEST-REPORT-appendix-mixed-network.md`.

### 6.3 A finish attempted ledger after ledger until activation

Section 5 showed a burn some time after activation. This test asks two sharper questions: can a burn happen even one ledger too early, and how soon after activation can it happen?

From the moment the amendment had a majority, an ordinary account kept trying to finish one escrow of a listed wallet that is locked for ten years. A new attempt was sent as soon as the one before was in a validated ledger, so most ledgers hold an attempt, though not every one. The test was part of both network runs.

| | Mixed network (10 validators, stock build) | Listed-wallet run (5 validators, test variant) |
|---|---|---|
| Attempts | 423, in ledgers 521 to 1026 | 385, in ledgers 519 to 1026 |
| Refused as time-locked (`tecNO_PERMISSION`) | 422 | 384 |
| Ledger in which the amendment was enabled | 1025 | 1025 |
| Attempt in ledger 1025 | Refused | Refused |
| Attempt in ledger 1026 | **Burned**: 6,000 XRP destroyed | **Burned**: 6,000 XRP destroyed |

In both runs each of the last eight ledgers, 1019 to 1026, holds an attempt, so the boundary is covered without a gap. The ledger that records the amendment being enabled still applies the old rules to its own transactions; the new rule applies from the next ledger, about three seconds later. Nothing can be burned early, and anyone can burn a listed escrow in the first ledger after activation. The full lists of attempts are in `private-network/logs-new-tests/`.

### 6.4 Transactions signed by a listed wallet

Run on five validators with the test variant (assertions enabled), main-network amendments, 15-minute majority period; 52 of 52 cases passed, 315 checks. The run repeats all the scenarios of section 5.4 and adds the cases below. The listed wallet that signs is Ripple Escrow Wallet #16, which owns no escrow at the start; for the two large escrows it is Wallet #02, which holds real escrow copies and a large balance.

**Before activation (4 cases, all passed).** A listed wallet behaves like any other account:

| Case | Outcome |
|---|---|
| Receives a payment and sends one | Both succeed; nothing destroyed beyond fees |
| Creates an escrow to itself | Refused while locked; delivered back to the wallet at its time |
| Creates an escrow and cancels it after it expires | Returned to the wallet |
| Creates four escrows that will still exist at activation | In the ledger; used below |

**After activation (8 cases, all passed).**

| Case | Outcome |
|---|---|
| The four escrows created before activation: one locked for ten years (25 XRP), one already unlocked (30 XRP), one past its cancel time (35 XRP), and one of 1,000,000 XRP by Wallet #02 | The owner's cancel of the expired one is refused. An unrelated account finishes all four: **burned**, 1,000,090 XRP |
| The wallet creates a new escrow to itself, locked for ten years (100 XRP) | Created in ledger 1091. Another account finishes it in ledger 1092: **burned**. The wallet does not get the XRP back; a later cancel finds no escrow |
| A new escrow to another account, finished by that account after its time (50 XRP) | **Burned**; the destination receives nothing |
| The wallet finishes its own escrow after its time (40 XRP) | **Burned**, not returned |
| The wallet tries to cancel its new escrow before its cancel time, then after it; then someone else tries (45 XRP) | All three refused; the escrow is then **burned** |
| A new escrow with a crypto-condition (55 XRP) | Refused without the fulfilment; **burned** with it |
| Wallet #02 creates a new escrow of 1,000,000 XRP, locked for ten years | Created in ledger 1141, **burned** by another account in ledger 1143 |
| The wallet sends a payment and changes an account setting | Both work as before; nothing destroyed beyond fees |

This is the behaviour the proposal describes and had not been shown before: after activation, any XRP a listed wallet puts into an escrow can be destroyed by anyone straight away, whatever its time lock, and the wallet cannot take it back. The amendment does not stop a listed wallet from creating escrows, and it does not affect its payments or settings. These cases destroyed 2,000,380 XRP.

**End state.** All five validators agreed on audit ledger 1214 (hash `229B2CCB8CB4C4A42A7F9999A0E2FFCE53411D701DFAA7C7B7A69D1B4908AEC7`); no escrow owned by a listed wallet remained. Supply: 68,897,934,619.962119 XRP, which is the starting 100,000,000,000 less 31,102,065,380.000001 burned (the 99 real copies, 9 scenario escrows, 6,000 XRP in section 6.3, 2,000,380 XRP in the cases above and 15,000 XRP in Batch transactions) and 0.037880 in fees. The five server logs contain no invariant failure, no fatal message and **no error line**, and no assertion fired.

### 6.5 Token escrows owned by a listed wallet

The amendment burns XRP escrows only. With `TokenEscrow` enabled, as on the main network, a listed wallet can also escrow tokens, and those must behave as they always have. Same run as section 6.4; a test account issues the tokens.

| Case | Outcome |
|---|---|
| Setup: the issuer allows its token to be escrowed; the listed wallet receives 100 USD | Done |
| The listed wallet escrows 10 USD for another account | A finish before its time is **refused**: the time lock still applies, unlike for the same wallet's XRP escrows. After its time it is **delivered**: the destination holds 10 USD. Nothing destroyed |
| The listed wallet escrows 5 USD with a cancel time, and cancels it after that time | **Cancel succeeds** and the 5 USD return to the wallet, unlike for its XRP escrows |
| The same with an MPT: 100 units escrowed for another account | Refused before its time; delivered after it. Nothing destroyed |

All 4 cases passed. In the unit tests the token escrow had been placed in the test ledger directly; here the token escrows were created, finished and cancelled by real transactions on a network.

### 6.6 Burns inside Batch transactions

With `BatchV1_1` enabled, as on the main network, several transactions can be submitted as one `Batch`. The four cases were run in both network runs, with the same results in each. The Batch is signed by an ordinary account; the escrows belong to a listed wallet and are locked for ten years.

| Case | Inner transactions as recorded in the ledger | Outcome |
|---|---|---|
| Two burns in an all-or-nothing Batch | finish: success; finish: success | 3,000 XRP destroyed; owner's balance unchanged; the second escrow's destination received nothing |
| A burn and an ordinary payment in an all-or-nothing Batch | finish: success; payment: success | 3,000 XRP destroyed; the 7 XRP payment delivered |
| An all-or-nothing Batch in which one part fails (a burn, and a finish of an escrow that does not exist) | none | Nothing destroyed; the escrow is still in the ledger |
| An independent Batch: a burn, a finish of an escrow that does not exist, another burn | finish: success; finish: `tecNO_TARGET`; finish: success | 9,000 XRP destroyed |

In every case the XRP destroyed in the ledger beyond fees equalled the expected amount to the drop, so the supply rule (section 2, point 6) holds for burns inside a Batch.

Per-transaction results for sections 6.4 to 6.6 are in `TEST-REPORT-appendix-listed-wallets.md`.

### 6.7 Randomized test

The scenarios above are cases someone thought of. This test tries cases nobody thought of: it sends large numbers of random transactions and checks every result against an independent statement of the rules.

**Method** (`private-network/random_test.py`, `run_random.sh`)

- **A random starting ledger** for each of 100 seeds: the 20 listed wallets and four ordinary accounts, and 260 XRP escrows with random owners (about 165 of them listed wallets), destinations (the owner, another account, or an account that does not exist), amounts (from one drop up), finish and cancel times in the past or the future, and with or without a crypto-condition. One ordinary account requires deposit authorization. The main network's 98 amendments are enabled.
- **Random transactions**, about 1,500 per run, in groups of one to six per ledger: `EscrowFinish` (with no fulfilment, the right one, a wrong one, or a condition with no fulfilment), `EscrowCancel`, `EscrowCreate` (including malformed ones and ones to a missing destination), payments, and switching deposit authorization on and off. They are signed by ordinary accounts and by listed wallets, and aimed at existing escrows, at escrows already removed, and at escrows that never existed. Now and then two accounts try to finish the same escrow in the same ledger.
- **A model** of about 100 lines, written from the specification in section 2 and the published escrow rules, not from the code under test. Before each server answer is looked at, the model says what the result must be and what it does to balances, escrows and the XRP supply.
- **Checks:** every transaction's result against the model; the total XRP supply after every ledger; and every account balance, every owner count and every escrow in the ledger against the model, every 400 ledgers and at the end.
- **Three runs per seed**, on a standalone server: (1) amendment enabled, build with the amendment; (2) amendment not enabled, build with the amendment; (3) amendment not enabled, build **without** the amendment, with the same ledger and transactions as run 2. Runs 2 and 3 must give the same result for every transaction and the same final ledger state.

**Result**

| | |
|---|---|
| Runs | 300 (100 seeds, three runs each) |
| Transactions | 450,282, in 213,899 ledgers |
| Results that differ from the model | **0** |
| Supply or ledger-state differences from the model | **0** |
| Runs with the amendment enabled | 100; 150,104 transactions; 2,342,796.993345 XRP burned, each drop accounted for |
| Runs with the amendment not enabled | 200; 300,178 transactions; 0 XRP burned |
| Build with the amendment against build without it, amendment not enabled | 100 pairs; identical results for all 150,089 transactions and identical final ledgers in all 100 |
| Server logs of the 300 runs | 0 invariant failures, 0 fatal messages, 0 errors |

The result codes seen cover every branch of the rules: `tesSUCCESS`, `tecNO_PERMISSION`, `tecNO_TARGET`, `tecCRYPTOCONDITION_ERROR`, `tecNO_DST`, `temMALFORMED` and `temBAD_EXPIRATION`, each thousands of times in both modes (table in the appendix). The third row from the bottom matters for anyone deciding whether to install the build: with the amendment not enabled, 150,089 random escrow transactions gave exactly the same results and the same ledgers as on the unmodified server.

Before the recorded run, the test was pointed at a server that did not match the model on purpose (the rules for "enabled" against a ledger where the amendment was not enabled). It reported the first differing result within five transactions, so a real difference would not go unnoticed.

**Limits.** The model does not include account reserves, so every account is given a large balance. Time locks are at least an hour in the past or a year in the future, so no lock changes state during a run; locks that expire during a test are covered by the network scenarios. Only XRP escrows and the five transaction types above are generated. The servers are standalone, so this test does not involve consensus. It is a randomized test at the transaction level, not a coverage-guided fuzzer of the server's input parsing.

Results per run are in `TEST-REPORT-appendix-randomized.md`.

### 6.8 What went wrong in these tests: faults in the test scripts, not in the code

**Randomized test, first attempt.** The first run of the randomized test (441,268 transactions, 02:46 to 03:36 UTC) ended with 2 runs marked failed, 6 runs missing, and 6 fatal lines in server logs. All three had causes in the test harness. No result differed between the two builds in that attempt either (94 pairs compared, 0 differing). Its log and results are kept in `private-network/logs-new-tests/`.

| What was seen | Cause | Where the cause was | What changed |
|---|---|---|---|
| 6 runs did not start (`startup failed: No such file or directory`), and 6 server logs ended with `NuBD close() failed: No such file or directory` | The harness reuses one folder for every run. It treated a server as stopped as soon as it no longer answered requests, so it could empty the folder and start the next server while the previous process was still closing its database. Both messages are file-not-found errors on database files, and they occurred on both builds | Test harness (`standalone.sh`) | The harness now waits until the server process has exited. Neither message appeared in the 300 runs that followed |
| 2 runs marked failed: one transaction answered `temBAD_SIGNATURE` where the model said `temMALFORMED` (the same transaction, in the same seed, on both builds) | The random generator had produced the same malformed transaction twice. A malformed transaction does not use up a sequence number, so the second copy was byte-for-byte identical, and a server answers a transaction it has already rejected from its cache, with `temBAD_SIGNATURE` (`NetworkOPs.cpp`, "cached bad"). The model did not know about that cache | Test model (`random_test.py`); the behaviour is upstream and the same on both builds | The model now expects that answer for an identical second submission |

The second cause was confirmed directly: the same malformed `EscrowFinish` sent three times to a fresh server gives `temMALFORMED`, then `temBAD_SIGNATURE` twice, on the build with the amendment and on the build without it alike. In the recorded run the generator did not happen to produce such a repeat.

**Trial runs.** Before the recorded runs, the new scenario scripts were tried on a three-validator network. Two expectations in the scripts were wrong and were corrected; the server was right both times. One check assumed an account was the destination of no other escrow, which is no longer true in the larger test ledger. One token escrow was finished by a third party although its destination requires deposit authorization, which the ledger correctly refuses; the destination now finishes it. These trials were not recorded as results.

**Error lines in the mixed network.** The 172 error lines there are the expected messages of the two servers that had not been upgraded (section 6.2). They are listed here so that every error line in every log is accounted for.

## 7. The final commit, `dd183c5`: restructured code, and the tests repeated on it

Sections 4 to 6 tested commit `e2f4f1ba8`. After those tests the code was changed once more, for structure and not for behaviour, which gave commit `dd183c5`. (Two further commits, `ca1a06f` and `25b40bd`, later added tests and coverage marks without changing the compiled server code; sections 7.13 and 7.14. A third, `8f28b0f`, added one check to the burn in answer to a second review; section 7.15. A fourth, `22a38a2`, strengthened the tests after that reviewer's follow-up; section 7.16. A fifth, `52a8b31`, added one condition to the supply invariant in answer to a third review; section 7.17. The network and randomized tests were then run once more, on that commit; section 7.18. Last, the code was moved onto the upstream release branch and the local tests were run on it; section 7.19.) A change to consensus code means the earlier tests no longer describe the code exactly, so the tests were run again on the new commit, together with tests that had not been done before.

| Test at `dd183c5` | Result | Section |
|---|---|---|
| All unit tests, on the test variant (assertions enabled) and on the stock build | 258 suites and 0 failures on each (1,304,302 and 1,304,305 checks); 1,225 separate tests passed and 1 skipped on each | 7.3 |
| The same again at the follow-up commit `ca1a06f`, which adds a case that burns a sponsored escrow | 258 suites, 5,386 cases and 0 failures on each (1,304,388 and 1,304,391 checks); 1,225 separate tests passed and 1 skipped on each | 7.13 |
| The same again at the second follow-up commit `25b40bd`, which adds cases for an MPT escrow of a listed wallet | 258 suites, 5,389 cases and 0 failures on each (1,304,493 and 1,304,496 checks); 1,225 separate tests passed and 1 skipped on each | 7.14 |
| The same again at the third follow-up commit `8f28b0f`, which answers the second review: one check added to the burn, and three new cases | 258 suites, 5,398 cases and 0 failures on each (1,304,811 and 1,304,814 checks); 1,225 separate tests passed and 1 skipped on each | 7.15 |
| The same again at the fourth follow-up commit `22a38a2`, which answers the follow-up review with stronger tests | 258 suites, 5,404 cases and 0 failures on each (1,305,162 and 1,305,165 checks); 1,225 separate tests passed and 1 skipped on each | 7.16 |
| The same again at the fifth follow-up commit `52a8b31`, which answers the third review: one condition added to the supply invariant, and four more invariant cases | 258 suites, 5,404 cases and 0 failures on each (1,305,272 and 1,305,275 checks); 1,225 separate tests passed and 1 skipped on each | 7.17 |
| Mixed network with the released server 3.4.1 | 46 of 46 cases passed | 7.4 |
| Listed-wallet, token and Batch scenarios, and six cases not tried before | 58 of 58 cases passed; 0 error lines | 7.5 |
| Randomized test, three builds | 600,355 transactions, no difference; identical to the base build and to release 3.4.1 when not enabled | 7.6 |
| Randomized test on a network, two runs | 36,566 transactions through consensus, no difference from the model; six validators on three builds stayed in agreement with the amendment not enabled | 7.7 |
| Memory-error and undefined-behaviour checks; coverage of the changed code | 0 sanitizer reports in the escrow, Batch and invariant suites; every line of the amendment's own logic is executed by the unit tests | 7.8 |
| 35-validator run | 38 of 38 cases passed, with the same votes and the same amount burned as on the previous commit. 6 error lines, all at one moment 65 minutes before activation, when the test machine's disk stalled for ten seconds | 7.9 |
| Rehearsal of the CI's two default Linux jobs (GCC 15 Debug with coverage, Clang 23 Release), warnings treated as errors | Both passed every step; 258 suites and 0 failures on each; 68 of the 70 added lines the coverage report counts are executed | 7.11 |
| Rehearsal of the CI's whole-server sanitizer builds | Undefined-behaviour sanitizer (Clang 23 Debug, GCC 15 Debug): both passed every step, 0 sanitizer reports. Address sanitizer (Clang 23 Release), one process per suite: passed every step, 258 suites, no memory-error report. As one process it ran out of the machine's memory, on the base commit as well | 7.12 |
| The network and randomized tests again, at the tip `52a8b31` | 38 of 38, 46 of 46 and 58 of 58 cases; 600,329 random transactions in 400 runs and 35,302 through consensus, no difference from the model; no error line on any server that has the amendment | 7.18 |
| The code on upstream `3.5.0-rc1` (`6fc9450`): unit tests on three builds, the network and randomized tests, and a mixed network of patched and unpatched `3.5.0-rc1` | 0 unit-test failures on each build; 38 of 38, 46 of 46, 46 of 46 and 58 of 58 cases; 600,341 random transactions in 400 runs and 36,490 through consensus, no difference from the model; one attempt cut off by the computer's sleep and repeated | 7.19 |
| The code on upstream `3.5.0`, the final release (`1cb8ea4`): unit tests on three builds, the network and randomized tests, and the 35-validator run | 0 unit-test failures on each build; 38 of 38, 46 of 46, 46 of 46 and 58 of 58 cases; 600,346 random transactions in 400 runs and 36,709 through consensus, no difference from the model; no test run stopped; one build stopped by a full drive and repeated | 7.21 |

### 7.1 What changed in the code

**Structure of `EscrowFinish`.** Up to `e2f4f1ba8` the function that applies an `EscrowFinish` asked "is this escrow a burn target?" in five places, each switching off one ordinary step. The project's guidance for amendment code prefers one block for the new behaviour, and the independent review had listed this as an open style point (section 9). Now the function asks once. A burn target is handed to a separate function, `burnEscrow`, which checks the crypto-condition, removes the escrow from its directories, releases the owner's reserve and destroys the XRP. Everything else in the function is the upstream code again, except that the crypto-condition check is a shared function, because both paths use it.

**Behaviour.** The same in every case that can occur on a network. One case differs, and it exists only under the unsupported `SmartEscrow` amendment, which cannot be enabled: an escrow that carries a release function. Before, a burn stopped at such an escrow, like every other finish does in this version of the server, so it could be neither finished nor cancelled. Now a burn does not run the release function and destroys the escrow, which is consistent with ignoring the time locks. The transaction must still name its gas, as upstream requires of any finish of such an escrow.

**Credentials.** No change, by decision. A finish that names a credential the sender does not validly hold is refused whether or not it is a burn. Every transaction type that accepts credentials behaves that way, and a burn was not made a special case. Nobody can block a burn this way: anyone can submit one without credentials. A unit test and a network case now pin the behaviour down.

**Documentation.** `API-CHANGELOG.md` has an entry describing the new behaviour of `EscrowFinish` and `EscrowCancel`.

**Size.** The amendment is now 12 files, 1,439 lines added and 58 removed against the upstream base; about 1,135 of the added lines are tests. (With the follow-up commits of sections 7.13 and 7.14: 1,567 lines added, of which 1,256 are tests.)

### 7.2 Builds used

| Build | What it is | Reports | Used for |
|---|---|---|---|
| Test variant | Commit `dd183c5` with assertions enabled and smaller memory blocks (section 3) | `0.0.0-dev+dd183c5` | Unit tests; listed-wallet run; network randomized test with the amendment enabled; 35-validator run; sanitizer and coverage run |
| Stock | Commit `dd183c5` exactly as committed, Release. Built twice from the same source: the server only, and with the unit tests compiled in | `0.0.0-dev+dd183c5` | Mixed network and randomized tests (the server-only build); unit tests (the build with the tests) |
| Base | Upstream commit `4d9c957`, without the amendment (section 3) | `0.0.0-base+4d9c957` | Comparison in the mixed network and the randomized tests |
| **Release 3.4.1** | The released server validators run today, built from its tagged source (`3.4.1`, 2026-10-09). It does not contain the amendment | `3.4.1` | The "old" validators in the mixed network; comparison in the randomized tests |

Two notes on these builds. The version string now carries the amendment's own commit; the earlier builds carried the base commit (section 3). And release 3.4.1 was built with the dependency packages already compiled for the other servers, plus the one library only that release needs (`libarchive`), not with the exact package revisions its lock file names. Its own source is unchanged.

The unit tests at this commit were first run on the test variant only, for lack of disk space. On 2026-11-21, after the finished test networks had been deleted from the test machine, the stock build was made again with the unit tests compiled in (`-Dtests=ON`, assertions off, no source difference), and every unit test was run on it (section 7.3). Its source folder was compared with the commit, file by file, before the build.

### 7.3 Unit tests

On the test variant at `dd183c5` (assertions enabled):

| Run | Result |
|---|---|
| The amendment's suite, `xrpl.app.EscrowBurn` | 42 cases, 1,413 checks, 0 failures (34 cases and 1,165 checks before) |
| All 258 `xrpld` suites | 5,384 cases, 1,304,302 checks, 0 failures |
| All separate `xrpl_tests` | 1,225 passed, 1 skipped (the same upstream test as before) |
| Formatter and linter on the changed files | `clang-format` changed nothing; `clang-tidy` passes. It first reported two findings in the new helper (a missing direct include and a parameter that could be `const`), which were fixed before the commit |

On the stock build at `dd183c5` (the source as committed, Release, assertions off, unit tests compiled in), run on 2026-11-21:

| Run | Result |
|---|---|
| The amendment's suite alone, `xrpl.app.EscrowBurn` | 42 cases, 1,413 checks, 0 failures |
| All 258 `xrpld` suites, two complete runs | 5,384 cases, 1,304,305 checks, 0 failures in each |
| All separate `xrpl_tests` | 1,225 passed, 1 skipped (the same upstream test); the three `BurnedEscrowAccounts` tests pass |

The stock total is 3 checks higher than the variant's. The suite responsible is `xrpl.protocol.STAccount`: three of its checks are compiled only when assertions are off (`#ifdef NDEBUG` in `src/test/protocol/STAccount_test.cpp`). Run alone, it reports 34 checks on the stock build and 31 on the variant, which accounts for the whole difference. The same difference was seen at the previous commit (section 4.3).

Before these two runs, a first run on the stock build was stopped by the test runner, not by a failing test; section 7.10 gives the cause.

Three cases were added to the amendment's suite. The suite runs its cases under three sets of enabled amendments; the release-function case runs under the two that include `SmartEscrow`.

- **Credentials on a burn.** A burn naming a credential the sender has not accepted is refused with `tecBAD_CREDENTIALS` and the escrow stays; after acceptance the same burn succeeds and the destination receives nothing.
- **A release function.** With `SmartEscrow` switched on in the test, a burn target carrying a release function is refused without `Gas` (upstream's rule), and burned with it; the owner's reserve count falls by one.
- **A Batch signed by two accounts.** Two burns submitted by two different accounts in one all-or-nothing `Batch`: both applied, and the ledger's total falls by exactly the two amounts and the fee.

One unit-test run on the variant was stopped as well; section 7.10 gives the cause, which was not in escrow code.

### 7.4 Mixed network with the released server 3.4.1

The mixed network of section 6.2 used the upstream development commit as its "old" server. Validators run released versions, so the test was repeated with **release 3.4.1** on the two old validators (9 and 10), and the base build on the non-validating server 11. Validators 1 to 8 ran the stock build of `dd183c5`. Same script, same 15-minute majority period; 08:39 to 09:28 UTC.

**46 of 46 cases passed**, with the same outcome at every stage as in section 6.2:

| Stage | What the 3.4.1 validator did |
|---|---|
| Before the vote | Proposed and validated normally. All eleven servers, on three different builds, returned the same ledger hash, state hash and XRP total at ledgers 253 and 520 |
| Vote count at 8 of 10 | Counted as a no: no majority |
| Validator 9, upgraded from 3.4.1 before the majority | Back on the network's ledger within 5 seconds, then votes yes; 9 of 10 gave the majority at ledger 513 |
| From the majority on | Validator 10 warned its operator: "One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked", with the earliest activation time, exactly the majority time plus 15 minutes |
| Activation, ledger 1025 | Validator 10 reported itself amendment blocked, dropped from `proposing` to `connected`, and refused a transaction with `amendmentBlocked`. It still reported the network's latest validated ledger number |
| While it was blocked | The other nine validators carried on: 20 ledgers in the next minute. All 16 post-activation cases and the 4 Batch cases passed |
| Upgraded after activation, keeping its databases | Validating on the network's ledger within 10 seconds |

As in section 6.2, the blocked servers went on building ledgers for themselves and logged a mismatch for 15 ledgers: exactly the ledgers in which the amendment changes a result (the first burn at 1026, the ten post-activation burns, the refused cancel of an expired listed escrow, and three Batch transactions with burns). In the 18 other ledgers that held test transactions they logged none. Release 3.4.1 and the base build logged the same 15.

All eleven servers agreed on audit ledger 1145 (hash `E644DB6E2351012E399598F757881BC198B9AA0E2D1A90F8B0477125F714309E`). Supply: 68,899,934,999.967149 XRP, the starting 100,000,000,000 less the same 31,100,065,000.000001 burned as in section 6.2 and 0.032850 in fees. Servers 1 to 9 have no error line in their logs; the 175 error lines of servers 10 and 11 are their messages about the unsupported amendment and their reports of those 15 mismatches. No invariant failure and no fatal message on any server.

The finish attempted ledger after ledger (section 6.3) was part of this run too: 476 attempts from ledger 523; the last refused one in ledger 1024; no attempt fell in ledger 1025; the attempt in ledger 1026 burned the escrow.

Results are in `TEST-REPORT-appendix-mixed-release.md`.

### 7.5 Listed-wallet, token and Batch scenarios again, and six cases not tried before

Five validators on the test variant of `dd183c5`, main-network amendments, 09:28 to 10:26 UTC. **58 of 58 cases passed, 407 checks.** The five server logs contain no invariant failure, no fatal message and no error line, and no assertion fired.

The 52 cases of sections 6.3 to 6.6 gave the same results as before on the new commit. In the retried finish, 346 attempts were made from ledger 523; the one in the activation ledger, 1025, was refused; none fell in 1026; the one in 1027 burned the escrow.

The six new cases close most of the behaviour gaps listed in the first version of section 10:

| Case | Outcome |
|---|---|
| **A listed wallet controlled by a signer list.** On the main network the listed wallets are controlled by a 4-of-8 signer list. A second listed wallet (#17) is given a list of eight test signers, any four to sign | Three signers cannot create an escrow (`tefBAD_QUORUM`). Four can. Their cancel of it is refused; an unrelated account burns it (60 XRP). A second escrow, finished by four signers on the wallet's own behalf, is burned too (65 XRP) and not returned |
| **The two other Batch modes** | "Only one": a failing finish, then a burn, then another finish. The first two are recorded (`tecNO_TARGET`, success), the third does not run; 11 XRP destroyed. "Until failure": a burn, a failing finish, a third finish. The first two are recorded, the third does not run; 12 XRP destroyed. Destroyed XRP matched to the drop both times |
| **Credentials on a burn** | Naming a credential the sender has not accepted: refused (`tecBAD_CREDENTIALS`), nothing destroyed, escrow intact. After acceptance: burned (14 XRP) |
| **Token with a 1% transfer fee** | The same token escrow is created by an ordinary account and by the listed wallet, and finished by its destination. Same results for both, and both owners end with the same balance; nothing destroyed |
| **Token line frozen by the issuer** | The issuer freezes both owners' trust lines while their escrows are pending. The finishes give the same result for both (they succeed); nothing destroyed |
| **Token that needs the issuer's authorization** | To an authorized destination: created and delivered for both owners alike. To a destination without a trust line: creation refused for both alike (`tecNO_LINE`) |

In the three token cases the test does not judge what the issuer's setting should do, which is upstream behaviour. It checks that a listed wallet's token escrow gets exactly the result an ordinary account's gets at each step, ends with the same balance, and that no XRP is destroyed beyond fees.

All five validators agreed on audit ledger 1330 (hash `7FA4CD4500435763A1827A8C1E199CC2E8ABD65F50C8AC9F4CFCD3DCC969C1F7`); no escrow owned by a listed wallet remained. Supply: 68,897,934,444.960649 XRP, the starting 100,000,000,000 less 31,102,065,555.000001 burned (175 XRP more than in section 6.4, from the new cases) and 0.039350 in fees.

One Batch case from the earlier list was not run on a network: a Batch signed by several accounts. The server has no command that produces the second account's signature, so it would need a separate signing library. It is covered by the new unit test in section 7.3.

Results are in `TEST-REPORT-appendix-listed-wallets-dd183c5.md`.

### 7.6 Randomized test, three builds

The test of section 6.7 again at `dd183c5`, with one more comparison: each seed's "not enabled" transactions were also run on **release 3.4.1**. 100 seeds, about 1,500 transactions per run, 10:26 to 11:33 UTC.

| | |
|---|---|
| Runs | 400 (100 seeds, four runs each) |
| Transactions | 600,355, in 285,173 ledgers |
| Results that differ from the model | **0** |
| Supply or ledger-state differences from the model | **0** |
| Amendment enabled (stock build of `dd183c5`) | 100 runs; 150,091 transactions; 2,321,960.179121 XRP burned, each drop accounted for |
| Amendment not enabled, three builds | 300 runs; 450,264 transactions; 0 XRP burned |
| Stock build of `dd183c5` against the base build **and against release 3.4.1**, amendment not enabled | 100 seeds: identical results for all 150,088 transactions and identical final ledgers on all three builds, for every seed |
| Server logs of the 400 runs | 0 invariant failures, 0 fatal messages, 0 errors |

For an operator this is the most direct evidence about installing the build before any vote: with the amendment not enabled, it processed 150,088 random escrow transactions exactly as the server they run today does.

Results per run are in `TEST-REPORT-appendix-randomized-dd183c5.md`.

### 7.7 Randomized test on a network

The randomized test of sections 6.7 and 7.6 sends its transactions to one server working alone, where each transaction gets its own ledger. Two further runs sent random transactions to a network of validators, where transactions arrive in groups, are proposed, agreed by consensus and applied in the canonical order of a closed ledger. The model is the same one: it predicts every result, every balance and the supply, and the test compares them after each ledger.

The harness sends a group of 4 to 24 transactions, waits until all of them are in validated ledgers, and reads back the result each one received there. A transaction that never reaches a ledger (a malformed one, for example) is only checked against the model's prediction of the immediate answer.

| | Amendment enabled | Amendment not enabled, three builds |
|---|---|---|
| Validators | 5, all on the test variant of `dd183c5` (assertions enabled) | 6: two on the stock build of `dd183c5`, two on the base build, two on release 3.4.1 |
| Starting ledger | Random ledger of seed 501: 260 escrows, 154 owned by listed wallets; `EscrowBurn` enabled from the start | Random ledger of seed 502: 260 escrows, 160 owned by listed wallets; `EscrowBurn` not enabled |
| Duration | 2 hours (12:10 to 14:10 UTC) | 45 minutes (14:11 to 14:56 UTC) |
| Transactions | 27,232, in 1,939 groups; last ledger 2,559 | 9,334, in 664 groups; last ledger 1,060 |
| Results that differ from the model | **0** | **0** |
| Supply or ledger-state differences from the model | **0** | **0** |
| XRP burned | 30,813.086753, each drop accounted for | 0 |
| Validators at the end | 5 of 5 proposing, on the same ledger with the same hash | 6 of 6 proposing, on the same ledger with the same hash, on all three builds |
| Server logs | 0 invariant failures, 0 fatal messages, no assertion fired; 1 error line (below) | 0 invariant failures, 0 fatal messages, 0 error lines |

In the enabled run 1,664 finishes succeeded. 8,334 finishes were refused with `tecNO_PERMISSION`: ordinary escrows that were still locked, were past their cancel time, or whose destination accepts deposits only from itself. 3,441 cancels were refused with `tecNO_PERMISSION`: ordinary escrows that cannot be cancelled yet, and every cancel of a listed wallet's escrow.

Both starting ledgers have the main network's enabled amendments (section 6.1).

The second run is the network form of the comparison in section 7.6. Six validators on three different builds took part in one consensus: the amendment's commit, the commit it is based on, and the release validators run today. Had any build computed a different result for any of the 9,334 transactions, its validators would have built a different ledger and dropped out of agreement. They did not: after 1,060 ledgers all six returned the same ledger hash, state hash and XRP total, and the results matched the model, in which listed wallets are ordinary accounts while the amendment is not enabled.

**The one error line.** Validator 1 of the enabled run logged `Server:ERR RPC request processing duration = 10303288 microseconds` for a `tx` request, at 13:40:54 UTC. It is a report that one lookup by the test harness took 10.3 seconds. At that moment all five validators logged the same stall in their database jobs (`LoadMonitor:WRN Job: WAL run: 10800ms`, `SQLiteDatabase:WRN checkoutDb took 7874 ms`), which means the machine's disk did not answer for about ten seconds; the five processes share one disk. The network continued afterwards without a missed result. The cause is the test machine, not the code.

Results are in `private-network/results-random-network-enabled-commit-dd183c5.json` and `results-random-network-builds-commit-dd183c5.json`.

### 7.8 Memory-error and undefined-behaviour checks, and coverage of the changed code

**Method, and its limit.** The project's own sanitizer build instruments the whole server and every dependency library, which needs all dependencies rebuilt and does not fit on the test machine. A narrower build was made instead. (The project's whole-server sanitizer builds were later rehearsed on GitHub's machines; section 7.12 has the results.) The 45 source files that matter were compiled a second time with AddressSanitizer and UndefinedBehaviorSanitizer (`-fsanitize=address,undefined`) and linked into the unit-test binary in place of their ordinary objects: every escrow transaction, the invariant checks, the transaction engine (`src/libxrpl/tx/`), the ledger helpers, the account list, and the escrow and Batch test suites with their helpers. So the amendment's code and the code around it are checked; the rest of the server and the libraries (Boost among them) are not instrumented. ThreadSanitizer was not run. The base is the test variant of `dd183c5`, so the server's assertions were active too.

| Run | Suites | Result | Sanitizer reports |
|---|---|---|---|
| Address (heap and stack), leak and undefined-behaviour checks | `EscrowBurn`, `Escrow`, `EscrowSmart`, `Batch`, the four `Invariants` suites, `Sponsor` | 9 suites, 248 cases, 30,792 checks, 0 failures | **0** |
| The same without AddressSanitizer's stack checks (see below) | `EscrowToken` | 148 cases, 28,923 checks, 0 failures | **0** |
| | `EscrowBurn`, `Escrow`, `EscrowSmart`, `Batch` again on that build | 187 cases, 16,037 checks, 0 failures | **0** |

**Why the token suite needed a second build.** In the first build the `EscrowToken` suite stopped with an AddressSanitizer report, and the report is a known false alarm of the tool, not a memory error. One upstream case in that suite ("MPT large locked rate") makes a transaction throw an exception on purpose and expects the result `tefEXCEPTION`. Test transactions run inside a Boost coroutine, which has its own stack. AddressSanitizer can follow an exception across such a stack only if Boost was built with sanitizer support, which it was not here. The tool said so itself immediately before the report: `WARNING: ASan is ignoring requested __asan_handle_no_return ... False positive error reports may follow`, with a reference to its issue 189. The report was then raised inside the sanitizer's own runtime (`__asan_handle_no_return`, `sigaltstack`), at the point where the exception leaves `Transactor::apply`. The escrow involved is a token escrow, which is never a burn target, and the same case passes on every other build.

For that suite the same files were therefore compiled once more with the stack checks left out (`--param asan-stack=0`). Heap checks (overflow, use after free), leak detection and every undefined-behaviour check stayed on. On that build the suite ran to the end with no report; the tool printed its warning once, at the same case, and nothing followed. Both logs of the first build are kept.

**Coverage.** In the first run the four production files the amendment touches were compiled for coverage (`gcov`, no optimization). The table counts the lines the amendment added to each file, as the difference from the upstream base shows them.

| File | Added lines that are executable | Executed by the unit tests | Not executed |
|---|---|---|---|
| `EscrowFinish.cpp` | 44 | 33 | 11 |
| `EscrowCancel.cpp` | 2 | 2 | 0 |
| `InvariantCheck.cpp` | 17 | 17 | 0 |
| `BurnedEscrowAccounts.cpp` | 19 | 15 | 4 |
| **Total** | **82** | **67** | **15** |

Every line that carries the amendment's own logic is executed: the decision that an escrow is a burn target, the burn itself, the refusal of a cancel, and the invariant's three checks. The 15 lines not executed are these:

| Lines | What they are | Why no unit test reaches them |
|---|---|---|
| 7 in `EscrowFinish.cpp` | The fallback that checks a crypto-condition again when its earlier result is no longer cached. Upstream code, moved unchanged into the shared function | The result is always cached when a test applies a transaction straight after checking it. Upstream marks these lines as excluded from coverage (`LCOV_EXCL`), and the marks moved with them |
| 4 in `EscrowFinish.cpp` | `tefBAD_LEDGER` when the escrow cannot be removed from a directory. The same two checks stand in the ordinary path | Needs a corrupted ledger. Marked `LCOV_EXCL`, as upstream marks its own two |
| 2 in `BurnedEscrowAccounts.cpp` | Checks, made when the list is first used, that stop the server if an address in the list is invalid or listed twice | The list is valid. At `dd183c5` these two lines did not carry the project's `LCOV_EXCL` mark; the follow-up commit `ca1a06f` adds it (section 7.13) |
| 2 in `BurnedEscrowAccounts.cpp` | A function returning the number of listed accounts | Used only by the separate `xrpl_tests` program (`BurnedEscrowAccounts.*`, section 4.2), which was not part of this instrumented run |

Branch figures are in the kept files. On the amendment's lines, the branches never taken are inside the lines above, inside logging statements, or are branches the compiler generates within one source expression.

For the whole files, these nine suites execute 87% of the lines of `EscrowFinish.cpp`, 94% of `InvariantCheck.cpp`, 79% of `BurnedEscrowAccounts.cpp` and 53% of `EscrowCancel.cpp`. The last figure is low because much of that file is the token branches of a cancel, and the token suite could not contribute to the coverage run (it stopped on the false alarm above).

Logs, the `gcov` output and the scripts are in `private-network/logs-sanitizers-coverage/`.

A later run measured coverage with every test and with the project's own coverage settings (section 7.11). There `EscrowCancel.cpp` is executed completely and `EscrowFinish.cpp` to 99%, and the only added lines not executed are the two list checks.

### 7.9 35-validator run on the final commit

The 35-validator test of section 5 was run a third time, on 2026-11-20 from 15:27 to 20:22 UTC, on the test variant of `dd183c5` (the servers report version `0.0.0-dev+dd183c5`). It started from a new ledger and used the same script and the same 4-hour majority period.

| | First run, `e2f4f1b` | Repeat, `e2f4f1b` | Final commit, `dd183c5` |
|---|---|---|---|
| Cases passed | 38 of 38 | 38 of 38 | 38 of 38 |
| Invariant failures, fatal messages | 0, 0 | 0, 0 | 0, 0 |
| Error lines in the 35 server logs | 23, within one minute (section 5.6) | 0 | 6, at one moment (below) |
| 28 of 35 voting yes | No majority | No majority | No majority |
| 29 of 35 voting yes | Got majority (ledger 513) | Got majority (ledger 513) | Got majority (ledger 513) |
| Vote withdrawn | Lost majority (ledger 769) | Lost majority (ledger 769) | Lost majority (ledger 769) |
| 33 of 35 voting yes | Got majority (ledger 1025) | Got majority (ledger 1025) | Got majority (ledger 1025) |
| Enabled | Ledger 5889, 4 hours 6 minutes later | Ledger 5889, 4 hours 5 minutes later | Ledger 5889, 4 hours 5 minutes later |
| Burned | 31,100,044,000.000001 XRP | 31,100,044,000.000001 XRP | 31,100,044,000.000001 XRP |
| Transaction fees destroyed | 0.060250 XRP | 0.060270 XRP | 0.060310 XRP |
| Supply at the audit | 68,899,955,999.939749 XRP | 68,899,955,999.939729 XRP | 68,899,955,999.939689 XRP |

All 184 checks of the 38 cases gave the expected value. The amendment got its majority at 16:10:12 UTC and was enabled at 20:15:12 UTC. All 35 validators agreed on the audit ledger (6003, hash `B3C02B37239FBC8FA42C967CEC1BCB60827BFECF88928D66FC865BB631237210`); the supply in its header equalled the sum of every account balance and every remaining escrow, and no escrow owned by a listed wallet remained. Validators stopped and started again, with and without their databases, before activation and after the burns, came back onto the network's ledger. No assertion fired.

**The six error lines: the machine's disk stalled for ten seconds. They were not caused by the code.** The evidence:

- **Timing.** All six lines were written at 19:10:15 UTC, at ledger 4599. The amendment was enabled at ledger 5889, 65 minutes later. Until then the burn code does not run at all.
- **What the lines say.** Validators 5, 9 and 34 logged two lines each: that the ledger 4599 they had built (hash `E587BDBB…`) was not the one the network validated (hash `BFC4F7B8…`), and the server's own diagnosis, `MISMATCH on close time`.
- **The two versions of ledger 4599 differ in the close time only.** Validator 34's log gives the header of the ledger it built, and the validators' ledger databases give the validated one. Both have the same parent (`F28B82D2…`), the same transaction set (`7D334B34…`), the same resulting account state (`DED8E1E6…`) and the same total XRP. The three validators recorded the close time as 19:10:02, the network as 19:10:10. No transaction was processed differently.
- **What was happening on the machine.** From 19:10:06 every one of the 35 servers logged jobs that had waited for seconds. Twelve reported `Server stalled for 10 seconds`, and database writes took up to 13.4 seconds. The 35 logs hold 683 warning lines for that minute, against fewer than 50 for most minutes of the wait. The three validators closed ledger 4599 while the others were still stalled (validator 34 logged 33 of 35 as lagging); when the others resumed, the network closed it eight seconds later.
- **Recovery.** The three validators took the network's ledger, were out of consensus for two seconds (19:10:16 and 19:10:17), and were proposing again from ledger 4600.

The stall came from the Windows side of the test machine, not from the test network. Between 19:07 and 19:18 UTC about 0.8 GB of the system drive was used up, of which the network's files account for about 0.13 GB. In that time a Windows background service rewrote its databases, and the test's operator ran file and `git` queries on the same drive while preparing this report. Which of them stalled the disk was not established.

Warnings are not counted above. Outside that moment, single validators logged that their view of consensus had changed and switched to the network's ledger without any error line: at start-up, after each restart the test makes, and on four occasions during the wait (six validators in all).

Per-transaction results are in `TEST-REPORT-appendix-35-validators-dd183c5.md`. The run's own log, the six error lines, the comparison of the two ledgers and the warning counts are in `private-network/logs-35-validators-dd183c5/`.

### 7.10 What went wrong in these tests, and the cause of each

None of the following was caused by the amendment's code. Each is recorded with its evidence.

| What was seen | Cause | Where the cause was | What was done |
|---|---|---|---|
| A full unit-test run stopped: the child process running `xrpl.server.ServerStatus` aborted on an assertion inside Boost.Beast (`soft_mutex.hpp:75`, `id_ == T::id`), reached from `BaseWSPeer<SSLWSPeer>::close` | A race in closing a websocket in that upstream test, visible only in a build with assertions enabled. No escrow code is involved | Upstream test and library | The suite passed three times alone, and two later full runs passed (section 7.3). The stopped run's log is kept |
| The first network randomized run was stopped after 28 minutes: the harness ended with `KeyError: 'sequence'`, and a validator had logged `OpenLedger:FTL apply: xrpl::SLEBase::newSLE : entry already exists` | The random starting ledger planted escrows at sequence numbers 1001 to 1260 while accounts started at sequence 1. In a long run an account's own sequence reached the number of an escrow planted for it, so an ordinary `EscrowCreate` tried to create an entry that already existed. That state cannot occur on a real ledger, where a sequence number is used once | Test ledger (`random_test.py`) | Accounts in the random ledger now start at sequence 5000, and the model no longer applies a transaction that did not reach a ledger. The run was repeated from the start (section 7.7). The validators' logs of the stopped attempt were not kept, because the repeat used the same folder; the harness log and the fatal line are kept |
| One error line in the two-hour network randomized run: an RPC request took 10.3 seconds | The machine's disk did not answer for about ten seconds; all five validators logged the same stall at the same moment (section 7.7) | Test machine | Nothing; the run passed |
| An AddressSanitizer report in the `EscrowToken` suite | A false alarm the tool announces itself: an upstream test throws on purpose inside a coroutine, and Boost was not built with sanitizer support (section 7.8) | Sanitizer build method | The suite was run on a build without stack checks, with no report |
| The first sanitizer build did not link | The link script picked the wrong part of the build system's link command | Test script | Corrected; the objects did not need recompiling |
| 175 error lines on the two servers that were not upgraded in the mixed network | Their expected messages about the unsupported amendment and about the 15 ledgers they built differently after activation (section 7.4) | Expected behaviour of an old server | Nothing |
| Six error lines in the 35-validator run: validators 5, 9 and 34 built ledger 4599 with a different close time from the network's | The machine's disk stalled for about ten seconds, 65 minutes before activation, and all 35 servers logged the stall. The two versions of the ledger hold the same transactions and the same resulting state (section 7.9) | Test machine | Nothing; the three validators took the network's ledger within two seconds, and the run passed |
| The appendices showed some supply figures rounded to the nearest 8 or 16 drops, and two figures in section 5 were copied from them | The script that turns a result file into appendix tables read integers above 2^53 as floating-point numbers. The result files hold exact integers, and the tests compare exact integers, so no test result was affected | Report script (`results-to-markdown.js`) | Script corrected, every appendix regenerated, and the figures in sections 5.5 and 5.9 corrected |
| The first full unit-test run on the stock build stopped: three of the four test processes ended within 13 seconds of the start, and the suites they were running (`xrpl.app.AccountDelete`, `xrpl.app.Flow`, `xrpl.app.NFTokenBurn`) were reported as not completed. The kernel logged a segmentation fault for each of the three | Each of the three printed `multi_runner_child N: Assuming parent died, exiting.` The upstream test runner ends a test process when its parent shows no sign of life for 2.5 seconds (`src/test/unit_test/multi_runner.cpp`, a file the amendment does not change). It does so with `std::exit` while the suite is still running on another thread, and that is where the segmentation faults came from: two in Boost.Regex and one in `STObject::set`, none in escrow code. The run had started straight after the link step that produced the binary, on a machine with 7.8 GB of memory; what held the parent process up for those seconds was not measured. No out-of-memory kill was recorded. The fourth process went on alone and ran the other 255 suites, among them every escrow and invariant suite, with 0 failures. The discarded run of section 4.3 shows the same message, from all four processes | Upstream test runner, on a stalled test machine | The complete run was repeated twice straight afterwards: 258 suites and 0 failures each time, the three suites included. The stopped run's log and the kernel messages are in `private-network/logs-new-tests/` |
| The build of the stock server with unit tests paused once, at step 504 of 690 | Free space on the Windows drive fell under the build script's limit of 1 GB. The swap file of the Linux virtual machine is on that drive and had grown to 1.2 GB while two compile jobs ran; it is given back only when the virtual machine stops | Test machine | The virtual machine was left to stop, and the build was continued with one compile job from the step where it had stopped |

### 7.11 Rehearsal of the project's CI: its two default Linux build-and-test jobs

The project's CI starts only for a pull request against `XRPLF/rippled` and builds on XRPLF's own machines (section 4.4). On 2026-11-21 the two Linux build-and-test jobs that CI starts by default for a pull request were run in the private repository, on GitHub's machines, on the final commit `dd183c5`. **Both jobs passed, every step.** The workflow is `.github/workflows/ci-rehearsal.yml` on the documents branch; the run is number 44877103557 on the repository's Actions page.

**What is the same as in the project's CI.**

- The container image, `ghcr.io/xrplf/xrpld/nix-ubuntu:sha-d3a71b2`, and with it the tools: GCC 15.3.0, Clang 23.1.0, CMake 4.4.3, Conan 2.33.0.
- The dependency packages, downloaded prebuilt from XRPLF's package server.
- The two job configurations, which are the output of the project's own matrix script (`.github/scripts/strategy-matrix/generate.py -c linux -m`) at the tested commit.
- The CMake arguments. Among them are `-Dwerr=ON -Dwextra=ON`, which turn compiler warnings into errors, and `-Drust=ON`; no local build used these three.
- The steps and their order, taken from the project's `reusable-build-test-config.yml`.

**What differs.** The header of the workflow file lists every difference. The jobs ran on GitHub's standard machine (2 processors, 7.7 GB of memory) and not on XRPLF's; the time limit was 6 hours, not 3; all processors were used, not all but two; unused software was removed from the machine first to make room; there was no compiler cache and nothing was uploaded except the logs; the code was checked out at a fixed commit.

| Step | Clang 23, Release (`ubuntu-clang-release-amd64`) | GCC 15, Debug with coverage (`ubuntu-gcc-debug-amd64-coverage`) |
|---|---|---|
| Build of every target, warnings treated as errors | Completed: 1,017 build steps, no warning line in the log; 1 h 37 min | Completed: 1,017 build steps, no warning line in the log; 2 h 3 min |
| Version the server reports | `0.0.0-dev+dd183c5` | `0.0.0-dev+dd183c5.DEBUG` |
| Checks of the binaries (no build-environment paths left in them; statically linked) | Passed | Passed |
| Export of the server definitions | Completed | Completed; the file is identical to the Clang job's |
| `xrpl_tests` | 1,226 passed, 1 skipped | 1,226 passed, 1 skipped |
| `xrpld_tests` | 14 passed | 14 passed |
| `xrpld --unittest` | 258 suites, 5,384 cases, 1,304,306 checks, 0 failures; 698 seconds on two test processes | 258 suites, 5,384 cases, 1,304,304 checks, 0 failures; 3,901 seconds on one test process |
| The amendment's suite, `xrpl.app.EscrowBurn`, within that run | 42 cases, 0 failures | 42 cases, 0 failures |
| The three `BurnedEscrowAccounts` tests, within `xrpl_tests` | Passed | Passed |
| Rust tests | 1 passed | 1 passed |
| Benchmarks | The one benchmark program ran and exited normally | Not part of this configuration |
| Coverage report | Not part of this configuration | Produced: 81.6% of lines, 88.1% of functions and 69.7% of branches of the whole code base |
| Whole job | **Passed**, 1 h 56 min | **Passed**, 3 h 19 min |

**Differences from the local results.**

- `xrpl_tests` has one test more than in the local runs (1,227 against 1,226). The test lists were compared name by name: the extra one is `RustInteropTest.hello_world`, which is compiled only with `-Drust=ON`. The skipped test is the same upstream test as before.
- The lists of unit-test cases were compared name by name with the local stock run: they are the same in both jobs, apart from a folder path that one upstream case prints in its name. The totals of checks are 1,304,306 and 1,304,304, against 1,304,305 and 1,304,302 locally. Three checks of `xrpl.protocol.STAccount` exist only in a build without assertions (section 7.3). The remaining differences, of one or two checks in 1.3 million, were not traced: a complete run does not print the number of checks of each suite. No check failed in any run.

**Coverage of the amendment's lines.** This is the first coverage figure from a complete run of every test; the run of section 7.8 used nine suites. The script `coverage_of_added_lines.py` reads the job's coverage report and the difference between the base and the final commit.

| File | Added lines the report counts as executable | Executed | Not executed | Whole file |
|---|---|---|---|---|
| `EscrowFinish.cpp` | 32 | 32 | 0 | 202 of 204 lines (99.0%) |
| `EscrowCancel.cpp` | 2 | 2 | 0 | 70 of 70 lines (100%) |
| `InvariantCheck.cpp` | 17 | 17 | 0 | 676 of 686 lines (98.5%) |
| `BurnedEscrowAccounts.cpp` | 19 | 17 | 2 | 17 of 19 lines (89.5%) |
| **Total** | **70** | **68** | **2** | |

The two lines not executed are the list checks that stop the server when an address in the list is invalid or listed twice, the same two as in section 7.8. The count of executable lines is lower than the 82 of section 7.8 because the project's coverage tool leaves out the lines marked `LCOV_EXCL` (11 of them in `EscrowFinish.cpp`) and counts one further line of that file differently. The two lines of the function that returns the number of listed accounts are executed here, because `xrpl_tests` ran on the same build. Headers and test files are not part of the project's coverage report.

**Nothing went wrong in this run.** No step failed, none was repeated, and neither job came near the time limit or the machine's disk limit (11 GB were free at the end of the larger job).

**What the rehearsal does not show.** It is not the project's CI, and a pass here does not replace a pass there. The CI's macOS and Windows jobs were not run, nor the jobs of its full set (ARM, whole-server sanitizer builds, packaging), nor its checks of the pull request itself (title, description, signed commits). The network tests and the randomized tests were not repeated on these two builds; they ran unit tests only.

The build log, the test logs, the complete job log, the server definitions and the coverage report of each job are in `private-network/logs-ci-rehearsal/`.

### 7.12 Rehearsal of the project's whole-server sanitizer builds

The full set of jobs of the project's CI has eight sanitizer builds on Linux: GCC and Clang, Debug and Release, each once with AddressSanitizer and once with UndefinedBehaviorSanitizer. In these builds the whole server and every dependency library are instrumented, which the narrow run of section 7.8 could not do. The CI has no ThreadSanitizer build. On 2026-11-21 five of the eight configurations were started in the private repository, on GitHub's machines, with the workflow `.github/workflows/ci-rehearsal-sanitizers.yml` on the documents branch.

**Result.**

- **Undefined-behaviour sanitizer: two builds passed every step, with no sanitizer report** (Clang 23 Debug and GCC 15 Debug). Each ran every test: 258 suites, 0 failures, the amendment's 42 cases among them.
- **Address sanitizer: one build passed every step, with no memory-error report** (Clang 23 Release), when every suite was started in a process of its own. All 258 suites ran, with 0 failures. The amendment's suite `xrpl.app.EscrowBurn` ran first: 42 cases, 1,413 checks, 0 failures, and no sanitizer report from its process.
- **Run as one process, as the project's CI runs them, the embedded tests of that build could not be completed, on the final commit or on the base commit.** GitHub's machine has 8 GB of memory, and one test process of the address-sanitizer build used all of it and all the swap within half an hour. The same happened, at the same place, with the unchanged base commit `4d9c957`, which does not contain the amendment. So this is a limit of the machine, and it says nothing for or against the amendment.
- A third undefined-behaviour build (GCC 15 Release) was not built: the machine killed the compiler, for lack of memory, while it compiled an upstream test file.

**What is the same as in the project's CI.** The container image and compilers (section 7.11); the dependency packages, which XRPLF's package server provides prebuilt with the sanitizers; the job configurations, which are the output of the project's matrix script at the tested commit; the CMake arguments; the steps and their order; and the sanitizer settings and suppression lists, which are the project's own files in `sanitizers/suppressions/`.

**What differs.** The header of the workflow file lists every difference. Beyond those of section 7.11: the number of test processes can be lowered; the free memory is printed once a minute during the embedded tests; a build whose compiler is killed is continued once with one compile job (added after the first run); and the time limit is the project's own for sanitizer builds, 6 hours.

| Run | Commit | Configuration | Build | `xrpl_tests`, `xrpld_tests` | `xrpld --unittest` | Sanitizer reports | Whole job |
|---|---|---|---|---|---|---|---|
| 44902366702 | `dd183c5` | Clang 23, Debug, undefined behaviour | Completed, 1 h 48 min | 1,226 passed, 1 skipped; 14 passed | 258 suites, 5,383 cases, 1,304,120 checks, 0 failures; 1,074 seconds on two processes. `EscrowBurn`: 42 cases, 0 failures | **0** in the build log and in all three test logs | **Passed**, 2 h 14 min |
| 44916381513 | `dd183c5` | GCC 15, Debug, undefined behaviour | Completed, 1 h 49 min | 1,226 passed, 1 skipped; 14 passed | 258 suites, 5,383 cases, 1,304,120 checks, 0 failures; 2,764 seconds on two processes. `EscrowBurn`: 42 cases, 0 failures | **0** in the build log and in all three test logs | **Passed**, 2 h 44 min |
| 44902366702 | `dd183c5` | GCC 15, Release, undefined behaviour | **Stopped by the machine** at step 828 of 1,017, after 2 h 33 min: `g++: fatal error: Killed signal terminated program cc1plus`, on `src/test/server/Server_test.cpp` | Not run | Not run | 0 in the build log up to that point | Failed: not built |
| 44902366702 | `dd183c5` | Clang 23, Release, address; two test processes | Completed, 1 h 26 min | 1,226 passed, 1 skipped; 14 passed; a leak report (below) | **Stopped by the machine** after 10 minutes: exit code 137, then GitHub lost contact with the machine. 406 case lines had been printed, none failed | No memory-error report up to that point | Failed: tests killed |
| 44914920119 | `dd183c5` | Clang 23, Release, address; one test process | Completed, 2 h 33 min | 1,226 passed, 1 skipped; 14 passed; the same leak report | **Stopped by the machine** after 31 minutes: exit code 137. Free memory fell from 5,868 MB to 38 MB and free swap from 3,002 MB to 0. 17 suites had run or started, no case failed | No memory-error report up to that point | Failed: tests killed |
| 44914930248 | `4d9c957` (base, without the amendment) | The same | Completed, 1 h 44 min | 1,223 passed, 1 skipped; 14 passed; the same leak report | **Stopped by the machine** after 30 minutes: exit code 137. Free memory fell from 5,742 MB to 77 MB and free swap from 2,938 MB to 0. The same 17 suites, no case failed | No memory-error report up to that point | Failed: tests killed |
| 44902366702 | `dd183c5` | GCC 15, Debug, address; two test processes | Completed, 2 h 15 min (step times) | The step succeeded (step times) | **GitHub lost contact with the machine** 1 h 43 min after the tests started | Unknown | Failed. GitHub kept no log of this job, so nothing more is known about it |
| 44931998859 | `dd183c5` | Clang 23, Release, address; one process per suite | Completed, 2 h 35 min | 1,226 passed, 1 skipped; 14 passed; the same leak report | 258 of 258 suites run, each with exit code 0; 5,384 different cases, 0 failures; 48 minutes. `EscrowBurn`, run first: 42 cases, 1,413 checks, 0 failures. Free memory never fell below 4,371 MB | **0** in the build log and in the log of the 258 test processes; the leak report of `xrpl_tests` (below) | **Passed**, 3 h 28 min |

All five files of server definitions that were produced are identical to those of section 7.11.

**The undefined-behaviour builds run one case fewer than an ordinary build**, 5,383 against 5,384. The lists of cases were compared name by name: the two sanitizer runs have the same list, and against the Clang Release job of section 7.11 exactly one case is missing, `xrpl.app.MPToken Partial payment divide overflow`. An upstream test file leaves that case out of undefined-behaviour builds (`#ifndef XRPL_UBSAN` in `src/test/app/MPToken_test.cpp`).

**The leak report in `xrpl_tests`.** In each of the four Clang address-sanitizer jobs, `xrpl_tests` passed all its tests and then, on exit, the sanitizer's leak checker printed a report: 373 leak records, 3,467,707 bytes in 43,175 allocations. None of the 258 `xrpld --unittest` processes of the last run printed one. The step still passes, as it would in the project's CI, because the project's settings do not let a leak report fail a test program (`halt_on_error=false`). The report does not come from the amendment: the base commit prints the same 373 records with the same sizes, although its `xrpl_tests` does not contain the three `BurnedEscrowAccounts` tests. Where the leaked memory was allocated is not known. The container image has no `llvm-symbolizer` on its search path, so the report shows addresses and not function names, and for the same reason the project's own suppression list for leaks, which matches function names in Boost.Asio, could not apply.

**What went wrong, and the cause of each.** None of it was caused by the amendment's code.

| What was seen | Cause | Evidence | What was done |
|---|---|---|---|
| The embedded tests of the Clang address-sanitizer build were killed, three times (exit code 137) | The machine ran out of memory. An address-sanitizer build needs much more memory than an ordinary one, and the free memory fell steadily from suite to suite | Free memory and swap, printed once a minute, both reached almost zero in the second and third attempt. The base commit without the amendment was killed in the same step after the same 17 suites | The test processes were reduced from two to one, which was not enough. A further run started every suite in a process of its own, and completed (below) |
| GitHub lost contact with the machine of the GCC Debug address-sanitizer job | Not known for certain, because no log exists. The job was in the same step, with two address-sanitizer test processes, as the Clang job that was killed for memory | Step times only | Not repeated so far: a Debug build with the address sanitizer is slower still, and the job could run into the 6-hour limit |
| The GCC Release undefined-behaviour build stopped | The machine killed the compiler (`Killed signal terminated program cc1plus`) while it compiled `src/test/server/Server_test.cpp`, an upstream file the amendment does not change, next to a second compile job | The compiler's message in the build log | The workflow now continues such a build once with one compile job. The GCC Debug undefined-behaviour configuration was run in its place, and passed |

**A run with one process per suite.** After these results the workflow was given an option that starts every suite in a process of its own, one after the other, the `EscrowBurn` suite first, so that the memory of one suite is given back before the next starts. The suites are the same 258: the list is read from the test registrations in the source and was compared with the log of a complete run. Run 44931998859 (Clang 23, Release, address sanitizer, final commit) was made this way on 2026-11-21, from 17:48 to 21:16 UTC, and passed every step.

- **All 258 suites ran, and every process ended with exit code 0.** None was killed and none was left out for lack of time. The 258 processes took 48 minutes together; the longest was `xrpl.app.AMM`, 274 seconds.
- **The amendment's suite ran first:** `xrpl.app.EscrowBurn`, 42 cases, 1,413 checks, 0 failures, in 12 seconds. Its process printed no sanitizer report. The upstream escrow suites `xrpl.app.Escrow` and `xrpl.app.EscrowToken`, the `Batch` suite and the invariant suites also ended with exit code 0 and no report.
- **No sanitizer report in any of the 258 processes:** no memory error, no leak report. The false alarm of section 7.8 in `EscrowToken` did not occur in this build, in which Boost is one of the sanitizer-built dependency packages. 212 processes printed the tool's standing notice that it does not fully support the context switches of Boost coroutines; it is a notice, not a finding.
- **Memory was not a limit this way.** The free memory, printed once a minute, stayed between 4,371 MB and 6,683 MB, and the swap was hardly used.
- **The cases are the same as in an ordinary run.** The step's own total is 5,404 cases and 1,307,175 checks, which is 20 cases more than the 5,384 of a complete run. The reason is the test runner's name matching: a suite name that is also the beginning of another suite's name can select that suite too. Two of the 258 names did so. `xrpl.app.LedgerReplay` also ran `LedgerReplayer`, and `xrpl.consensus.NegativeUNL` also ran `NegativeUNLVoteGoodScore` and `NegativeUNLVoteRetiredValidator`. Those three suites therefore ran twice, once under their own name, and passed both times (18, 1 and 1 cases; 2,861, 4 and 6 checks under their own names). The case lines of the log were compared with those of the Clang Release job of section 7.11: they are the same list, plus those 20 lines a second time. Counted once, the run has 5,384 cases and 1,304,304 checks. That is within the range of the complete runs of section 7.11 (1,304,306 and 1,304,304), whose small differences were not traced.
- `xrpl_tests` and `xrpld_tests` passed as in the earlier address-sanitizer jobs, with the same leak report from `xrpl_tests`.

**What the rehearsal does not show.** It is not the project's CI, and a pass here does not replace a pass there. Of the eight sanitizer configurations, three passed: two with the undefined-behaviour sanitizer and one with the address sanitizer. The address-sanitizer pass differs from the CI in one way that matters: every suite ran in a process of its own. A memory error that needs two suites in the same process, one leaving something behind for the next, would not show this way; the amendment's suite does not depend on another suite. The leak report of `xrpl_tests` is unexplained, although it is the same without the amendment. The GCC Debug address-sanitizer job that GitHub lost was not repeated, and the GCC Release undefined-behaviour configuration was not built. The three configurations not started are GCC Release and Clang Debug with the address sanitizer, and Clang Release with the undefined-behaviour sanitizer.

The logs of every job, including the stopped ones, are in `private-network/logs-ci-rehearsal-sanitizers/`.

### 7.13 A follow-up commit, `ca1a06f`: a test for a sponsored escrow, and coverage marks

After the tests above, two small items from the "not tested" list were closed in one further commit, `ca1a06f`, made on 2026-11-21 on top of `dd183c5`. It is now the tip of the branch. It changes two files, adds 86 lines and removes 1.

**What changed.**

- **A new unit-test case, "A burn releases the reserve of a sponsored escrow"**, in `src/test/app/EscrowBurn_test.cpp`. Under the upstream `Sponsor` amendment another account, the sponsor, can cover the reserve of a ledger object. The case writes a listed wallet's escrow that names a sponsor into the test ledger, with the three counters set as `EscrowCreate` leaves them, and burns it from an ordinary account. It checks that the escrow is gone; that the owner's count of owned objects and of sponsored objects, and the sponsor's count of sponsoring objects, each fall from 1 to 0; that the sponsor's own object count and balance are unchanged; and that neither the destination nor the owner receives any XRP, while the sender pays the fee only. The transaction also has to pass every invariant check, including the supply rule. The case runs in the two configurations of the suite in which `Sponsor` is enabled, so the suite now has 44 cases, and 1,499 checks on the stock build.
- **Coverage marks on the two list checks** in `src/libxrpl/protocol/BurnedEscrowAccounts.cpp`, which stop the server if an address in the list is invalid or listed twice (section 7.8). Each check is now in braces between the project's `LCOV_EXCL_START` and `LCOV_EXCL_STOP` comments, the form upstream uses for the same situation in `src/libxrpl/protocol/Permissions.cpp`; the one-line form of the mark would have exceeded the line length.

**The compiled server code is unchanged.** The only production file touched is `BurnedEscrowAccounts.cpp`, and the change there is comments and braces. To show that it changes nothing in the server, the file's version at `dd183c5` and its version at `ca1a06f` were each compiled with the exact compile command of the stock build, and again with that of the test variant. In both builds the two object files are identical byte for byte once their debug information is removed (`strip --strip-debug`), and the disassembly is identical; with debug information they differ, because it records source line numbers. The script is `build/wsl_compare_object.sh`, and its output is in `private-network/logs-new-tests/object-comparison-ca1a06f.txt`. The other changed file is a test file.

**Tests repeated on `ca1a06f`.** On the two changed files, `clang-format` 23.1.3 and the project's style scripts requested no change, and `clang-tidy` 23.1.4 with the project's configuration reported 0 diagnostics. Every unit test was then run on the same two builds as in section 7.3:

| Test | Stock build (Release, assertions off) | Test variant (assertions on) |
|---|---|---|
| `xrpld --unittest`, every suite | 258 suites, 5,386 cases, 1,304,391 checks, **0 failures**; 511 seconds | 258 suites, 5,386 cases, 1,304,388 checks, **0 failures**; 358 seconds |
| `xrpl.app.EscrowBurn` | 44 cases, 0 failures | 44 cases, 0 failures |
| `xrpl_tests` | 1,225 passed, 1 skipped | 1,225 passed, 1 skipped |
| Version the server reports | `0.0.0-dev+ca1a06f` | `0.0.0-dev+ca1a06f` |
| SHA-256 of the tested `xrpld`, not stripped | `1f828f7b344408c8cf903ca45d09841963f8fb5c25c149b072d171ed256a7b11` | `ea3c9ddfb36850c523edc580b6067aff69c8dac1fc871ba494312a217cc8da97` |

Against the runs of section 7.3 each total is higher by exactly the new test: 2 cases and 86 checks (1,304,305 to 1,304,391 on the stock build, 1,304,302 to 1,304,388 on the variant). Both runs completed at the first attempt. Before the commit was made, the stock build had run the `EscrowBurn`, `Escrow` and `Sponsor` suites alone, and they passed. The script is `build/wsl_followup.sh`; the logs are `private-network/logs-new-tests/unit-tests-ca1a06f-*.log`.

**Not repeated on `ca1a06f`.** The network tests, the randomized tests, the sanitizer runs, the coverage measurement and the two rehearsals of the project's CI ran on `dd183c5` and were not run again. For the server this is justified by the comparison above: its compiled code is the same. Two things remain unconfirmed by a run: that the coverage report now leaves the two marked lines out, and that the new test case passes under the sanitizers and on the CI's compilers. The free GitHub Actions minutes of the account were used up by the rehearsals of sections 7.11 and 7.12, so those could not be repeated this month. Both were confirmed on 2026-12-01, on the release candidate (section 7.20).

### 7.14 A second follow-up commit, `25b40bd`: tests for an MPT escrow

The amendment burns only XRP escrows of the listed wallets. The rule is one function, `isBurnTargetEscrow`: the entry must be an escrow, its amount must be XRP, and its owner must be on the list. `EscrowFinish` and `EscrowCancel` both ask that function. Until now the tests showed the "amount must be XRP" part with a trust-line token only. The ledger has a second kind of token, the MPT, which is stored differently, so commit `25b40bd`, made on 2026-11-22 on top of `ca1a06f`, adds the same tests for it. It is now the tip of the branch. It changes two test files, adds 60 lines and removes 17.

**What changed.**

- **A new unit-test case, "A listed owner's MPT escrow is not a burn target"**, in `src/test/app/EscrowBurn_test.cpp`. A gateway account creates an MPT issuance with real transactions. The case then writes an escrow of 100 units of that MPT, owned by a listed wallet and still locked, into the test ledger, and finishes it from an ordinary account. The burn path ignores time locks, so a burn would succeed and remove the escrow. The case checks that the result is `tecNO_PERMISSION`, which is the ordinary finish's answer to a locked escrow; that the escrow is still in the ledger; and that the XRP supply fell by no more than the fee. It runs in all three configurations of the suite, so the suite now has 47 cases, and 1,604 checks on the stock build.
- **The existing trust-line-token case became stricter.** It now shares its body with the new case through one helper. It used to accept any failure; it now expects `tecNO_PERMISSION` exactly.
- **One more check in the direct test of the rule**, in `src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp`: `isBurnTargetEscrow` answers "no" for an MPT escrow of a listed owner. Because a cancel asks the same function, this covers the cancel side as well.

**No server file changed.** `git diff ca1a06f 25b40bd -- . ':!src/test' ':!src/tests'` prints nothing: the commit touches nothing outside the two test folders. `CODE-CHANGE-25b40bd-without-tests.diff`, the server part of the whole change, is therefore the same 508 lines as at `ca1a06f`.

**Tests on `25b40bd`.** On the changed files, `clang-format` 23.1.3 and the project's style scripts requested no change, and `clang-tidy` 23.1.4 with the project's configuration reported 0 diagnostics. Every unit test was then run on the same two builds:

| Test | Stock build (Release, assertions off) | Test variant (assertions on) |
|---|---|---|
| `xrpld --unittest`, every suite | 258 suites, 5,389 cases, 1,304,496 checks, **0 failures**; 514 seconds | 258 suites, 5,389 cases, 1,304,493 checks, **0 failures**; 358 seconds |
| `xrpl.app.EscrowBurn` | 47 cases, 0 failures | 47 cases, 0 failures |
| `xrpl_tests` | 1,225 passed, 1 skipped | 1,225 passed, 1 skipped |
| Version the server reports | `0.0.0-dev+25b40bd` | `0.0.0-dev+25b40bd` |
| SHA-256 of the tested `xrpld`, not stripped | `832358c5b26d94aadd9460ffd28a4c9ab6642f8cd09af05c5a772bcbb8c2d48f` | `ce98f6580fe2d95ad59365f5eb7749fbf5110365d11c4ed5c9b2a97418f29c55` |

Against the runs of section 7.13 each total is higher by exactly the new case: 3 cases and 105 checks (1,304,391 to 1,304,496 on the stock build, 1,304,388 to 1,304,493 on the variant). Both runs completed at the first attempt. The one skipped `xrpl_tests` case is the same as in every earlier run: `SHAMapSyncTest.invalid_state_survives_concurrent_set_immutable`, an upstream test that skips itself in any build without ThreadSanitizer. Before the commit was made, the stock build had run the `EscrowBurn`, `Escrow` and `Sponsor` suites alone, and they passed. The script is `build/wsl_followup.sh`; the logs are `private-network/logs-new-tests/unit-tests-25b40bd-*.log`.

**Not repeated on `25b40bd`, and not covered.** As for `ca1a06f`, the network tests, the randomized tests, the sanitizer runs, the coverage measurement and the two rehearsals of the project's CI were not run again; the server code is the same. The new test code has not been compiled by Clang or with the CI's warning flags, and has not run under the sanitizers. The tests show that a listed wallet's MPT escrow is not a burn target. They do not try an MPT's own settings (lock, required authorization, transfer fee) on such an escrow: those act in the ordinary upstream finish and cancel, which the amendment does not change.

### 7.15 A third follow-up commit, `8f28b0f`: the findings of the Codex review

On 2026-11-22 a second independent review was made, by OpenAI Codex, of the code at `25b40bd` and of the documents. It read the whole change and the code around it and ran static checks, and it did not build or run the server. Its report is `reviews/CODEX-REVIEW-25b40bd.md`; the response, finding by finding, is `reviews/RESPONSE-CODEX-REVIEW-25b40bd.md`. It found no critical or high defect, and six findings, two rated medium and four low. Each was checked against the code and all six are correct. One needs a change to the server code, two need better tests, and three are corrections to the documents.

Commit `8f28b0f`, made on 2026-11-22 on top of `25b40bd`, holds the code and test changes. It is now the tip of the branch. It changes two files, adds 274 lines and removes 12.

**The one change to the server code (finding F1).** A transaction may name credentials. Whether a named credential exists and is accepted is checked early, for every transaction. Whether it has expired is checked later, and an ordinary `EscrowFinish` does that as part of the destination's deposit-authorization check. A burn skips the deposit-authorization check, because nothing is deposited, and so it also skipped the expiry check: a burn that named an accepted but expired credential succeeded, where an ordinary finish returns `tecEXPIRED`. The proposal said such a burn is refused. No XRP could reach anyone this way and servers could not disagree, but the code did not do what the specification said.

`burnEscrow` in `src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp` now calls `cleanupExpiredCredentials` after the crypto-condition check and returns its result. That is the helper the ordinary finish reaches through the deposit-authorization check, and the one upstream calls directly in `ConfidentialMPTSend`, another transaction without a deposit check. With it a burn that names an expired credential returns `tecEXPIRED`, charges the fee, leaves the escrow in place and removes the expired credential, as any other transaction that names one does. The same finish sent without the credential burns the escrow, so this cannot be used to block a burn.

This is the first change to compiled server code since `dd183c5`. It is 8 added lines, of which 4 are a comment, and it does something only for a burn whose transaction names credentials.

**Changes to the tests (findings F1, F3 and F6).** All in `src/test/app/EscrowBurn_test.cpp`:

- **New case "An expired credential stops a burn"** (F1). A credential is created with an expiry time and accepted, and ledgers are closed until it has expired. A burn that names it must return `tecEXPIRED`: the escrow and the owner's balance are unchanged, the sender pays exactly the fee, and the credential is gone from the ledger. The same finish without the credential then burns the escrow. Run against the server without the change above, this case fails with `Got tesSUCCESS; Expected tecEXPIRED`: the stock tree was built once with `EscrowFinish.cpp` as of `25b40bd` and the new suite, which gave 15 failures in 56 cases, all in this case (5 in each of the three configurations). So the fault the review found by reading is shown in a running server, and the test catches it. The log is `private-network/logs-new-tests/unit-tests-8f28b0f-f1-without-fix.log`.
- **New case "An escrow made by EscrowCreate is burned and the supply adds up"** (F3). Nothing is planted except a regular key the test holds. The listed account is created by a `Payment`. Its escrow is created by an `EscrowCreate` signed with that key, and the case checks what that transaction wrote: the owner's balance, its object count, and the entry in the destination's directory. An unrelated account then finishes the escrow ten years before its finish time. The case checks that the supply fell by the escrow's amount and the two fees, and that the XRP held by all entries of the ledger, added up one by one, equals the total in the ledger's header, before and after. This is a check of the total itself, which the planted cases cannot make.
- **New case "A Batch that fails takes its burn back".** An all-or-nothing `Batch` whose first inner transaction burns an escrow and whose second fails. The escrow, the owner's object count and the supply must be as before, apart from the fee: the XRP the first inner transaction destroyed is not lost.
- **The token-escrow helper is exact** (F6). It now requires that the refused finish was applied with the fee charged, and that the supply fell by exactly the fee. Before, it accepted any supply not lower than that.
- **Planted escrows have valid times** (F3). Where an escrow has both a finish and a cancel time, the cancel time is now later, as `EscrowCreate` requires. The escrow with a release function has a cancel time, which `EscrowCreate` also requires.
- **Comments** (F3). The comment that said a listed account cannot be funded by a transaction was wrong and is corrected. The suite's header now says that a planted balance is not taken from another account, so the planted cases show changes in the supply and not the supply itself.

The three new cases run in all three configurations of the suite, so it now has 56 cases, and 1,922 checks on the stock build.

**Changes to the documents (findings F2, F4 and F5).**

- **F2, the ledger at which the rules begin.** The proposal's section 4.6 said the rules apply "from the ledger in which the amendment is enabled". They apply from the ledger after it, as section 6.3 of this report already showed. Section 4.6 now says so and describes what can still happen in the enabling ledger.
- **F4, what a burn changes.** The proposal's section 4.3.3 said the destination account is not modified, the owner's balance is not modified and the owner's object count falls by one. It now says that no account receives the escrow's amount, and lists the ordinary effects of any transaction that still occur.
- **F5, when the list is checked.** The proposal and this report called the check for an invalid or duplicate address a start-up check. The list is validated on its first lookup, not when the server starts. That lookup can happen while an `EscrowFinish` or `EscrowCancel` of an XRP escrow is classified, once the amendment is enabled, including a finish or cancel that is then refused; or in the invariant check of a transaction that removes an XRP escrow, also while the amendment is disabled. The wording is corrected in the proposal's sections 4.1 and 9 and in sections 7.8, 7.11, 7.13 and 10 of this report. The code is unchanged.

**Tests on `8f28b0f`.** On the changed files, `clang-format` 23.1.3 and the project's style scripts requested no change, and `clang-tidy` 23.1.4 with the project's configuration reported 0 diagnostics. Every unit test was then run on the same two builds:

| Test | Stock build (Release, assertions off) | Test variant (assertions on) |
|---|---|---|
| `xrpld --unittest`, every suite | 258 suites, 5,398 cases, 1,304,814 checks, **0 failures**; 358 seconds | 258 suites, 5,398 cases, 1,304,811 checks, **0 failures**; 359 seconds |
| `xrpl.app.EscrowBurn` | 56 cases, 0 failures | 56 cases, 0 failures |
| `xrpl_tests` | 1,225 passed, 1 skipped | 1,225 passed, 1 skipped |
| Version the server reports | `0.0.0-dev+8f28b0f` | `0.0.0-dev+8f28b0f` |
| SHA-256 of the tested `xrpld`, not stripped | `f8a5a63ed7a6c9059f4d5c2284140a7e177683d1556fa6d7fbfc32155bb4d016` | `9fcf1a5014b20f9a097da605e06921e4d4c187fe19e0e07aeb94e751135ed182` |

Against the runs of section 7.14 each total is higher by 9 cases and 318 checks (1,304,496 to 1,304,814 on the stock build, 1,304,493 to 1,304,811 on the variant), all in `xrpl.app.EscrowBurn`. Both runs completed at the first attempt. The one skipped `xrpl_tests` case is the same upstream test as in every earlier run. Before the commit was made, the stock build had run the `EscrowBurn`, `Escrow` and `Sponsor` suites alone, and they passed. The script is `build/wsl_followup.sh`; the logs are `private-network/logs-new-tests/unit-tests-8f28b0f-*.log`.

**Not repeated on `8f28b0f`, and not covered.**

- The network tests, the randomized tests, the sanitizer runs, the coverage measurement and the two rehearsals of the project's CI ran on `dd183c5` and were not run again. Unlike the two earlier follow-up commits, this one changes the compiled server code, so those results describe a server that differs from the tip by the one call described above. The free GitHub Actions minutes of the account are used up for this month.
- The expired-credential case was run in unit tests only, not on a network.
- The new code has not been compiled by Clang or with the CI's warning flags, and has not run under the sanitizers.
- The changed code has not been reviewed again.
- Suggestions of the review that were not taken up are listed in the response: a `Batch` variant of the credential case, token balances in the planted token cases, a release-function escrow larger than 500 bytes, dedicated unit-test cases for a delegated finish and a ticket, and a validation call at start-up.

### 7.16 A fourth follow-up commit, `22a38a2`: the follow-up review

The reviewer of section 9.1 was asked to check the answer to its findings (`reviews/FOLLOWUP-REVIEW-REQUEST.md`). Its follow-up report, `reviews/CODEX-FOLLOWUP-REVIEW-8f28b0f.md`, calls four of the six findings resolved and two partly resolved, reports no new defect in the production code, asks for three more changes and suggests four. Each point was checked against the code, and all are correct. The response is `reviews/RESPONSE-CODEX-FOLLOWUP-8f28b0f.md`.

Commit `22a38a2`, made on 2026-11-22 on top of `8f28b0f`, holds the test changes. It was then the tip of the branch. It changes two files, adds 328 lines and removes 22.

**The compiled server code is unchanged.** The commit touches one server file, `src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp`, and adds 7 comment lines to it: the order in which `burnEscrow` checks the crypto-condition and the credential's expiry. The old and the new version of the file were each compiled with the exact command of the stock build tree and compared (`build/wsl_compare_object.sh`). The two object files differ only in debug information, which records line numbers; with it removed they are identical byte for byte (219,880 bytes, SHA-256 `f77409b4161d2a0c45da72dffa3ed382660cb4732337280d25d776fae6fe74ff`). The output is `private-network/logs-new-tests/object-comparison-22a38a2.txt`. So the server code of `22a38a2` is that of `8f28b0f`.

**Changes to the tests.** All in `src/test/app/EscrowBurn_test.cpp`:

- **"A Batch that fails takes its burn back" now looks at the inner results.** The review pointed out that the case would also pass if its first inner transaction burned nothing, because it checked the outer result and the end state only, and an all-or-nothing `Batch` that fails keeps no inner transaction in the ledger. The case now applies the same two inner transactions twice, each time on a fresh ledger. Applied independently, the results recorded in the ledger must be `tesSUCCESS` for the first and `tecNO_TARGET` for the second, the escrow must be gone, and the supply must have fallen by its amount and the fee. Applied all-or-nothing, neither inner transaction may be in the ledger, and the escrow, the owner's object count and the supply must be as before, apart from the fee.
- **New case "A Batch with an expired credential on a burn".** The first inner transaction burns one escrow, and the second would burn another but names an expired credential. Applied independently: `tesSUCCESS` and `tecEXPIRED`, the first escrow gone, the second in place, the credential removed. Applied all-or-nothing: neither is in the ledger, both escrows are in place, the supply fell by the fee only, and the expired credential is still in the ledger, because the engine undoes its removal with the rest of the `Batch`.
- **"An expired credential stops a burn" checks more.** It first applies the refused finish on a closing ledger and checks the result, that the escrow is still in the ledger and in the directories of its owner and of its destination, the owner's object count, that the credential is removed, and that the supply fell by exactly the fee. It then sends a finish that fails its crypto-condition and names the expired credential: the result must be `tecCRYPTOCONDITION_ERROR`, and the credential must still be in the ledger. That is the order of the two checks which the new comment and the proposal's section 4.3.2 state.
- **New case "A burn sent with a ticket, and one sent by a delegate".** With a ticket, the sender's object count falls by one for the ticket and the escrow owner's by one for the escrow. Sent by a delegate, the sender and the delegate together pay exactly the fee and the destination receives nothing.
- **`totalXrp` counts one more entry type**, the fee amount of a `Sponsorship` entry, so the helper of the lifecycle case covers the same entries as the `XRPNotCreated` invariant.

The two new cases run in all three configurations of the suite, so it now has 62 cases, and 2,273 checks on the stock build.

**Changes to the documents.**

- **Who pays the fee.** The proposal's section 4.3.3 said the sender pays the fee. With sponsorship or delegation another account can. It now says that the selection of the fee payer is unchanged.
- **When the list is checked.** Section 7.15 of this report, the proposal's section 9 and the first response said the list is first checked when a transaction removes an XRP escrow. That left out a case: once the amendment is enabled, `EscrowFinish` and `EscrowCancel` look the list up for every XRP escrow they are given, also when the transaction is then refused. The three texts now say that the list is validated on its first lookup, wherever that happens.
- **Which error is returned.** The proposal's section 4.3.2 now states that a crypto-condition error is returned before an expired credential is looked at, and its section 10 lists the order as a point to settle before `SmartEscrow` is supported.

**Tests on `22a38a2`.** On the changed files, `clang-format` 23.1.3 and the project's style scripts requested no change, and `clang-tidy` 23.1.4 with the project's configuration reported 0 diagnostics. Every unit test was then run on the same two builds:

| Test | Stock build (Release, assertions off) | Test variant (assertions on) |
|---|---|---|
| `xrpld --unittest`, every suite | 258 suites, 5,404 cases, 1,305,165 checks, **0 failures**; 360 seconds | 258 suites, 5,404 cases, 1,305,162 checks, **0 failures**; 355 seconds |
| `xrpl.app.EscrowBurn` | 62 cases, 0 failures | 62 cases, 0 failures |
| `xrpl_tests` | 1,225 passed, 1 skipped | 1,225 passed, 1 skipped |
| Version the server reports | `0.0.0-dev+22a38a2` | `0.0.0-dev+22a38a2` |
| SHA-256 of the tested `xrpld`, not stripped | `1151514418d1a83f8dba55db44b69336907a4d95e4b14cc6b69b32b61eb3eadc` | `c91e0740cb670fcb6eca9fd3f8bc02a2ceaa2e7efbd8dab34e6517c4b6623c5c` |

Against the runs of section 7.15 each total is higher by 6 cases and 351 checks (1,304,814 to 1,305,165 on the stock build, 1,304,811 to 1,305,162 on the variant), all in `xrpl.app.EscrowBurn`. Both runs completed at the first attempt. The one skipped `xrpl_tests` case is the same upstream test as in every earlier run. Before the commit was made, the stock build had run the `EscrowBurn`, `Escrow` and `Sponsor` suites alone, and they passed. The logs are `private-network/logs-new-tests/unit-tests-22a38a2-*.log`.

**What was run on the final code, and what was not.** The review asked for this to be stated exactly.

| Check | Last run on | Run on `22a38a2`? |
|---|---|---|
| `clang-format`, style scripts, `clang-tidy` on the changed files | `22a38a2` | Yes |
| Every unit test (`xrpld --unittest`, `xrpl_tests`), stock build and test variant | `22a38a2` | Yes |
| Comparison of the compiled `EscrowFinish.cpp` with that of `8f28b0f` | `22a38a2` | Yes |
| 35-validator network run | `dd183c5` | No |
| Mixed network with release 3.4.1 | `dd183c5` | No |
| Listed-wallet, token and Batch scenarios on a network | `dd183c5` | No |
| Randomized tests, standalone and through consensus | `dd183c5` | No |
| Sanitizer runs of the escrow, Batch and invariant suites; coverage | `dd183c5` | No |
| Rehearsal of the CI's two default Linux jobs (GCC Debug, Clang Release, warnings as errors) | `dd183c5` | No |
| Rehearsal of the CI's whole-server sanitizer builds | `dd183c5` | No |

The server code of `22a38a2` differs from that of `dd183c5` by one call, the check for an expired credential in the burn path (section 7.15). The results in the lower part of the table are therefore evidence for the server before that call was added. For the final code the evidence is the unit tests, on one compiler (GCC 15) and one platform (Linux). The test code added since `dd183c5` has not been compiled by Clang or with the CI's warning flags, and has not run under the sanitizers. The free GitHub Actions minutes of the account are used up for this month.

**Not taken up, as before:** a release-function escrow larger than 500 bytes, token balances in the planted token-escrow cases, and a validation call at start-up. The follow-up review accepts the first and the last.

**What "every unit test" means.** The two test programs were run as they run by default. `xrpld --unittest` leaves out the 20 suites upstream marks as manual, and `xrpl_tests` reports three disabled tests, which are upstream's consensus simulations. None of them belongs to the amendment, and it was the same in every earlier run. The reviewer pointed this out in its final report.

**Reviewed.** The reviewer read `22a38a2` and this section in a final follow-up (`reviews/CODEX-FOLLOWUP-REVIEW-22a38a2.md`). It calls every item closed, reports no new finding and requests no further change to code or documents. It confirms from the diff that the only change to a server file is the seven comment lines, and that the logs show the figures of the table above. It did not build or run anything, and it names what remains open as validation and not as findings: network, randomized, sanitizer and cross-compiler tests on the final code.

### 7.17 A fifth follow-up commit, `52a8b31`: the Gemini review

A third reviewer read `22a38a2` (section 9.2). Its report, `reviews/GEMINI-REVIEW-22a38a2.md`, has no critical, high or medium finding and three low ones. Each was checked against the code: the first two are correct, and the third is a misreading of the diff. The response is `reviews/RESPONSE-GEMINI-REVIEW-22a38a2.md`.

Commit `52a8b31`, made on 2026-11-24 on top of `22a38a2`, holds the change. It is now the tip of the branch. It changes three files, adds 71 lines and removes 9.

**The change to the server code.** It is one condition in the supply invariant, `XRPNotCreated::finalize` in `src/libxrpl/tx/invariants/InvariantCheck.cpp`. With the amendment enabled, the check used to allow the destruction of a burn target's XRP whenever the transaction was an `EscrowFinish`, whatever its result. It now allows it only when the transaction is an `EscrowFinish` and its result is `tesSUCCESS`. A failed `EscrowFinish` that has removed a burn target fails the invariant, as any other transaction that removes one does. The log message and the comment in `InvariantCheck.h` say so. Nothing changes while the amendment is not enabled.

**Why this could not go wrong before, and why it was changed anyway.** The server discards the changes of a failed transaction before it runs the invariants. What it then applies again (the removal of expired offers, expired credentials and deleted trust lines) never touches an escrow. So no failed finish can reach the check with a burn target removed, and the condition changes the outcome of no transaction the server can produce today. The invariant is the last defence against a defect somewhere else, though, and upstream's own rules for invariants (the comment at the top of `InvariantCheck.h`) say that a state change is to be expected only of a transaction that succeeded. The reviewer cited that rule.

**Shown before and after.** The stock build was built once from the commit with that one condition taken out, and the `xrpl.app.EscrowBurn` suite was run: 6 of its 2,381 checks failed, all in the two new cases of a failed finish. Where the failed finish had destroyed the escrow's XRP, the invariants passed; that is the gap the condition closes. Where it had delivered the XRP, they failed as before, but with the message of the delivery rule and not of this one. With the condition in place the suite has 0 failures. The log is `private-network/logs-new-tests/unit-tests-52a8b31-without-the-result-condition.log`.

**Changes to the tests.** Both in `src/test/app/EscrowBurn_test.cpp`:

- **The invariant case has four more rows, thirteen in all.** Each new row simulates an `EscrowFinish` that ended with `tecNO_PERMISSION`. With the amendment, one that removed a burn target and destroyed its XRP fails the invariant, and so does one that removed it and delivered the XRP. One that removed an ordinary escrow is judged as before, and so is one that removed a listed owner's escrow while the amendment is not enabled: the result is looked at for burn targets only.
- **"A burn does not run a release function" checks the gas limit.** Before the burn, it sends a finish whose `Gas` is one above the voted limit. The result must be `tefEXCEEDS_LIMIT` and the escrow must stay. This is the reviewer's second finding turned into a test: the checks on `Gas` are made before the burn (the proposal's section 4.3.2).

The suite still has 62 cases, and 2,383 checks on the stock build, 110 more than at `22a38a2`.

**Changes to the documents.** The proposal's section on the `Escrow` entry's invariants (4.2.2 then, 4.2.3 since 2026-11-25) and its section 4.5 now say that only an `EscrowFinish` that succeeds may remove a burn target. Its section 4.3.2 lists all three checks on `Gas` that come before a burn of an escrow with a release function, and its section 10 names, as a point to settle before `SmartEscrow` is supported, that such a burn is refused while the runtime is switched off by fee voting.

**Tests on `52a8b31`.** On the changed files, `clang-format` 23.1.3 and the project's style scripts requested no change, and `clang-tidy` 23.1.4 with the project's configuration reported 0 diagnostics. Every unit test was then run on the same two builds:

| Test | Stock build (Release, assertions off) | Test variant (assertions on) |
|---|---|---|
| `xrpld --unittest`, every suite | 258 suites, 5,404 cases, 1,305,275 checks, **0 failures**; 353 seconds | 258 suites, 5,404 cases, 1,305,272 checks, **0 failures**; 357 seconds |
| `xrpl.app.EscrowBurn` | 62 cases, 0 failures | 62 cases, 0 failures |
| `xrpl_tests` | 1,225 passed, 1 skipped | 1,225 passed, 1 skipped |
| Version the server reports | `0.0.0-dev+52a8b31` | `0.0.0-dev+52a8b31` |
| SHA-256 of the tested `xrpld`, not stripped | `6aad68f3dcc21d904da4afe0ed18b1117caaea006568c535d4c392455d57947c` | `b4bccc8ad61caa865a911c30ffd9b26c7a42b4067e001bd14666f4db7b74d4c6` |

Against the runs of section 7.16 each total is higher by 110 checks (1,305,165 to 1,305,275 on the stock build, 1,305,162 to 1,305,272 on the variant), all in `xrpl.app.EscrowBurn`; the number of cases is the same. Both runs completed at the first attempt. The one skipped `xrpl_tests` case is the same upstream test as in every earlier run, and "every unit test" has the meaning given in section 7.16. Before the commit was made, the stock build had run the `EscrowBurn`, `Escrow` and `Sponsor` suites alone, and they passed. The logs are `private-network/logs-new-tests/unit-tests-52a8b31-*.log`.

**What was run on the final code, and what was not.**

| Check | Last run on | Run on `52a8b31`? |
|---|---|---|
| `clang-format`, style scripts, `clang-tidy` on the changed files | `52a8b31` | Yes |
| Every unit test (`xrpld --unittest`, `xrpl_tests`), stock build and test variant | `52a8b31` | Yes |
| The new invariant cases against a build without the new condition | `52a8b31` | Yes |
| 35-validator network run | `52a8b31` | Yes (section 7.18) |
| Mixed network with release 3.4.1 | `52a8b31` | Yes (section 7.18) |
| Listed-wallet, token and Batch scenarios on a network | `52a8b31` | Yes (section 7.18) |
| Randomized tests, standalone and through consensus | `52a8b31` | Yes (section 7.18) |
| Sanitizer runs of the escrow, Batch and invariant suites; coverage | `dd183c5` | No |
| Rehearsal of the CI's two default Linux jobs (GCC Debug, Clang Release, warnings as errors) | `dd183c5` | No |
| Rehearsal of the CI's whole-server sanitizer builds | `dd183c5` | No |

The server code of `52a8b31` differs from that of `dd183c5` in two places: the check for an expired credential in the burn path (section 7.15), and the condition on the transaction's result in the supply invariant (this section). When this section was first written, only the first three rows had run on `52a8b31`. The four network and randomized rows were run on it afterwards (section 7.18). The last three rows are still evidence for the server before both changes: the sanitizer runs, the coverage measurement and the CI rehearsals have not been repeated. The final code has therefore been built and run with one compiler (GCC 15) on one platform (Linux) only. The test code added since `dd183c5` has not been compiled by Clang or with the CI's warning flags, and has not run under the sanitizers.

**Reviewed.** The second reviewer was asked to read `52a8b31` and both sides of this exchange (`reviews/FOLLOWUP-REVIEW-REQUEST-3.md`). Its report, `reviews/CODEX-FOLLOWUP-REVIEW-52a8b31.md`, calls the production change correct. It followed the result that reaches the invariant through the transaction engine, including a success that the engine turns into `tecOVERSIZE`, the second invariant pass, the inner transactions of a `Batch` in each mode, and `simulate`, and found no reachable transaction whose result differs between `22a38a2` and `52a8b31`. It confirms that the four new invariant rows test what this section says, that the log of the run without the condition shows the six failures described above, and that the logs show the figures of the table. It found no new defect in the code and one low finding in the documents: a paragraph in the proposal's section 7 still spoke of four follow-up commits. That paragraph is corrected. It did not build or run anything.

### 7.18 The network and randomized tests repeated on `52a8b31`

Section 7.17 left a gap: the server code of `52a8b31` differs from that of `dd183c5` in two places, and only the unit tests had run on it. The five network and randomized tests of sections 7.4 to 7.7 and 7.9 were therefore run again on `52a8b31`, with the same scripts and the same settings. They ran one after another on the same machine, from 2026-11-24 19:42 UTC to 2026-11-25 06:24 UTC.

**Every test passed at the first attempt. No run was stopped or repeated. No server that has the amendment logged an error line, a fatal message or an invariant failure, and no assertion fired.**

| Test | Build of `52a8b31` | Time (UTC) | Result on `52a8b31` | Result on `dd183c5` |
|---|---|---|---|---|
| Listed-wallet, token and Batch scenarios; 5 validators | Test variant | 19:42 to 20:39 | **58 of 58 cases**, 407 checks; 0 error lines | 58 of 58 cases, 407 checks; 0 error lines (section 7.5) |
| Mixed network with release 3.4.1; 10 validators and one other server | Stock build | 20:39 to 21:28 | **46 of 46 cases**, 231 checks; 0 error lines on the nine servers with the amendment | 46 of 46 cases, 231 checks; the same (section 7.4) |
| Randomized test, 100 seeds, three builds | Stock build | 21:29 to 22:40 | **400 runs, 600,329 transactions, 0 differences**; 0 error lines | 400 runs, 600,355 transactions, 0 differences; 0 error lines (section 7.6) |
| Randomized test through consensus, amendment enabled; 5 validators, 2 hours | Test variant | 22:41 to 00:42 | **26,106 transactions, 0 differences**; 0 error lines | 27,232 transactions, 0 differences; 1 error line, from a disk stall (section 7.7) |
| Randomized test through consensus, amendment not enabled; 6 validators on three builds, 45 minutes | Stock build | 00:42 to 01:29 | **9,196 transactions, 0 differences**; 0 error lines | 9,334 transactions, 0 differences; 0 error lines (section 7.7) |
| 35 validators, 4-hour majority period | Test variant | 01:30 to 06:24 | **38 of 38 cases**, 184 checks; 0 error lines | 38 of 38 cases, 184 checks; 6 error lines, from a disk stall (section 7.9) |

**Builds.** The two servers of `52a8b31` are the files that ran the unit tests of section 7.17, taken from their build trees. Each run printed the SHA-256 of every server it used, and the values equal those in the table of section 7.17: `6aad68f3…7947c` for the stock build and `b4bccc8a…4d4c6` for the test variant. So the unit tests, the network tests and the randomized tests of the final code ran on the same two binaries. The base build (`14b4d15a…222b6`) and release 3.4.1 (`45764238…6a0f4`) are the files used in sections 7.4 to 7.7; `build/README.md` lists all four hashes in full. The driver that started each test is `private-network/run_stage_52a8b31.sh`, and what it printed, the hashes included, is `private-network/logs-new-tests/network-runs-52a8b31-stages.log`.

**The same checks as before.** For the three scenario tests, the result files of `52a8b31` and `dd183c5` were compared. They hold the same cases in the same order, and every check has the same name and the same expected value. The exceptions are values the test reads from the network while it runs (ledger hashes and XRP totals that a restarted server must share with validator 1, and the activation time an old server announces) and the supply at the final audit, which depends on how many transaction fees were paid. Every check gave its expected value.

**Listed-wallet, token and Batch scenarios.** The 58 cases of section 7.5, on five validators with assertions enabled and the main network's amendments. In the finish attempted ledger after ledger, 393 attempts were made from ledger 522. This time an attempt fell in each of the ledgers 1023, 1024, 1025 and 1026: the first three were refused, the one in the activation ledger 1025 among them, and the one in 1026 burned the escrow. All five validators agreed on audit ledger 1307 (hash `87C082AB9771565E062C32F81CB7D8D403E4F485B1F319F40ECF227C8154380B`), and no escrow owned by a listed wallet remained. Supply: 68,897,934,444.960309 XRP. Every check of destroyed XRP has the same expected value as in section 7.5 and was met to the drop. The supply is 340 drops lower than in that run. The difference is transaction fees: the scripts repeat some transactions while they wait (the finish attempted ledger after ledger, for one), a different number of times in each run. Results are in `TEST-REPORT-appendix-listed-wallets-52a8b31.md`.

**Mixed network with release 3.4.1.** Validators 1 to 8 on the stock build of `52a8b31`, validators 9 and 10 on release 3.4.1, server 11 on the base build; 15-minute majority period. The outcome at every stage is that of section 7.4:

- **Before the vote and during the majority:** all eleven servers, on three builds, returned the same ledger hash, state hash and XRP total (checked at ledgers 268 and 518).
- **Vote:** 8 of 10 was not a majority. With validator 9 upgraded from 3.4.1 and voting yes, 9 of 10 gave the majority at ledger 513.
- **Majority to activation:** validator 10 and server 11 warned that an unsupported amendment had a majority and announced the activation time, the majority time plus 15 minutes.
- **Activation, ledger 1025:** both reported themselves amendment blocked and refused a transaction with `amendmentBlocked`. The other nine validators carried on, and all 16 post-activation cases and the 4 Batch cases passed.
- **Upgrades after activation:** validator 10, with its databases, and server 11, with empty ones, both came back onto the network's ledger.

The finish attempted ledger after ledger made 380 attempts from ledger 520. The last refused one was in the activation ledger, 1025, and the one in ledger 1026 burned the escrow.

While they were blocked, the two old servers again logged a mismatch for exactly 15 ledgers, the same 15 on release 3.4.1 and on the base build: the first burn (ledger 1026), the ten post-activation burns, the refused cancel of an expired listed escrow, and three Batch transactions with burns. In the 18 other ledgers that held test transactions in that time they logged none. Those 18 include two refused cancels of listed escrows that an old server refuses as well, because the escrow has no cancel time or has not reached it.

All eleven servers agreed on audit ledger 1152 (hash `06774940E6003EA21649B2D0F38CC9C9A2598281AAE3042DFCF6EB0645F5205D`). Supply: 68,899,934,999.968059 XRP; it is 910 drops higher than the figure of section 7.4, for the reason given above. Servers 1 to 9 have no error line in their logs. Servers 10 and 11 have 83 and 95, 178 together (175 in section 7.4): their messages about the unsupported amendment and their reports of those 15 mismatches. Results are in `TEST-REPORT-appendix-mixed-release-52a8b31.md`.

**Randomized test, three builds.** The test of section 7.6: 100 seeds, about 1,500 transactions per run, four runs per seed.

| | |
|---|---|
| Runs | 400 (100 seeds, four runs each) |
| Transactions | 600,329, in 285,025 ledgers |
| Results that differ from the model | **0** |
| Supply or ledger-state differences from the model | **0** |
| Amendment enabled (stock build of `52a8b31`) | 100 runs; 150,095 transactions; 2,331,832.431670 XRP burned, each drop accounted for |
| Amendment not enabled, three builds | 300 runs; 450,234 transactions; 0 XRP burned |
| Stock build of `52a8b31` against the base build and against release 3.4.1, amendment not enabled | 100 seeds: identical results for all 150,078 transactions and identical final ledgers on all three builds, for every seed |
| Server logs of the 400 runs | 0 invariant failures, 0 fatal messages, 0 errors |

The seeds are those of section 7.6, but the transactions are not the same ones, and the totals differ a little. A seed fixes the random choices, but the starting ledger is built around the time of the run (`random_test.py` takes the current time as the ledger's close time), so the same seed does not replay the same transactions on another day. The runs are therefore a second sample of about 600,000 random transactions, not a replay of the first.

In one run (seed 87, amendment enabled) the generator produced the same malformed transaction twice. The server answered the second copy from its cache with `temBAD_SIGNATURE`, as section 6.8 describes and as the model has expected since then. It is counted here because section 6.8 says that no such repeat had occurred in a recorded run. Results per run are in `TEST-REPORT-appendix-randomized-52a8b31.md`.

**Randomized test through consensus.** The two runs of section 7.7, with the same seeds and durations.

| | Amendment enabled | Amendment not enabled, three builds |
|---|---|---|
| Validators | 5, all on the test variant of `52a8b31` (assertions enabled) | 6: two on the stock build of `52a8b31`, two on the base build, two on release 3.4.1 |
| Starting ledger | Random ledger of seed 501: 260 escrows, 154 owned by listed wallets; `EscrowBurn` enabled from the start | Random ledger of seed 502: 260 escrows, 160 owned by listed wallets; `EscrowBurn` not enabled |
| Duration | 2 hours (22:42 to 00:42 UTC) | 45 minutes (00:44 to 01:29 UTC) |
| Transactions | 26,106, in 1,871 groups; last ledger 2,563 | 9,196, in 654 groups; last ledger 1,058 |
| Results that differ from the model | **0** | **0** |
| Supply or ledger-state differences from the model | **0** | **0** |
| XRP burned | 30,741.894575, each drop accounted for | 0 |
| Validators at the end | 5 of 5 proposing, on the same ledger with the same hash | 6 of 6 proposing, on the same ledger with the same hash, on all three builds |
| Server logs | 0 invariant failures, 0 fatal messages, 0 error lines; no assertion fired | 0 invariant failures, 0 fatal messages, 0 error lines |

In the enabled run 1,618 finishes succeeded, 7,913 finishes were refused with `tecNO_PERMISSION` and 3,317 cancels were refused with `tecNO_PERMISSION`. Together the two runs sent 35,302 transactions through consensus. Results are in `private-network/results-random-network-enabled-commit-52a8b31.json` and `results-random-network-builds-commit-52a8b31.json`.

**35 validators, 4-hour majority period.** The test of sections 5 and 7.9, a fourth time, from a new ledger on the test variant of `52a8b31`.

| | Final commit, `dd183c5` (section 7.9) | Tip, `52a8b31` |
|---|---|---|
| Cases passed | 38 of 38 | 38 of 38 |
| Invariant failures, fatal messages | 0, 0 | 0, 0 |
| Error lines in the 35 server logs | 6, at one moment | **0** |
| 28 of 35 voting yes | No majority | No majority |
| 29 of 35 voting yes | Got majority (ledger 513) | Got majority (ledger 513) |
| Vote withdrawn | Lost majority (ledger 769) | Lost majority (ledger 769) |
| 33 of 35 voting yes | Got majority (ledger 1025) | Got majority (ledger 1025) |
| Enabled | Ledger 5889, 4 hours 5 minutes later | Ledger 5889, 4 hours 4 minutes 30 seconds later |
| Burned | 31,100,044,000.000001 XRP | 31,100,044,000.000001 XRP |
| Transaction fees destroyed | 0.060310 XRP | 0.060310 XRP |
| Supply at the audit | 68,899,955,999.939689 XRP | 68,899,955,999.939689 XRP |

All 184 checks of the 38 cases gave the expected value. The amendment got its majority at 02:13:00 UTC and was enabled at 06:17:30 UTC. All 35 validators agreed on the audit ledger (6009, hash `994FDBFEC57F7709C37C6EF2F51D4D0AF07F7FF8E77D3AA0CDAAD2DFA3B49E02`); the supply in its header equalled the sum of every account balance and every remaining escrow, and no escrow owned by a listed wallet remained. The supply is the same to the drop as in the run on `dd183c5`. Validators that were stopped and started again, with and without their databases, before activation and after the burns, came back onto the network's ledger.

The 35 logs hold 827,523 lines, 3,457 of them warnings, and no error line. No server reported a stall. Fourteen warning lines say that a validator's view of consensus had changed, after which it switched to the network's ledger; the earlier runs show the same at start-up and after each restart the test makes. During this run no other work of the test's own ran on the machine (no build, no file queries, no report writing), which was the likely cause of the disk stall in section 7.9. Per-transaction results are in `TEST-REPORT-appendix-35-validators-52a8b31.md`; the run's own log, the line counts and the kinds of warning are in `private-network/logs-35-validators-52a8b31/`.

**What went wrong in these runs.** Nothing stopped, failed or had to be repeated. So that every error line is accounted for: the 178 error lines of the mixed network are in the logs of the two servers that had not been upgraded, and are their expected messages (above). No other server log of any of the five tests has an error line.

**What these runs add, and what they do not.** They show the final server code, the binaries that passed the unit tests, doing on a network what `dd183c5` did: the vote, the activation, 98 burns of copies of the real escrows, the scenarios, and agreement with the base build and with release 3.4.1 while the amendment is not enabled. They also show that the condition added to the supply invariant in `52a8b31` rejects nothing it should accept: the invariant ran on every one of the transactions above, thousands of burns and thousands of refused finishes among them, and did not fail once. They do not show that the condition catches what it is meant to catch, because no transaction the server can produce reaches it with a burn target removed by a failed finish (section 7.17); that is shown by the unit tests only. The same holds for the check for an expired credential (section 7.15): the network scenarios name a credential that was not accepted, not one that expired. The sanitizer runs, the coverage measurement and the CI rehearsals were not repeated on `52a8b31`, because they need GitHub's build machines or a second instrumented build.

### 7.19 The release candidate: the code on upstream `3.5.0-rc1`, and the local tests repeated on it

Everything above tested code built on the upstream development branch, `develop` at `4d9c957`. A server that validator operators are asked to run has to be built on an upstream release instead, so that it differs from the release only by the amendment. On 2026-11-25 the newest upstream release was 3.4.1, and the next one existed as a release candidate: tag `3.5.0-rc1`, commit `360843351`, the tip of `release/3.5.x`. There was no final 3.5.0. The amendment's code depends on escrow and invariant code that 3.4.1 does not have in this form, so it was moved onto `3.5.0-rc1`. When upstream publishes the final 3.5.0, the same steps have to be done again on that tag.

**In short.** The code moved without a change to its logic. One include line had to be added before it compiled. All unit tests passed on three builds, and all six network and randomized tests passed, one of them new. One 35-validator attempt was cut off when the computer went to sleep and was run again. `clang-tidy`, run afterwards, found one thing in the amendment's files: the added include line lacked the comment that marks it as needed. A follow-up commit, `3f1d326`, adds that comment and changes nothing in the compiled code. The sanitizer runs, the coverage measurement and the CI rehearsals were repeated on this base on 2026-12-01 and are reported in section 7.20.

#### The code

The new branch is `feat/escrow-burn-3.5.0-rc1`. The servers of this section were built from its twelfth commit on top of the tag, `6fc9450`. A thirteenth, `3f1d326`, was added on 2026-11-28 and changes one comment (see "Static analysis" below); it is the branch's tip. The branch `feat/escrow-burn` is unchanged and still ends at `52a8b31`.

- **Eleven commits replayed.** The eleven commits of `feat/escrow-burn` were applied to the tag in order (`git rebase --onto 3.5.0-rc1 4d9c957`). Two files conflicted, neither in the amendment's logic. In `features.macro` the lists of amendments differ between the two bases; the `EscrowBurn` line is again the first of the list. In `API-CHANGELOG.md` the entry now sits in the section for 3.5.0.
- **One commit added, `6fc9450`.** `BurnedEscrowAccounts.cpp` reads the escrow's owner field, which needs the header `STAccount.h`. On `develop` that header arrives through `STObject.h`; on `3.5.0-rc1` it does not, and the file did not compile (see "What went wrong" below). The commit adds `#include <xrpl/protocol/STAccount.h>` and nothing else.
- **Compared with `52a8b31`.** Of the twelve files the change touches, nine are byte for byte the files of `52a8b31`: the two escrow transactors, the invariant and its header, the account list's header, and the test files. Three differ: `features.macro` and `API-CHANGELOG.md` for the reasons above, and `BurnedEscrowAccounts.cpp` by the one include line. Before the change, `EscrowFinish.cpp`, `EscrowCancel.cpp`, `InvariantCheck.cpp` and `InvariantCheck.h` are the same files in `3.5.0-rc1` and in `4d9c957`.
- **Size.** 12 files, 2,196 lines added and 59 removed against the tag. The whole change is `CODE-CHANGE-3.5.0-rc1-6fc9450.diff` (2,440 lines); without the tests, `CODE-CHANGE-3.5.0-rc1-6fc9450-without-tests.diff` (528 lines). At `3f1d326` the counts are the same; the files are `CODE-CHANGE-3.5.0-rc1-3f1d326.diff` and `CODE-CHANGE-3.5.0-rc1-3f1d326-without-tests.diff`, which differ from the two above in that one line.
- **Format and style.** `clang-format` and the project's style scripts for includes, `#pragma once`, comment style and test names, run on the ten changed C++ files as they are at `6fc9450`, change nothing and report nothing. The `clang-format` used was 23.1.3; this release pins 23.1.2. `clang-tidy` was run on 2026-11-28; see "Static analysis" below.

What differs between the two bases matters for reading the results. `3.5.0-rc1` has 264 unit-test suites where `4d9c957` has 258, and it still carries as ordinary amendments several that `develop` has retired. It also logs one warning far more often (see "Warnings" below).

#### The builds

Three servers were built on 2026-11-25 with `build/wsl_release35.sh`, each from an empty folder filled from a `git archive` of the commit, with the dependency packages this release's own lock file names. The version each reports was set at configure time, so that the patched server cannot be taken for an upstream release.

| Server | Version it reports | Used for | SHA-256 |
|---|---|---|---|
| Upstream `3.5.0-rc1`, no amendment, with the unit tests compiled in | `3.5.0-rc1` | Unit tests, as the control | `13e649724a3eba44dbbfdd27114d07ec54f095852c6dce14458a9991cf717eb6` |
| The same file after `strip` | `3.5.0-rc1` | Network and randomized tests, as the server without the amendment | `d56d3ecacf559f0bbbf62bc32a1b3c39574ff55abb49a1d0a074bec3c19d15cf` |
| Stock build of `6fc9450`, with the unit tests compiled in | `3.5.0-rc1+escrowburn.6fc9450` | Unit tests; both mixed networks; randomized tests | `3dea28ca5057c90f7954c7165289c8c0b5bd140ab060bb3d19d1404f51e7077e` |
| Test variant of `6fc9450` (assertions on, smaller memory blocks; section 3) | `3.5.0-rc1+escrowburn.6fc9450` | Unit tests; listed-wallet scenarios; randomized test through consensus with the amendment enabled; 35 validators | `153a85ac6b3ad865bbe50874e3273c956d8aa5d275497acad2deddc7cfc12a44` |
| Release 3.4.1 | `3.4.1` | Network and randomized tests, as before | `4576423849d0d4e94c9a8dc7e47d4597b40c8643b8d8df9e8ec974d99896a0f4` |

The stock build was made in the build tree of the unpatched server, after that server's unit tests: the twelve changed files were copied in, and the script went on only when the tree's source equalled the branch tip in every file. So the stock build and the unpatched build share every object file the change does not touch. The first file of the table no longer exists in that tree; its stripped copy does. The test variant was built in its own tree, from the branch tip plus `build/test-variant.patch`, which changes one file. As in section 7.18, each network run printed the SHA-256 of the servers it used, and the values equal those of this table (`private-network/logs-new-tests/network-runs-350rc1-6fc9450-stages.log`).

#### Unit tests

| Build | All `xrpld` suites | Separate `xrpl_tests` |
|---|---|---|
| Upstream `3.5.0-rc1`, without the amendment | 264 suites, 5,421 cases, 1,341,064 checks, **0 failures** | 1,280 passed, 1 skipped |
| Stock build of `6fc9450` | 265 suites, 5,483 cases, 1,343,484 checks, **0 failures** | 1,283 passed, 1 skipped |
| Test variant of `6fc9450` | 265 suites, 5,483 cases, 1,343,481 checks, **0 failures** | 1,283 passed, 1 skipped |

The patched builds have one suite more, `xrpl.app.EscrowBurn` with its 62 cases, and three separate tests more, those of `BurnedEscrowAccounts`. Every other count is the control's, so no upstream test changed its result with the amendment compiled in. The skipped test is upstream's `SHAMapSyncTest.invalid_state_survives_concurrent_set_immutable` on all three builds. Each run was the first attempt. Logs: `private-network/logs-new-tests/unit-tests-350rc1-6fc9450-*.log`.

#### Network and randomized tests

The five tests of section 7.18 were run with the same scripts and settings, and one test was added. The driver is `private-network/run_stage_350rc1.sh`.

| Test | Build of `6fc9450` | Time (UTC) | Result on `3.5.0-rc1` | Result on `52a8b31` (section 7.18) |
|---|---|---|---|---|
| Listed-wallet, token and Batch scenarios; 5 validators | Test variant | 25 Nov, 16:19 to 17:16 | **58 of 58 cases**, 407 checks; 0 error lines | 58 of 58 cases, 407 checks; 0 error lines |
| Mixed network with release 3.4.1; 10 validators and one other server | Stock build | 25 Nov, 17:16 to 18:05 | **46 of 46 cases**, 231 checks; 1 error line on the eight servers that had the amendment from the start, at start-up | 46 of 46 cases, 231 checks; 0 error lines on the nine servers with the amendment |
| **New:** mixed network of patched and unpatched `3.5.0-rc1`; 10 validators and one other server | Stock build | 25 Nov, 18:06 to 18:55 | **46 of 46 cases**, 231 checks; 0 error lines on the nine servers with the amendment | not run |
| Randomized test, 100 seeds, three builds | Stock build | 25 Nov, 18:55 to 20:08 | **400 runs, 600,341 transactions, 0 differences**; 0 error lines | 400 runs, 600,329 transactions, 0 differences; 0 error lines |
| Randomized test through consensus, amendment enabled; 5 validators, 2 hours | Test variant | 25 Nov, 20:08 to 22:09 | **26,960 transactions, 0 differences**; 0 error lines | 26,106 transactions, 0 differences; 0 error lines |
| Randomized test through consensus, amendment not enabled; 6 validators on three builds, 45 minutes | Stock build | 25 Nov, 22:10 to 22:57 | **9,530 transactions, 0 differences**; 0 error lines on the four `3.5.0-rc1` servers | 9,196 transactions, 0 differences; 0 error lines |
| 35 validators, 4-hour majority period | Test variant | 27 Nov, 15:35 to 20:29 (second attempt) | **38 of 38 cases**, 184 checks; 20 error lines, at one moment | 38 of 38 cases, 184 checks; 0 error lines |

No log of any server in any of these runs has a fatal message or an invariant failure, and no assertion fired on the test variant.

**The same checks as before.** For the four scenario tests the result files were compared with those of `52a8b31` (the new mixed network with the mixed network of section 7.18). They hold the same cases in the same order, and every check has the same name once the ledger numbers in the names are set aside. The expected values are the same except those the test reads from the network while it runs (ledger hashes, XRP totals that a restarted server must share with validator 1, the activation time an old server announces) and the supply at the final audit, which depends on the fees paid. Every check gave its expected value.

**Listed-wallet, token and Batch scenarios.** The 58 cases of section 7.5 on five validators with assertions enabled. The majority came at ledger 513 and activation at ledger 1025. The finish attempted ledger after ledger made 347 attempts from ledger 520; the attempts in ledgers 1022, 1023 and 1025 were refused, the one in the activation ledger among them, and the one in 1026 burned the escrow. All five validators agreed on audit ledger 1310 (hash `CBCAE458D9B3B441AB581309241661CF8285967D4D90B17BDB04F177499BC1F4`), and no escrow owned by a listed wallet remained. Supply: 68,897,934,444.960779 XRP, 470 drops higher than in section 7.18, which is transaction fees (the scripts repeat some transactions while they wait, a different number of times in each run). Results: `TEST-REPORT-appendix-listed-wallets-350rc1-6fc9450.md`.

**Mixed network with release 3.4.1.** Validators 1 to 8 on the stock build of `6fc9450`, validators 9 and 10 on release 3.4.1, server 11 on unpatched `3.5.0-rc1`; 15-minute majority period. The outcome at every stage is that of sections 7.4 and 7.18:

- **Before the vote and during the majority:** all eleven servers, on three builds, returned the same ledger hash, state hash and XRP total (checked at ledgers 256 and 521).
- **Vote:** 8 of 10 was not a majority. With validator 9 upgraded from 3.4.1 and voting yes, 9 of 10 gave the majority at ledger 513.
- **Majority to activation:** validator 10 and server 11 warned that an unsupported amendment had a majority and announced the activation time.
- **Activation, ledger 1025:** both reported themselves amendment blocked and refused a transaction with `amendmentBlocked`. The other nine validators carried on, and the post-activation cases and the Batch cases passed.
- **Upgrades after activation:** validator 10, with its databases, and server 11, with empty ones, both came back onto the network's ledger.

The finish attempted ledger after ledger made 423 attempts from ledger 524; the last refused one was in the activation ledger, 1025, and the one in ledger 1026 burned the escrow. While blocked, the two old servers logged a mismatch for exactly 15 ledgers, the same 15 on release 3.4.1 and on unpatched `3.5.0-rc1`. All eleven servers agreed on audit ledger 1152 (hash `404F498613B623451FA19A4328D80797EA388B06C6F2A55037EFD779AB49FA5B`). Supply: 68,899,934,999.967619 XRP. Results: `TEST-REPORT-appendix-mixed-release-350rc1-6fc9450.md`.

**New: mixed network of patched and unpatched `3.5.0-rc1`.** Section 7.4 put a released version next to the amendment's build, and the two differed in more than the amendment. This run exchanges the old builds, so that the validators that do not know the amendment run the very release the amendment is built on: validators 1 to 8 on the stock build of `6fc9450`, validators 9 and 10 on unpatched `3.5.0-rc1`, server 11 on release 3.4.1. It is the situation the proposal expects on the main network, where some operators run the release with the amendment and others the same release without it.

- **Before the vote and during the majority:** all eleven servers returned the same ledger hash, state hash and XRP total (checked at ledgers 259 and 521). With the amendment not enabled, the patched and the unpatched `3.5.0-rc1` built the same ledgers.
- **Vote:** 8 of 10 was not a majority. With validator 9 upgraded from unpatched `3.5.0-rc1` and voting yes, 9 of 10 gave the majority at ledger 513.
- **Majority to activation:** validator 10 (unpatched `3.5.0-rc1`) and server 11 (3.4.1) warned that an unsupported amendment had a majority and announced the same activation time.
- **Activation, ledger 1025:** both reported themselves amendment blocked. The other nine validators carried on; all post-activation cases and the Batch cases passed.
- **Upgrades after activation:** both came back onto the network's ledger.

The finish attempted ledger after ledger made 393 attempts from ledger 523; the one in the activation ledger was refused and the one in ledger 1026 burned the escrow. The two old servers logged a mismatch for the same 15 ledgers as each other. All eleven servers agreed on audit ledger 1142 (hash `EB2F3623B58F7D70E005DA8FE3BD259655C8D0AF2E9780E8F904C949E4CC41A3`). Supply: 68,899,934,999.967969 XRP. Servers 1 to 9 have no error line. Results: `TEST-REPORT-appendix-mixed-same-release-350rc1-6fc9450.md`.

**Randomized test, three builds.** The test of section 7.6: 100 seeds, about 1,500 transactions per run, four runs per seed.

| | |
|---|---|
| Runs | 400 (100 seeds, four runs each) |
| Transactions | 600,341, in 285,154 ledgers |
| Results that differ from the model | **0** |
| Supply or ledger-state differences from the model | **0** |
| Amendment enabled (stock build of `6fc9450`) | 100 runs; 150,089 transactions; 2,331,362.519306 XRP burned, each drop accounted for |
| Amendment not enabled, three builds | 300 runs; 450,252 transactions; 0 XRP burned |
| Stock build of `6fc9450` against unpatched `3.5.0-rc1` and against release 3.4.1, amendment not enabled | 100 seeds: identical results for all 150,084 transactions and identical final ledgers on all three builds, for every seed |
| Server logs of the 400 runs | 0 invariant failures, 0 fatal messages, 0 errors |

The comparison that was against the base build `4d9c957` in sections 7.6 and 7.18 is here against unpatched `3.5.0-rc1`: the same release with and without the amendment's code gives the same result for every one of 150,084 transactions while the amendment is not enabled. As in section 7.18, the runs are a new sample of random transactions and not a replay, and in one run (seed 87, amendment enabled) the generator produced the same malformed transaction twice, which the server answered from its cache as the model expects (section 6.8). Results per run: `TEST-REPORT-appendix-randomized-350rc1-6fc9450.md`.

**Randomized test through consensus.** The two runs of section 7.7, with the same seeds and durations.

| | Amendment enabled | Amendment not enabled, three builds |
|---|---|---|
| Validators | 5, all on the test variant of `6fc9450` (assertions enabled) | 6: two on the stock build of `6fc9450`, two on unpatched `3.5.0-rc1`, two on release 3.4.1 |
| Starting ledger | Random ledger of seed 501: 260 escrows, 154 owned by listed wallets; `EscrowBurn` enabled from the start | Random ledger of seed 502: 260 escrows, 160 owned by listed wallets; `EscrowBurn` not enabled |
| Duration | 2 hours (20:09 to 22:09 UTC) | 45 minutes (22:12 to 22:57 UTC) |
| Transactions | 26,960, in 1,923 groups; last ledger 2,556 | 9,530, in 678 groups; last ledger 1,070 |
| Results that differ from the model | **0** | **0** |
| Supply or ledger-state differences from the model | **0** | **0** |
| XRP burned | 30,751.273847, each drop accounted for | 0 |
| Validators at the end | 5 of 5 proposing, on the same ledger with the same hash | 6 of 6 proposing, on the same ledger with the same hash, on all three builds |
| Server logs | 0 invariant failures, 0 fatal messages, 0 error lines; no assertion fired | 0 invariant failures, 0 fatal messages; 0 error lines on the four `3.5.0-rc1` servers, 1 on each 3.4.1 server |

In the enabled run 1,634 finishes succeeded, 8,347 finishes were refused with `tecNO_PERMISSION` and 3,428 cancels were refused with `tecNO_PERMISSION`. Together the two runs sent 36,490 transactions through consensus. The one error line on each 3.4.1 validator says that most of the validators it trusts run a newer version, which is true. Results: `private-network/results-random-network-enabled-350rc1-6fc9450.json` and `results-random-network-builds-350rc1-6fc9450.json`.

**35 validators, 4-hour majority period.** The test of sections 5, 7.9 and 7.18, from a new ledger on the test variant of `6fc9450`. The table is of the second attempt; the first is described under "What went wrong".

| | Tip of `develop`-based code, `52a8b31` (section 7.18) | Release candidate, `6fc9450` |
|---|---|---|
| Cases passed | 38 of 38 | 38 of 38 |
| Invariant failures, fatal messages | 0, 0 | 0, 0 |
| Error lines in the 35 server logs | 0 | 20, at one moment |
| 28 of 35 voting yes | No majority | No majority |
| 29 of 35 voting yes | Got majority (ledger 513) | Got majority (ledger 513) |
| Vote withdrawn | Lost majority (ledger 769) | Lost majority (ledger 769) |
| 33 of 35 voting yes | Got majority (ledger 1025) | Got majority (ledger 1025) |
| Enabled | Ledger 5889, 4 hours 4 minutes 30 seconds later | Ledger 5889, 4 hours 4 minutes 31 seconds later |
| Burned | 31,100,044,000.000001 XRP | 31,100,044,000.000001 XRP |
| Transaction fees destroyed | 0.060310 XRP | 0.060320 XRP |
| Supply at the audit | 68,899,955,999.939689 XRP | 68,899,955,999.939679 XRP |

All 184 checks of the 38 cases gave the expected value. The amendment got its majority at 16:18:11 UTC and was enabled at 20:22:42 UTC. All 35 validators agreed on the audit ledger (6006, hash `3A8684F6AFB72B795D30692B7DAF8A669D9A7832F325F28F87DA5CB8FA88BFAC`); the supply in its header equalled the sum of every account balance and every remaining escrow, and no escrow owned by a listed wallet remained. The amount burned is the same to the drop as on `52a8b31`; the supply is 10 drops lower because 10 drops more were paid in fees. Validators that were stopped and started again, with and without their databases, before activation and after the burns, came back onto the network's ledger. Per-transaction results: `TEST-REPORT-appendix-35-validators-350rc1-6fc9450.md`.

#### Warnings

The 35 logs of the finished run hold 2,665,819 lines, 1,841,786 of them warnings. That is far more than on `52a8b31` (827,523 lines, 3,457 warnings), and one message accounts for it: `Validations:WRN Need validated ledger for preferred ledger analysis`, 1,837,745 times. It comes from upstream code the amendment does not touch, and the servers without the amendment write it too. In the randomized run on three builds, where no server was exchanged, the two patched validators wrote it 843 and 898 times, the two on unpatched `3.5.0-rc1` 699 and 1,038 times, and the two on release 3.4.1 1,240 and 1,033 times. In every other network of this round it is between 92% and 96% of all warnings. The remaining 4,041 warnings of the 35-validator run are of the kinds seen in section 7.18, together with 529 reports of a job that took long. The kinds and their counts are in `private-network/logs-35-validators-350rc1-6fc9450/warning-kinds.txt`.

#### Static analysis, and the follow-up commit `3f1d326`

`clang-tidy` was run on 2026-11-28, after the tests above, with `build/wsl_release35.sh tidy`. It checks the seven translation units the amendment changes or adds, with this release's own `.clang-tidy`, in which every warning is an error, and with the compile commands of the stock build. The three changed headers are checked through the files that include them. The version was 23.1.4, as in the earlier sections; which version the project's own CI used for this release was not determined.

| Commit | Diagnostics in the amendment's files | Diagnostics in upstream files the amendment does not change |
|---|---|---|
| `6fc9450`, the commit the servers were built from | 1 | 3, all for the same line of one header |
| `3f1d326`, the follow-up commit | 0 | 3, the same |

- **The one finding in the amendment's files.** `BurnedEscrowAccounts.cpp`, line 7: "included header STAccount.h is not used directly". That is the line commit `6fc9450` added. The file needs the header: it reads the escrow's owner field and does not compile without it. But it names nothing the header declares, and the check looks for names. Upstream's own files have the same situation and mark the line with the comment `// IWYU pragma: keep` (`Batch.cpp`, `NFTokenCreateOffer.cpp`, `PermissionedDomainInvariant.cpp` and `FeeVoteImpl.cpp` at the tag). The amendment's line lacked that comment. **This was a fault in the amendment's source.** It is one of style: it changes nothing a server does.
- **The finding that is not the amendment's.** `include/xrpl/tx/ApplyContext.h`, line 147: "unchecked access to optional value", reported once for each of `EscrowFinish.cpp`, `EscrowCancel.cpp` and `EscrowBurn_test.cpp`, which include that header. The amendment does not change the header: the file checked is, byte for byte, the file of tag `3.5.0-rc1`. The same diagnostic is reported for upstream's own `EscrowCreate.cpp`, a file the amendment does not touch, which was checked for comparison. The line reads an optional value straight after an assertion that it holds one, and the tool does not count the assertion as a check. On `develop` at `4d9c957` that function no longer reads an optional, and the runs of the earlier sections reported nothing there. Because every warning is an error, `clang-tidy` ends with an error for these three files on both commits. The stage accepts a diagnostic outside the amendment's files only if the file it is in is identical to the tag's.

**The follow-up commit.** `3f1d326` adds the comment to that one line and changes nothing else:

```diff
-#include <xrpl/protocol/STAccount.h>
+#include <xrpl/protocol/STAccount.h>  // IWYU pragma: keep
```

- **Compiled code.** The file was compiled before and after the commit with the exact compile command of each build tree (`build/wsl_compare_object.sh`). The two object files are identical, byte for byte, for the stock build (1,286,752 bytes, SHA-256 `ed8cfa9548b1c158f4ea92f303b02b9051194f33d71faab9f3a81f373ded0586`) and for the test variant (1,291,008 bytes, SHA-256 `c2fc8f02369f86566a5354e5c1459db1cfca168b80482de3a9025e7061c1a1f1`).
- **Format.** `clang-format` 23.1.3 and the project's include-style script change nothing in the new file.
- **No server was built from it.** The two build trees still hold `6fc9450`, and the two servers are the tested files, with the checksums of the table under "The builds". Every test result in this section is a result for servers built from `6fc9450`. A server built from `3f1d326` would be linked from the same object code and would differ in the version string it is given.

The output of the runs and of the comparison is in `private-network/logs-new-tests/`: `clang-tidy-350rc1-6fc9450.log`, `clang-tidy-350rc1-3f1d326.log`, `compare-object-350rc1-3f1d326.log`, and `clang-tidy-350rc1-6fc9450-first-run.log` (item 8 below).

**The CI rehearsal workflows were set up for this base, and not run.** The two workflows in `.github/workflows/` now default to commit `3f1d326`. Three things in them follow the tested commit: the container image, the version of the project's `prepare-runner` action, and the branch name given to CMake. The project's matrix script, run at the release-based commit, names the image `nix-ubuntu:sha-3d526d4`, which exists in the registry, and gives the same two default jobs with the same CMake arguments as on `develop`, and eight sanitizer configurations (`private-network/logs-new-tests/ci-rehearsal-matrix-and-image-350rc1.txt`). Between the two bases the matrix script is unchanged and its configuration file differs in image tags only, and the project's `reusable-build-test-config.yml`, whose steps the workflows copy, differs in the version of that action only. Neither workflow could be run on this base in November: the account's included GitHub Actions minutes were used up. Both were run on 2026-12-01 (section 7.20).

#### What went wrong, and the cause of each

1. **The build chain stopped at a check of the build script (25 Nov, 13:16 UTC).** Before it compiles the stock build, `build/wsl_release35.sh` compares the build tree's source with the branch tip and goes on only if nothing differs. It found one difference: `CMakeUserPresets.json`, a file the dependency tool writes into the source folder. The file is not source. The cause was the script's check, which now leaves that file out. Nothing had been compiled; the chain was started again a minute later.
2. **The patched code did not compile on `3.5.0-rc1` (25 Nov, 13:18 UTC).** The compiler refused `BurnedEscrowAccounts.cpp`: `no match for 'operator[]' (operand types are 'const xrpl::SLE' and 'const xrpl::SF_ACCOUNT')`, with `invalid use of incomplete type 'class xrpl::STAccount'`. **This one was a fault in the amendment's source:** the file used a type without including its header and compiled on `develop` only because another header there includes it. It is a fault of the kind a compiler finds, and it never reached a server: nothing was built from the faulty source. The seven source files the change adds or edits were then compiled alone with the include added, without error (`private-network/logs-new-tests/builds-350rc1-6fc9450-compile-check-after-include-fix.log`), and the fix became commit `6fc9450`. The compiler's own output of the failed attempt was overwritten by the next build; the two messages above are quoted from the record of the session.
3. **A helper of the previous round was still running (found 25 Nov).** The traffic generator of the 35-validator run on `52a8b31` (section 7.18) had not ended with that run. It had been started through a shell function, so the run script's `kill` at the end stopped the shell around it and not the Python process. It could reach no server, wrote 3,903 "Connection refused" lines into its own log, and affected no result: the run it belonged to had finished and passed, and it sent nothing to any later network. The cause was the test scripts. It was stopped, and `run_35.sh`, `run_all.sh`, `run_listed.sh` and `run_mixed.sh` now start their helpers directly, so that the `kill` reaches them. No helper was left behind by the runs of this section.
4. **The first 35-validator attempt was cut off by the computer's sleep (26 Nov, 02:59 UTC).** It started on 25 Nov at 22:57 UTC and passed every case up to the 4-hour wait: the vote counts, the lost and regained majority, and the two validators taken offline. The majority had been held for 3 hours 18 minutes, since 23:40:41 UTC, and the network was at ledger 4,973 when Windows put the computer to sleep, about 46 minutes before the amendment would have been enabled. Its event log records a power-off request from the desktop shell at 02:58:42 UTC and "The system is entering sleep" at 02:59:20; the last line of validator 1's log is from 02:59:26. The virtual machine the servers ran in did not survive. Up to that moment the 35 logs hold 2,125,078 lines with no error line, no fatal message and no invariant failure. The cause was the computer, not the code. The attempt left no result file; its run log is `private-network/logs-35-validators-350rc1-6fc9450/run-stopped-by-sleep.log`, and the facts above are in `stopped-run-facts.txt` in the same folder. The test was run again from a new ledger on 27 Nov, with a request to Windows not to sleep while it ran.
5. **20 error lines in the second 35-validator run, at one moment (27 Nov, 15:55:58 UTC).** Four validators, 14, 18, 20 and 21, each logged the same five lines: the ledger they had built at sequence 583 differed from the one the network validated. All four then moved to the network's ledger within the same second and stayed with it. Three things show what happened:
   - **The ledger was empty, and the two versions differ in one header flag.** The lines say "MISMATCH with same consensus transaction set" and "same 0 transactions", and they print both ledger headers. The two have the same parent, the same state hash, the same XRP total, the same close time and no transactions. They differ in `close_flags`: 0 in the ledger the four validators built, 1 in the ledger the network validated. That flag records whether the validators agreed on the close time. So the four had counted the close time as agreed and the rest of the network had not. No transaction was applied in either version, so no transactor and no invariant ran, the amendment's code included.
   - **The machine was stalling.** Between 15:55:52 and 15:55:55, 21 of the 35 validators each reported a job that ran for 3.4 to 6.2 seconds, and validators reported consensus pausing with up to 11 of 35 lagging. The computer had come out of sleep 23 minutes earlier. Nothing of the test's own ran at that time other than the 35 servers and the test script.
   - **It was hours before activation.** Ledger 583 is 70 ledgers after the first majority and 5,306 ledgers before the amendment was enabled. No error line follows it in the remaining 4 hours 33 minutes.

   This is the kind of event section 7.9 recorded on `dd183c5` (6 error lines during a disk stall). The cause was the test machine, not the code. The lines, the surrounding log of validator 14, and the slow-job warnings of all validators are in `private-network/logs-35-validators-350rc1-6fc9450/error-lines-and-the-stall.txt`.
6. **One error line on a patched server while the mixed network with 3.4.1 was starting (25 Nov, 17:18:12 UTC).** Validator 4 logged `JUMP last closed ledger`: it had fallen behind and moved to the network's ledger. This was 89 seconds after the eleven servers were started, and the ledger it moved to, 207, held no transaction. It logged no mismatch: it had not built a different ledger. In the seven seconds before, its log reports jobs that ran for 8 seconds, and the round it was in took 14.6 seconds. Server 11, on unpatched `3.5.0-rc1`, logged the same line in the same second. The cause was the machine, which was starting eleven servers. The runs of sections 7.4 and 7.18 have no such line.
7. **Error lines of the servers without the amendment.** These are expected, as in sections 7.4 and 7.18, and are counted here so that every error line is accounted for. In the mixed network with 3.4.1: 82 on validator 10 and 82 on server 11, and 1 on validator 9 from the time it still ran 3.4.1. In the new mixed network: 93 on validator 10 and 83 on server 11. In the randomized run on three builds: 1 on each 3.4.1 validator. They are the messages about an amendment the server does not support, the reports of the 15 mismatched ledgers, lines that say the server moved to the network's ledger, and the 3.4.1 servers' note that most validators run a newer version. Validator 10 of the new mixed network, on unpatched `3.5.0-rc1`, has 13 "moved to the network's ledger" lines between being blocked and being upgraded, where a blocked 3.4.1 validator has none; this is the unpatched release's behaviour. Every line is listed by server and kind in `private-network/logs-new-tests/error-lines-other-networks-350rc1-6fc9450.txt`.
8. **`clang-tidy` reported the include line that `6fc9450` added (28 Nov).** See "Static analysis" above. **This was a fault in the amendment's source**, of style: the line lacked the comment that marks an include as needed when nothing in it is named. It was fixed in `3f1d326`, which changes no compiled code. The other three diagnostics are in an upstream header the amendment does not change. The first run of the stage (`clang-tidy-350rc1-6fc9450-first-run.log`) counted every diagnostic alike and so reported four files as not clean. That was the script: it was changed to say which file each diagnostic is in and whether that file is upstream's own, and its second run on `6fc9450` gives the same four diagnostics.

Counted together, servers that have the amendment logged 21 error lines in this round: the 20 of item 5 and the 1 of item 6. Both sets fall in moments when the machine was stalling, and neither involves a ledger that held a transaction.

#### What these runs add, and what they do not

They show that the code a published build would contain, the amendment on an upstream release branch, does on a network what `52a8b31` did: the vote, the activation, the burns of copies of the real escrows, the scenarios, and agreement with servers that do not have it while the amendment is not enabled. The new mixed network and the three-build comparisons add the case that matters most for operators: the same upstream release with and without the amendment's code builds the same ledgers, transaction for transaction, until the amendment is enabled.

They do not show the following.

- **`3.5.0-rc1` is a release candidate, not a release.** The builds and every test of this section have to be repeated on the final 3.5.0 tag, and again on each later release a build is offered for. The builds and the local tests were repeated on 3.5.0 on 2026-12-12 and 2026-12-13 (section 7.21).
- **The checks that need other machines or instrumented builds are not part of these runs.** The CI rehearsals of sections 7.11 and 7.12, with the coverage measurement, were repeated on this base afterwards (section 7.20). The narrow sanitizer run of section 7.8 was not; the whole-server sanitizer builds of section 7.20 cover more than it did.
- **The servers of these runs were not built from the branch tip, `3f1d326`.** It differs from the tested commit by one comment, and the object code of that file is identical; but the network tests and the randomized tests ran on servers built from `6fc9450`. The tip was built and unit-tested on GitHub's machines in section 7.20.
- **The same limits as before apply:** one machine, constructed ledgers, a majority period of 4 hours or 15 minutes, and no human review (section 10).

### 7.20 The CI and sanitizer rehearsals repeated on the release candidate

Sections 7.11 and 7.12 rehearsed the project's CI on the code as built on `develop`. On 2026-12-01 the same two workflows were run on the release candidate, at the branch tip `3f1d326`, in the private repository, on GitHub's machines. **All five jobs passed every step, at the first attempt.** Nothing was stopped and nothing was repeated. A sixth job, the address-sanitizer build of `3.5.0-rc1` without the amendment, was run afterwards to compare the leak report; it passed every step too and is described under the address-sanitizer results below.

These are also the first builds of `3f1d326`. Section 7.19 tested servers built from `6fc9450`, which differs from it by one comment.

| Run | Configuration | Build | `xrpl_tests`, `xrpld_tests` | `xrpld --unittest` | Sanitizer reports | Whole job |
|---|---|---|---|---|---|---|
| 46641920171 | Clang 23, Release (`ubuntu-clang-release-amd64`) | Completed, 1,042 build steps, no warning line; 2 h 25 min | 1,284 passed, 1 skipped; 14 passed | 265 suites, 5,483 cases, 1,343,485 checks, **0 failures**; 832 seconds on two processes. `EscrowBurn`: 62 cases, 0 failures | Not a sanitizer build | **Passed**, 2 h 48 min |
| 46641920171 | GCC 15, Debug with coverage (`ubuntu-gcc-debug-amd64-coverage`) | Completed, 1,042 build steps, no warning line; 1 h 39 min | 1,284 passed, 1 skipped; 14 passed | 265 suites, 5,483 cases, 1,343,482 checks, **0 failures**; 3,662 seconds on one process. `EscrowBurn`: 62 cases, 0 failures | Not a sanitizer build | **Passed**, 2 h 52 min |
| 46643075135 | Clang 23, Debug, undefined behaviour | Completed, no warning line; 2 h 21 min | 1,284 passed, 1 skipped; 14 passed | 265 suites, 5,482 cases, 1,343,299 checks, **0 failures**; 1,358 seconds on two processes. `EscrowBurn`: 62 cases, 0 failures | **0** in the build log and in all three test logs | **Passed**, 2 h 49 min |
| 46643075135 | GCC 15, Debug, undefined behaviour | Completed, no warning line; 2 h 28 min | 1,284 passed, 1 skipped; 14 passed | 265 suites, 5,482 cases, 1,343,299 checks, **0 failures**; 3,896 seconds on two processes. `EscrowBurn`: 62 cases, 0 failures | **0** in the build log and in all three test logs | **Passed**, 3 h 41 min |
| 46643151663 | Clang 23, Release, address; one process per suite | Completed, no warning line; 1 h 10 min | 1,284 passed, 1 skipped; 14 passed; a leak report (below) | 265 of 265 suites run, each with exit code 0; 0 failures; 38 minutes. `EscrowBurn`, run first: 62 cases, 2,383 checks, 0 failures | **0** memory-error reports in the build log and in the log of the 265 test processes; the leak report of `xrpl_tests` (below) | **Passed**, 1 h 52 min |

In every job the Rust test passed, and the three `BurnedEscrowAccounts` tests passed within `xrpl_tests`. In the two jobs of the CI rehearsal the checks of the binaries passed (no build-environment paths left in them; statically linked); those two steps are not part of the sanitizer workflow. The one benchmark program of the Clang Release job ran and exited normally. The five files of server definitions are identical to each other.

**What is the same as in the project's CI, and what differs.** As in sections 7.11 and 7.12: the container image the release names (`ghcr.io/xrplf/xrpld/nix-ubuntu:sha-3d526d4`, with GCC 15.3.0, Clang 23.1.0, CMake 4.4.3 and Conan 2.33.0), the prebuilt dependency packages, the job configurations from the project's matrix script at the tested commit, the CMake arguments with warnings treated as errors, the steps and their order, and for the sanitizer builds the project's own settings and suppression lists. The differences are those listed in the headers of the two workflow files: GitHub's standard machine (2 processors, 7.7 GB of memory), no compiler cache, a fixed commit, and for the address sanitizer one process per suite. The section "Static analysis" of 7.19 records how the workflows were set up for this base.

**The version the servers report** is `0.0.0-dev+3f1d326`, with `.DEBUG`, `.DEBUG.UBSAN` or `.ASAN` added by the build type. The project's build names a build this way when the branch is not a release branch. The local servers of section 7.19 report `3.5.0-rc1+escrowburn.6fc9450` because the build script gives them that version.

**Differences from the local results of section 7.19.**

- **The test cases are the same.** The case lines of each job's log were compared with those of the local stock run: the same list in the two CI jobs, apart from a folder path that one upstream case prints in its name. The two undefined-behaviour jobs run one case fewer, 5,482 against 5,483: `xrpl.app.MPToken Partial payment divide overflow`, which an upstream test file leaves out of such builds (section 7.12). The address-sanitizer run prints the cases of three suites twice, because of the test runner's name matching (section 7.12); counted once it has 5,483 cases and 1,343,483 checks.
- **The totals of checks** are 1,343,485 and 1,343,482 in the two CI jobs, against 1,343,484 and 1,343,481 locally. As before, three checks exist only in a build without assertions, and a difference of one check in 1.3 million was not traced. No check failed in any run.
- **`xrpl_tests` has one test more than locally,** 1,285 against 1,284. The lists were compared name by name in all five jobs: the extra one is `RustInteropTest.hello_world`, which is compiled only with `-Drust=ON`. The skipped test is the same upstream test as before.

**Coverage of the amendment's lines.** The GCC Debug job produced the coverage report of a complete run of every test: 81.6% of lines, 88.0% of functions and 69.9% of branches of the whole code base. The script of section 7.11 compared it with the difference between tag `3.5.0-rc1` and `3f1d326`.

| File | Added lines the report counts as executable | Executed | Not executed | Whole file |
|---|---|---|---|---|
| `EscrowFinish.cpp` | 35 | 35 | 0 | 205 of 207 lines (99.0%) |
| `EscrowCancel.cpp` | 2 | 2 | 0 | 70 of 70 lines (100%) |
| `InvariantCheck.cpp` | 17 | 17 | 0 | 676 of 686 lines (98.5%) |
| `BurnedEscrowAccounts.cpp` | 17 | 17 | 0 | 17 of 17 lines (100%) |
| **Total** | **71** | **71** | **0** | |

Every added line the report counts is executed. Two things have changed since the measurement of section 7.11, which found 68 of 70. The two list checks in `BurnedEscrowAccounts.cpp` that no test can reach carry the project's exclusion marks since `ca1a06f`, and this run confirms that the report leaves them out, which section 7.13 had left unconfirmed. And `EscrowFinish.cpp` has three more counted lines, from the check for an expired credential added in `8f28b0f`. Headers and test files are not part of the project's coverage report.

**The address-sanitizer run.** Every suite ran in a process of its own, the `EscrowBurn` suite first, as in the last run of section 7.12.

- **All 265 suites ran, and every process ended with exit code 0.** The 265 processes took 38 minutes together; the longest was `xrpl.app.AMM`, 191 seconds.
- **No memory-error report in any of the 265 processes,** and no leak report from them. 219 processes printed the tool's standing notice about the context switches of Boost coroutines; it is a notice, not a finding. The upstream escrow suites, the `Batch` suite and the invariant suites also ended with exit code 0 and no report.
- **Memory was not a limit.** The free memory, printed once a minute, stayed between 4,497 MB and 6,847 MB.
- **The leak report of `xrpl_tests` appeared again.** The program passed all its tests and then, on exit, the leak checker printed 372 leak records, 3,467,026 bytes in 43,166 allocations. In section 7.12 it was 373 records and 3,467,707 bytes, and the base commit without the amendment printed the same report as the patched one. **On this base the build without the amendment prints the same report** (next item). The step passes, as it would in the project's CI, because the project's settings do not let a leak report fail a test program.
- **The same job without the amendment (run 46685425864).** Later on 2026-12-01 the address-sanitizer job was run once more with the same settings on the tag commit of `3.5.0-rc1` itself, `3608433`, which has none of the amendment's code. It passed every step at the first attempt. Its `xrpl_tests` printed 372 leak records, 3,467,026 bytes in 43,166 allocations: the same count and the same totals as the patched build. Record for record, the sizes, the object counts, the depth of each call stack and the module of each frame are the same in both reports (247 distinct records, 372 in all, none in only one report). The call stacks are printed as addresses without function names, so they could not be compared by name. So on `3.5.0-rc1`, as on `develop`, the leak report comes with upstream's code and not with the amendment.
  The rest of that job: version `0.0.0-dev+3608433.ASAN`; build of 1,039 steps with no warning line, 1 h 52 min; `xrpl_tests` 1,281 passed and 1 skipped; `xrpld_tests` 14 passed; 264 of 264 suites run, each with exit code 0, 0 failures, 48 minutes; no memory-error report; free memory between 4,306 MB and 6,893 MB; whole job 2 h 46 min. Counted once, the embedded tests are 5,421 cases and 1,341,063 checks. The patched build has 62 cases and 2,420 checks more: the `EscrowBurn` suite (62 cases, 2,383 checks) and 37 checks in `xrpl.rpc.Feature`, which goes through every amendment the server knows. Every other suite has the same number of cases and checks in both builds. `xrpl_tests` has three tests fewer, the three of `BurnedEscrowAccounts`. The output of `xrpld --definitions` is identical in both builds.

**What went wrong.** Nothing in these runs: no step failed, no job was stopped by the machine, none came near the 6-hour limit, and at least 10 GB of disk were free at the end of each job. One entry on the repository's Actions page is not part of these runs: the release branch contains upstream's own workflow `conflicting-pr.yml`, which labels pull requests and starts on every push of that branch. It was triggered by the pushes of 2026-11-25 and 2026-11-28 and failed without starting a step, because the account's included minutes were used up then.

**What the rehearsal does not show.** It is not the project's CI, and a pass here does not replace a pass there. The limits of sections 7.11 and 7.12 apply unchanged:

- Of the eight sanitizer configurations, three were run, the three that passed before. The two that GitHub's machine could not complete in section 7.12 (GCC Release with the undefined-behaviour sanitizer, GCC Debug with the address sanitizer) and the three never started were not tried on this base.
- The address-sanitizer pass has every suite in a process of its own, which the project's CI does not do.
- Where in upstream's code the leak report of `xrpl_tests` comes from is not known. The comparison shows only that it is the same with and without the amendment.
- There was no macOS, Windows or ARM job, and none of the CI's checks of a pull request.
- These jobs ran unit tests only. The network tests and the randomized tests of section 7.19 ran on servers built locally from `6fc9450`.
- `3.5.0-rc1` is not a final release. These runs have to be repeated on the final 3.5.0 tag with everything else. The local tests have been (section 7.21); these runs have not.

The five jobs used about 850 of the account's included GitHub Actions minutes, and the job without the amendment about 170 more. The logs of the two CI jobs, with the coverage report, are in `private-network/logs-ci-rehearsal-350rc1/`; those of the three sanitizer jobs and of the job without the amendment are in `private-network/logs-ci-rehearsal-sanitizers-350rc1/`.

### 7.21 The release: the code on upstream `3.5.0`, and the local tests repeated on it

Upstream published the final release 3.5.0 on 2026-12-04: tag `3.5.0`, commit `fc46e966d`, the tip of `release/3.5.x`. Section 7.19 said that the steps done on the release candidate have to be done again on that tag. This section records them. Everything in it ran on one computer, from 2026-12-12 to 2026-12-13.

#### The code

The new branch is `feat/escrow-burn-3.5.0`; its tip, and the commit every server of this section was built from, is `1cb8ea4`. The branches `feat/escrow-burn` and `feat/escrow-burn-3.5.0-rc1` are unchanged.

- **Thirteen commits replayed.** The thirteen commits of `feat/escrow-burn-3.5.0-rc1` were applied to the tag `3.5.0` in order. One file conflicted, `API-CHANGELOG.md`, because upstream added an entry next to the amendment's; both entries are kept. No source file conflicted.
- **The same change.** For each of the twelve files, the difference from the tag is the difference of the release candidate from its tag: 12 files, 2,196 lines added and 59 removed. The whole change is `CODE-CHANGE-3.5.0-1cb8ea4.diff` (2,440 lines); without the tests, `CODE-CHANGE-3.5.0-1cb8ea4-without-tests.diff` (528 lines).
- **What upstream changed underneath.** Between `3.5.0-rc1` and `3.5.0` upstream made 121 commits in 266 files. Three of them are files the amendment also changes: `API-CHANGELOG.md`, `features.macro` and `EscrowFinish.cpp`. In `EscrowFinish.cpp` upstream added a check to the preflight step: under its amendment `fixCleanup3_5_0`, a fulfillment that cannot be decoded is refused with `temMALFORMED`. That check runs before any of the amendment's code and does not look at the escrow, so it applies to a burn and to an ordinary finish alike. The amendment's 62 unit-test cases and the network cases that finish conditional escrows pass on this base without a change to a test.

`3.5.0` has 268 unit-test suites where `3.5.0-rc1` has 264.

#### The builds

Built in the same environment as before (GCC 15, Release, 2 jobs) by `build/wsl_release350.sh`. The version each server reports was given by the build script.

| Build | Reports | Used for | SHA-256 of the server file |
|---|---|---|---|
| Upstream `3.5.0`, no amendment, with the unit tests compiled in | `3.5.0` | Unit tests, as the control | `e5e83f9d2d12ec9dd7e9b3dba98d91b644744bef5767381ba25aeddbd14df40a` |
| The same file after `strip` | `3.5.0` | Network and randomized tests, as the server without the amendment | `526b90d43da2662e08d828f10f15017e359468e651bce01e6dd6c32623428903` |
| Stock build of `1cb8ea4`, with the unit tests compiled in | `3.5.0+escrowburn.1cb8ea4` | Unit tests; both mixed networks; randomized tests | `8ee4654e83f14b7a95ef7bc20d2c6906b2863b6fb06e7cbeaf7d184f979f0764` |
| Test variant of `1cb8ea4` (assertions on, smaller memory blocks; section 3) | `3.5.0+escrowburn.1cb8ea4` | Unit tests; listed-wallet scenarios; randomized test through consensus with the amendment enabled; 35 validators | `36b0a05f950fc12735f47bab0e61b34f7273cfc3ac0a1a3bf86ec8baf5d67aff` |

Release 3.4.1 is the server of section 7.19 (`4576423849d0d4e94c9a8dc7e47d4597b40c8643b8d8df9e8ec974d99896a0f4`). The source the stock build compiled was compared with the branch tip file by file: no difference. The variant differs from the tip in one header, the memory-block sizes of section 3. Build logs: `private-network/logs-new-tests/builds-350-1cb8ea4-chain.log` and `builds-350-1cb8ea4-variant-second-attempt.log`. In the copied logs the home folder is written `~`.

#### Unit tests

| Build | All Beast suites | `xrpl_tests` |
|---|---|---|
| Upstream `3.5.0`, without the amendment | 268 suites, 5,479 cases, 1,349,355 checks, **0 failures** | 1,319 passed, 1 skipped |
| Stock build of `1cb8ea4` | 269 suites, 5,541 cases, 1,351,775 checks, **0 failures** | 1,322 passed, 1 skipped |
| Test variant of `1cb8ea4` | 269 suites, 5,541 cases, 1,351,772 checks, **0 failures** | 1,322 passed, 1 skipped |

The patched builds have one suite more, `xrpl.app.EscrowBurn` with its 62 cases, and three separate tests more, those of `BurnedEscrowAccounts`. The skipped test is upstream's `SHAMapSyncTest.invalid_state_survives_concurrent_set_immutable` on all three builds. Each run was the first attempt on its build. Logs: `private-network/logs-new-tests/unit-tests-350-1cb8ea4-*.log`.

#### Network and randomized tests

The six tests of section 7.19 were run with the same scripts and settings, one after another on 2026-12-13, and then the 35-validator run. The driver is `private-network/run_stage_350.sh`. Every test was the first attempt and none was stopped.

| Test | Build of `1cb8ea4` | Time (UTC), 13 Dec | Result on `3.5.0` | Result on `3.5.0-rc1` (section 7.19) |
|---|---|---|---|---|
| Listed-wallet signatures, token escrows, Batch; 5 validators | Test variant | 04:47 to 05:45 | **58 of 58 cases**; 0 error lines | 58 of 58 |
| Mixed network with release 3.4.1; 10 validators and one other server | Stock build | 05:45 to 06:35 | **46 of 46 cases**; 0 error lines on the eight servers that had the amendment from the start | 46 of 46 |
| Mixed network of patched and unpatched `3.5.0`; 10 validators and one other server | Stock build | 06:35 to 07:24 | **46 of 46 cases**; 0 error lines on the nine servers with the amendment | 46 of 46 |
| Randomized test against the model, standalone; 100 seeds on three builds | Stock build | 07:24 to 08:30 | **400 runs, 600,346 transactions, 0 differences**; 0 error lines | 600,341 transactions, 0 differences |
| Randomized test through consensus, amendment enabled; 5 validators, 2 hours | Test variant | 08:31 to 10:32 | **27,511 transactions, 0 differences**, 0 audit problems; 0 error lines; no assertion fired | 26,960 transactions, 0 differences |
| Randomized test through consensus, amendment not enabled; 6 validators on three builds, 45 minutes | Stock build | 10:32 to 11:19 | **9,198 transactions, 0 differences**, 0 audit problems; 0 error lines on the four `3.5.0` servers, 1 on each 3.4.1 server | 9,530 transactions, 0 differences |
| 35 validators, 4-hour majority period | Test variant | 11:19 to 16:13 | **38 of 38 cases**; 0 error lines, 0 fatal messages, 0 invariant failures in 2,580,908 log lines | 38 of 38; 20 error lines during a machine stall |

- **Randomized test, standalone.** With the amendment enabled, 100 runs sent 150,094 transactions and burned 2,337,810.062361 XRP, all as the model predicts. With it not enabled, the stock build, upstream `3.5.0` and release 3.4.1 gave identical results for all 150,084 transactions and identical final ledgers, for every one of the 100 seeds.
- **Mixed networks.** The error lines are in the logs of the servers that ran a build without the amendment, while they ran it: 166 in the run with 3.4.1 (servers 9, 10 and 11) and 176 in the run with unpatched `3.5.0` (servers 10 and 11). They are the notices that newer versions are on the network, that an unsupported amendment has a majority, and what follows its activation on a server that does not know it. That is the behaviour sections 6.2 and 7.19 describe.
- **The one error line on each 3.4.1 validator** in the randomized network run says that most of the validators it trusts run a newer version, which is true.
- **35 validators.** The votes, the majority gained, lost and gained again, the two validators stopped during the wait, and the activation after four hours are those of the earlier runs: majority at ledger 1025 (12:02:22), `EnableAmendment` at ledger 5889 (16:07:00). Unlike the run on the release candidate, the machine did not stall and no validator logged an error line.

Results: `private-network/results-*-350-1cb8ea4.json`. Run logs: `private-network/logs-new-tests/*-350-1cb8ea4.log` and `private-network/logs-35-validators-350-1cb8ea4/`. Appendices: `TEST-REPORT-appendix-35-validators-350-1cb8ea4.md`, `-listed-wallets-`, `-mixed-release-`, `-mixed-same-release-` and `-randomized-350-1cb8ea4.md`.

#### What went wrong, and the cause of each

1. **The first build of the test variant was stopped, on 2026-12-12 at 19:51 UTC.** The base build and the stock build had finished and passed their unit tests. During the third build drive C: of the test computer fell to 274 MB free and then to 253 MB. The build script watches the drive and interrupted the compiler both times; the space did not come back and the script gave up, at about 320 of 1,037 files. The drive was full of things that have nothing to do with the code: the virtual disk of the build environment, which had grown with three builds and older test data, and the page file of the operating system. After old test data was deleted and the virtual disk compacted, the variant was built again from the start on 2026-12-13 (03:07 to 04:39 UTC) and passed its unit tests at the first attempt. Nothing was compiled differently. The record of the stopped build is in `builds-350-1cb8ea4-chain.log`.
2. **The second start of the variant build ended at once.** The script refused to run because it looked for the release-candidate servers it was meant to keep, and those had just been deleted to free the drive. The check has a switch now (`RC1_GONE=1` in `build/wsl_release350.sh`). This was the script, not the code.

No network run and no unit-test run was stopped, repeated or failed on this base.

#### What these runs add, and what they do not

- **The amendment now sits on a released version.** A server built from `feat/escrow-burn-3.5.0` differs from upstream 3.5.0 by the amendment only, and every local test of this report has passed on it.
- **Not repeated on 3.5.0:** the CI rehearsal, the coverage measurement and the sanitizer rehearsals of section 7.20, which ran on GitHub's machines at the release-candidate tip, and `clang-tidy`. The amendment's source is the same on both bases, line for line; what differs underneath is upstream's own code.
- **Each later release** a build is offered for needs the same steps again.
- **No human protocol engineer** has reviewed the code, and the project's own CI has not run (section 10).

## 8. Account verification

The original list of 20 addresses was wrong, and this was found only by checking it. Details and sources are in `ACCOUNT-EVIDENCE.md`.

- Three addresses were exchange-labelled accounts (Robinhood, Bithumb, Binance) with no link to Ripple, and two were Ripple-linked accounts that Ripple does not declare as escrow wallets. Five of Ripple's declared escrow wallets were missing.
- The list in the code is now exactly the 20 accounts in Ripple's own published file, `https://ripple.com/.well-known/xrp-ledger.toml`, as it read on 2026-11-18.
- On the ledger, all 20 were created on the same day by the same account and share one identical 4-of-8 signer list.
- All XRP escrows these wallets own sit in 8 of them: 99 escrows on 2026-11-18. The amount affected was the same under the old and new lists.

On 2026-11-19 the list was checked against the ledger's full history and against the whole current ledger (`ACCOUNT-EVIDENCE.md`, sections 5 and 6):

- **History.** The creating account made exactly 40 accounts. Since 2017 those accounts created 447 escrows, and every one was created by one of the 20 declared wallets, paid its own owner, and had no condition. 328 were finished, 20 (test escrows of 3 XRP) were cancelled, and 99 remained, which is exactly what the ledger held on that day.
- **Whole ledger** (ledger 108424176). Of 14,687 XRP escrows holding 31,245,253,006 XRP, the listed wallets own 99 holding 31,100,000,000 XRP (99.5%). The only other large owner (140 million XRP) is an unrelated account with different signers.
- **Same control.** Of 186,794 signer lists in the ledger, 32 are identical to the escrow wallets' list, and all 32 belong to accounts made by the same creator: the 20 declared wallets and 12 undeclared accounts. None of the 12 has ever created an escrow. A further 36 accounts share two of the eight signers; none owns an XRP escrow.
- No escrow owned by anyone else pays a listed wallet.

On 2026-12-01, after that month's escrow release, the wallets' escrows were read again, at ledger 108702369 (`ACCOUNT-EVIDENCE.md`, section 8):

- **The listed wallets now own 97 escrows holding 30,800,000,000 XRP**, which is 30.8% of all XRP, in the same 8 wallets. Before the release it was 99 escrows and 31,100,000,000 XRP.
- **What changed.** Four escrows of wallets #02 and #03, holding 1,000,000,000 XRP, unlocked and were finished at 00:00:10 UTC. Later that day 700,000,000 XRP was locked again in two new escrows, owned by wallets #08 and #09 and unlocking on 2029-07-01, and 300,000,000 XRP was paid to an account outside the list. The other 95 escrows are unchanged.
- Every one of the 97 names its own owner as the destination; none has a cancel time or a condition.
- **History.** The transactions of all 40 accounts were read from the earlier check to ledger 108702369: four escrows finished and two created, all by the wallets named above, and nothing else. The count is now 449 created, 332 finished, 20 cancelled and 97 open, which is what the ledger holds.
- Ripple's published file was downloaded again and is unchanged, byte for byte.
- **Whole ledger, again.** The whole-ledger scan was repeated at the same ledger, 108702369 (`ACCOUNT-EVIDENCE.md`, section 8.3). Of 14,646 XRP escrows holding 30,945,128,200 XRP, the listed wallets own 97 holding 30,800,000,000 XRP (99.5%). The only other large owner is the same unrelated account, with 140 million XRP.
- **Same control, again.** Of 186,881 signer lists, the same 32 accounts have the list identical to the escrow wallets', and the same 36 share two of the eight signers. Of these 68 accounts only the 8 listed wallets own an XRP escrow. No escrow owned by anyone else pays a listed wallet.
- **The tests keep their figures.** Every network test in this report started from the copy made on 2026-11-18, with 99 escrows and 31,100,000,000 XRP, and its results are reported as run. The rule in the code names the owning accounts, not the escrows: it applies to every XRP escrow a listed account owns when the amendment is enabled. So the two new escrows are burn targets like the rest, and the amount destroyed on the main network would be what the wallets hold then, not the figure of the tests.

## 9. Independent review

A separate reviewer, given only the code and the specification and not the author's reasoning, read the full change and the surrounding code. It was an AI reviewer, not a human protocol engineer.

**Confirmed sound:** no behaviour change while the amendment is disabled; no way to create XRP; no other transaction type removes or alters an escrow; the missing-destination path never dereferences the destination; other invariant checks are unaffected; batch, delegation, tickets and `simulate` show no interaction; the account set is built safely; the 20 addresses match Ripple's file.

| Finding | Severity | Status |
|---|---|---|
| The supply rule alone would not catch a future bug that removed a listed escrow through another transaction type and handed the XRP back | Low (defence in depth) | **Fixed** in `065cda152`: only `EscrowFinish` may remove a burn target; tested |
| No end-to-end test of a listed wallet's token escrow | Test gap | **Closed**: test added |
| No test of a burn inside a batch | Test gap | **Closed**: test added |
| Normal ledger-close path, missing destination, self-paying escrows, `simulate`, more than one listed wallet not covered by unit tests | Test gap | **Covered** by the private network run (section 5) |
| The invariant sees ledger entries, not the destroyed amount, so it cannot detect a wrong supply figure by itself | Low; the same limit applies to fees | Covered by the supply tests and by the network audit |
| A listed escrow carrying smart-contract code would be stuck rather than burned | Low; not reachable today, because `SmartEscrow` is unsupported | **Fixed** in `dd183c5`: a burn does not run the release function and destroys the escrow; unit-tested with `SmartEscrow` switched on (sections 7.1 and 7.3) |
| A burn finish carrying stale credential IDs fails although credentials are irrelevant to a burn | Trivial; only affects the submitter | **Decided, code unchanged**: every transaction that names a credential the sender does not validly hold is refused, and a burn is not made an exception. It cannot block a burn, because anyone can submit one without credentials. Now tested in a unit test and on the network (sections 7.3 and 7.5). At that time this held for a credential that is missing or not accepted, and not for one that has expired; the second review found that, and `8f28b0f` closes it (section 9.1) |
| Test helper duplicated a shared one; one inaccurate comment | Style | **Fixed** |
| `EscrowFinish` has five separate burn branches where the project's guidance prefers one block | Style | **Fixed** in `dd183c5`: one block (section 7.1). Every test was then repeated on that commit (section 7) |
| No `API-CHANGELOG.md` entry for the new `EscrowCancel` result | Documentation | **Fixed** in `dd183c5`: entry added |

### 9.1 Second review, of `25b40bd`

On 2026-11-22 a second reviewer, OpenAI Codex, was given the repository and a prompt that asked it to find faults and not to rely on the author's documents (`review-pack/REVIEW-PROMPT.md`). It read the whole change, the code around it, the proposal and the account evidence, and ran static checks of its own. It did not build or run the server, and it did not audit the network tests or their logs. Its report is `reviews/CODEX-REVIEW-25b40bd.md`, with its check script and output next to it. The response to each finding is `reviews/RESPONSE-CODEX-REVIEW-25b40bd.md`.

**What it confirmed by its own checks:** the ordinary `EscrowFinish` is the upstream code, statement for statement, once the added branch is taken out; every behaviour change is behind the amendment; the 20 addresses in the code match the proposal, the account evidence and Ripple's published file as downloaded that day, and decode to 20 different accounts; the amendment's identifier is the one the proposal gives. Its script was run again here on the committed files, without the fresh download, and its 24 checks passed.

**Its disposition** was to request changes before the code is said to comply with the specification. It found no critical or high defect, and six findings. Each was checked against the code before anything was changed, and all six are correct.

| Finding | Its rating | Status |
|---|---|---|
| F1. A burn that names an accepted but expired credential succeeds; an ordinary finish returns `tecEXPIRED`, and the proposal said a burn does too | Medium | **Fixed** in `8f28b0f`: the burn makes the same expiry check. Shown in a running server before and after, and unit-tested (section 7.15) |
| F2. The proposal said the rules apply from the ledger that enables the amendment; they apply from the next one | Medium | **Proposal corrected** (its section 4.6). The behaviour was already as section 6.3 of this report describes |
| F3. Several planted unit-test escrows are in states `EscrowCreate` cannot produce, and planted balances are not backed by the ledger's total | Low | **Tests changed** in `8f28b0f`: valid times, and a new case that uses a real `Payment` and `EscrowCreate` and adds up the ledger's XRP (section 7.15). The network tests of sections 6.4 and 7.5 already used real creates |
| F4. The proposal's statements that the destination and the owner's balance are not modified are too absolute | Low | **Proposal corrected** (its sections 4.3.3 and 4.7) |
| F5. The check for a bad account list runs when the list is first used, not at start-up | Low | **Documents corrected**; code unchanged, with the reason in the response |
| F6. The token-escrow test would pass if no fee were destroyed | Low | **Test changed** in `8f28b0f`: exact fee |

The review also noted, as the first one did, that the supply invariant looks at ledger entries and not at the destroyed amount, so it cannot by itself detect a burn that removed the escrow without reducing the total. The new lifecycle case of section 7.15 checks exactly that total, in a unit test; the whole-ledger audits of the network runs check it on a network.

**Follow-up.** The reviewer was then asked to check the answer (`reviews/FOLLOWUP-REVIEW-REQUEST.md`). Its follow-up report, `reviews/CODEX-FOLLOWUP-REVIEW-8f28b0f.md`, was given to the repository owner as a chat message and filed by the author's side. It calls F1, F2, F3 and F6 resolved and F4 and F5 partly resolved, and reports no new defect in the production code. It asked for three more changes: a `Batch` rollback test that also checks the inner results, the wording on who pays the fee, and the wording on when the list is checked. It suggested four more tests and notes. All were checked, found correct and taken up in commit `22a38a2` and in the documents (section 7.16; `reviews/RESPONSE-CODEX-FOLLOWUP-8f28b0f.md`). Like the review, the follow-up was a reading of the source and of the logs supplied; the reviewer did not build or run the server.

**Final follow-up.** Asked to check that answer (`reviews/FOLLOWUP-REVIEW-REQUEST-2.md`), the reviewer read `22a38a2` and the documents and committed its final report, `reviews/CODEX-FOLLOWUP-REVIEW-22a38a2.md`: all six original findings and all follow-up items are closed within the scope it reviewed, there is no new finding, and it requests no further change to code or documents. It accepts two deferred cases: a release-function escrow larger than 500 bytes while `SmartEscrow` is unsupported, and full token bookkeeping in the planted token escrows.

What this review does and does not establish: it was a reading of the source, the documents and the logs supplied, in three rounds. The reviewer did not compile or run the server, did not repeat the tests or the object comparison, and did not verify the binary hashes. In its words, closing the findings does not mean that the checks which were not performed have passed. Those are the network, randomized, sanitizer and cross-compiler tests on the final code (section 7.16).

On 2026-11-22 the history of the documents branch `escrowburn-docs` was rewritten once, from the commit that added the first review on, to correct the metadata of two commits. Contents, dates and commit messages are unchanged, but the commits from there on have new hashes. The final review names the documents commit it read as `ad74bc5f6`; that commit is now `e890ff35c`.

### 9.2 Third review, of `22a38a2`

On 2026-11-24 a third reviewer, Google's Gemini, was given the same prompt (`review-pack/REVIEW-PROMPT.md`). It could not open the private repository, so it worked from attached files: the whole code change as one diff, the full text of the changed server files, the proposal, the account evidence, this report and the implementation notes. It was not given the earlier reviews, so its view was formed without them. It delivered its report as text, and the author's side filed it unchanged as `reviews/GEMINI-REVIEW-22a38a2.md`. The response is `reviews/RESPONSE-GEMINI-REVIEW-22a38a2.md`.

It reports no critical, high or medium defect in the production code, and three low findings. Each was checked against the code before anything was changed.

| Finding | Its rating | Status |
|---|---|---|
| G1. The supply invariant allows the destruction for any `EscrowFinish` and does not look at the transaction's result | Low, defence in depth | **Fixed** in `52a8b31`: only a finish that succeeded may destroy a burn target's XRP. Shown with and without the condition, and unit-tested (section 7.17). No failed finish can reach the check with a burn target removed today |
| G2. With `SmartEscrow`, the checks on `Gas` are made before the burn, so a burn of an escrow with a release function is refused while the runtime is switched off by fee voting or when its gas is above the limit. The proposal named only the first of the three checks | Low; cannot be reached today, because `SmartEscrow` cannot be enabled | **Proposal extended** (its sections 4.3.2 and 10). The gas limit on a burn is now unit-tested (section 7.17). Code unchanged |
| G3. The diff seemed to declare the test helper `cancel` twice with the same parameters | Low, and the reviewer was not sure | **Not a defect.** The two declarations differ: one takes `AccountID const&` and the other `Account const&`, in the branch and in the file the reviewer was given (lines 2233 and 2236 of `CODE-CHANGE-22a38a2.diff`). The reviewer itself supposed an artifact |

For each of the prompt's ten points the report says what it read and found correct: the ordinary finish unchanged in order and result codes, the burn path's skipped and kept checks, that nobody can block or redirect a burn of the existing escrows, the invariant, the 20 addresses in code, tests, proposal and evidence, the gating and registration, the other features, the C++ and the tests. The line numbers it gives match the source, and the statements that were spot-checked hold. Where it covers the same ground as the second review it comes to the same conclusions; G1 is a point the second review did not raise.

What this review does and does not establish: it was one reading of the attached files. The reviewer did not compile or run anything, did not download Ripple's published account file, and judged the helper functions outside the attached files from how they are used. 
**Review of the answer by the second reviewer.** The second reviewer, which had not raised G1 in its own three rounds, was then asked to read `52a8b31`, the third review and the response (`reviews/FOLLOWUP-REVIEW-REQUEST-3.md`). Its report is `reviews/CODEX-FOLLOWUP-REVIEW-52a8b31.md`, given as text and filed by the author's side. Its conclusions:

- **G1** is valid defensive hardening and the change implements it fully. No transaction the engine can produce changes its result (section 7.17).
- **G2** names a real restriction of a configuration that cannot be enabled. The proposal's description of the three checks is accurate, and leaving the code unchanged is defensible while `SmartEscrow` is unsupported. It adds that these are the checks made in the preclaim step; the bounds of the `Gas` field are checked earlier. The proposal's section 4.3.2 now says so.
- **G3** is a misreading, as the response said.
- **The third review's list of points found correct** agrees with the code in its main conclusions, but some of its statements are too broad as written. The second reviewer names the qualifications: with `SmartEscrow`, a withheld crypto-condition is not the only thing that can hold up a burn; `SmartEscrow` changes the order of the credential and crypto-condition checks, and a `Batch` cannot be simulated; the supply invariant compares ledger entries and does not look at the ledger's total itself; and the unit tests have the limits already listed in section 10. None of these reopens a finding.
- **One new finding, low:** the proposal's section 7 still described four follow-up commits. Corrected.

What remains open after all rounds of both reviewers is validation, not findings: the network, randomized, sanitizer and cross-compiler tests on the final code. Neither reviewer built or ran the server.

## 10. What was not tested

The tests of section 7 closed several gaps that an earlier version of this list named: a released server version in the mixed network, signer-list signing by a listed wallet, the "only one" and "until failure" Batch modes, token transfer fees, freezes and issuer authorization, credentials on a burn, a first sanitizer run, and coverage of the changed lines. On 2026-11-21 the unit tests were also run on the stock build of the final commit, and the CI's two default Linux jobs were rehearsed (section 7.11), followed by its whole-server sanitizer builds, of which three could be completed and passed: two with the undefined-behaviour sanitizer and one with the address sanitizer (section 7.12). What remains:

**Build and tooling**
- The network tests and the randomized tests ran on one compiler and platform only: GCC 15 on Linux, Release build type. The unit tests also ran on a GCC Debug build and on a Clang 23 Release build, both on Linux, in the CI rehearsal (section 7.11). There was no macOS, Windows or ARM build.
- AddressSanitizer ran on the whole server in one of the CI's four configurations for it, Clang Release, and only with every test suite in a process of its own (section 7.12): all 258 suites passed with no memory-error report. As one process, which is how the CI runs them, the tests could not be completed in the 8 GB of memory of GitHub's machine, on the final commit or on the base commit. The GCC Debug configuration was started once and lost by GitHub without a log; GCC Release and Clang Debug were not started. `xrpl_tests` prints a leak report on exit in this build, the same with and without the amendment, and its origin is not known.
- UndefinedBehaviorSanitizer ran on the whole server in two of the CI's four configurations for it, Clang Debug and GCC Debug (section 7.12). The GCC Release configuration could not be built on GitHub's machine, and the Clang Release configuration was not started.
- ThreadSanitizer was not run. The project's CI has no ThreadSanitizer build either.
- The project's CI has not run (section 4.4). It needs a public pull request against `XRPLF/rippled`. Its two default Linux build-and-test jobs passed in a rehearsal on GitHub's machines (section 7.11), and three of its eight sanitizer builds passed there (section 7.12). Its macOS and Windows jobs, the ARM and packaging jobs of its full set, the other five sanitizer builds, and its checks of the pull request itself were not rehearsed or not completed.
- The stock build of the final commit ran the unit tests on a build with the tests compiled in, and the mixed network and the randomized tests on a server-only build of the same source. The two are not the same binary file. In the runs on `52a8b31` they are the same file (section 7.18).
- The 35-validator runs and the listed-wallet runs used the test variant (section 3), not the stock build, at `52a8b31` and on the release candidate as well.
- The release build of section 7.21 is on the final `3.5.0`. The CI rehearsal, the coverage measurement, the sanitizer builds and `clang-tidy` were not repeated on it; they ran on the release candidate, whose amendment source is the same line for line.
- The release candidate of section 7.19 is built on `3.5.0-rc1`, which is not a final release. On that base the CI rehearsal, the coverage measurement and three whole-server sanitizer builds were repeated and passed, at the branch tip `3f1d326` (section 7.20). The other five sanitizer configurations were not tried there. The leak report that `xrpl_tests` prints in the address-sanitizer build is the same in a build of `3.5.0-rc1` without the amendment (section 7.20). The network tests and the randomized tests ran on servers built from `6fc9450`, which differs from the tip by one comment; no server for a network test was built from the tip.
- The randomized tests work at the level of transactions and check them against a model. There was no coverage-guided fuzzing of the server's parsing or networking code.
- The two list-check lines in `BurnedEscrowAccounts.cpp` that no test can reach now carry the project's coverage-exclusion mark (section 7.13). Coverage was measured again on the release candidate (section 7.20): the report leaves those lines out, and every other added line it counts is executed.

**Network**
- All servers ran on one machine.
- The mixed network had one released version, 3.4.1, as its old server, in section 7.19 also the release candidate `3.5.0-rc1` without the amendment, and in section 7.21 the release 3.5.0 without the amendment. Other releases were not tried.
- Release 3.4.1 was built here from its tagged source, with the dependency packages already built for the development branch and not the exact revisions its lock file names (section 7.2). It is not the binary package operators install.
- No load test, and no test against a real main-network ledger snapshot. The starting ledgers were constructed: the 20 wallets and their escrows were copied, and from section 6 on the enabled amendments match the main network's, but nothing else of the main network's ledger is present. The 35-validator runs start from a fresh ledger's amendments.
- The majority period was 4 hours or 15 minutes, not two weeks.

**Behaviour**
- Listed wallets signed with a test key, or with a test signer list of eight test keys (section 7.5). The real signers' keys are not available to anyone but their holders. How a transaction is signed plays no part in the burn rule.
- Token escrows of a listed wallet: transfer fee, freeze and issuer authorization were tried with trust-line tokens. The same settings on an MPT, deep freeze and clawback were not tried. That an MPT escrow of a listed wallet is not a burn target is shown by unit tests (section 7.14); from there it follows the ordinary upstream path, which the amendment does not change.
- A Batch signed by several accounts was tested in a unit test only, not on a network (section 7.5).
- An escrow with a release function was tested in a unit test only (section 7.3). `SmartEscrow` is unsupported and cannot be enabled on a network.
- A sponsored escrow was burned in a unit test only (section 7.13), not on a network. The network tests did not use the `Sponsor` amendment's transactions.
- A burn that names an expired credential was tested in a unit test only (section 7.15). The network tests tried a credential that was not accepted, at `dd183c5` (section 7.5) and again at `52a8b31` (section 7.18), not one that had expired.
- The sanitizer runs, the coverage measurement and the CI rehearsals ran on `dd183c5` and were not repeated. The tip, `52a8b31`, differs from it in the server code by that one check and by one condition in the supply invariant (section 7.17). The unit tests, the network tests and the randomized tests were repeated on it (sections 7.17 and 7.18).
- The new condition in the supply invariant cannot be reached by a transaction the server can produce (section 7.17). The network and randomized tests show that it rejects nothing valid; that it catches a failed finish which removed a burn target is shown by unit tests only.
- For a burn of an escrow with a release function, the gas limit was tested in a unit test (section 7.17). The refusal while the runtime is switched off by fee voting was not. Neither can occur on a network today, because `SmartEscrow` cannot be enabled.
- Unit-test cases the second review listed as missing and that were not added: a release-function escrow larger than 500 bytes, and token balances in the planted token-escrow cases. (A `Batch` whose inner burn names an expired credential, a delegated finish and a finish that uses a ticket were added in `22a38a2`, section 7.16.)

**Review**
- No human protocol engineer has reviewed the change. All three code reviews were by other AI reviewers. The first read an earlier commit (its findings led to `065cda152`). The second read `25b40bd`, which includes the restructuring of `dd183c5` and the two follow-up commits after it (section 9.1). The same reviewer then read the commit made in answer to it, `8f28b0f`. The commit made in answer to that follow-up, `22a38a2`, was read by the reviewer in a final round, which closed every item and requested no further change (section 9.1). The third read `22a38a2` from attached files (section 9.2). The commit made in answer to it, `52a8b31`, was then read by the second reviewer, which found no new defect in the code (section 9.2).
- Neither the second nor the third review built or ran the server, and neither audited the network tests, the randomized tests or their logs.

**Evidence about the accounts**
- The list rests on Ripple's own published file plus on-ledger evidence of common control. It is not a cryptographic proof that Ripple holds the keys, and Ripple can change the file.
- The search for related accounts follows shared signers and the common creator. An account controlled by entirely different keys could not be linked this way.
- The escrow figures were refreshed and the whole-ledger scan was repeated on 2026-12-01, after that month's release (section 8). Ripple's monthly release and re-lock on the first of each month changes the set of escrows, so they must be refreshed again if another month passes before publication.

## 11. Design points a reader should know

- **The list is frozen.** It is consensus-critical; changing it requires a new amendment.
- **It only covers escrows owned by those 20 accounts.** Ripple can still finish each month's unlocked escrows normally until the amendment is enabled, and could hold future XRP in accounts outside the list. The existing escrows (97 after the release of 2026-12-01) cannot be moved: they have no cancel time, and their XRP can only leave through `EscrowFinish`.
- **Liquid balances are untouched.** The listed wallets held about 1 billion liquid XRP between them; the amendment does not affect it.

## 12. Reproducing the results

Everything needed is in the repository: the code on branch `feat/escrow-burn`, and the `private-network/` and `build/` folders of the documents branch. `build/` holds the scripts that built the tested servers, the test variant's patch, and the hashes of the tested binaries.

1. Build `xrpld` with tests from branch `feat/escrow-burn` (see `BUILD.md` in the repository).
2. Unit tests: `./xrpld --unittest` and `./xrpl_tests`. For the amendment alone: `./xrpld --unittest=xrpl.app.EscrowBurn` and `./xrpl_tests --gtest_filter='BurnedEscrowAccounts.*'`.
3. Three-validator network, on Linux with Python 3: `net.sh bootstrap` once, then `run_all.sh <results.json>`. It takes about 45 minutes, nearly all of it waiting for the vote counts and the majority period.
4. 35-validator network: `VALIDATORS=35 MAJORITY="4 hours" LOGLEVEL=warning LEAN=1 net.sh bootstrap` once, then `in_netns.sh bash run_35.sh <results.json>`. It takes about five hours.
   - A stock validator uses about 320 MB of memory, so 35 need about 11 GB. On a smaller machine, build the test variant: reduce the block sizes in `include/xrpl/shamap/SHAMapItem.h` as described in section 3.
   - `in_netns.sh` needs unprivileged user namespaces and the `ip` tool. It gives each validator its own IP address.
5. For the tests of sections 6 and 7, also build the server without the amendment: `xrpld` from upstream commit `4d9c957`, and the released server from the upstream tag `3.4.1` (`-Dxrpld=ON -Dtests=OFF` is enough for both). The scripts take the build to run from the environment variable `XRPLD`, or from `NEW` and `OLD` where several builds are used.
6. Mixed network: `VALIDATORS=10 TRACKERS=1 LOGLEVEL=warning net.sh bootstrap` once, then `NEW=<xrpld with the amendment> OLD=<xrpld without it> in_netns.sh bash run_mixed.sh <results.json>`. About 50 minutes. For section 7.4, `OLD` is the 3.4.1 server and `OLD2=<the base build>` is given for server 11.
7. Listed-wallet, token and Batch scenarios, including the six cases of section 7.5: `VALIDATORS=5 LOGLEVEL=warning net.sh bootstrap` once, then `in_netns.sh bash run_listed.sh <results.json>`. About an hour.
8. Randomized test: `NEW=<xrpld with the amendment> OLD="<xrpld without it> [<another>...]" run_random.sh 1 100 1500 <results.json>`. About an hour with two builds in `OLD`. Other seeds give other ledgers and transactions.
   - On a network (section 7.7): `VALIDATORS=5 LOGLEVEL=warning net.sh bootstrap` once, then `in_netns.sh bash run_random_net.sh burn 501 7200 <results.json>`. For the run on several builds: six validators, and `BUILDS="<build> <build> <build>" in_netns.sh bash run_random_net.sh plain 502 2700 <results.json>`.
9. `node results-to-markdown.js <results.json>` regenerates the tables of a network appendix, and `node random-results-to-markdown.js <results.json>` those of the randomized test.
10. Sanitizer and coverage run (section 7.8): the scripts are in `private-network/logs-sanitizers-coverage/`. They take the compile commands of an existing build with tests, compile the chosen files again with the sanitizer flags, and link the unit-test binary with those objects.
11. CI rehearsal (section 7.11): in a copy of the repository with GitHub Actions enabled, start the workflow by hand: `gh workflow run ci-rehearsal.yml --ref escrowburn-docs`. It takes about three and a half hours. `python coverage_of_added_lines.py coverage.xml <clone> 4d9c957 dd183c5` (in `private-network/logs-ci-rehearsal/`) then gives the coverage of the added lines. For the release candidate (section 7.20) the workflow file on the documents branch defaults to `3f1d326`, and the script's last two arguments are `3.5.0-rc1 3f1d326`.
12. Sanitizer rehearsal (section 7.12): `gh workflow run ci-rehearsal-sanitizers.yml --ref escrowburn-docs -f configs="ubuntu-clang-debug-amd64-ubsan ubuntu-gcc-debug-amd64-ubsan"`. Each job takes two to three hours. The other inputs are described in the workflow file: `commit` (for a run on the base commit), `test_jobs` (the number of test processes) and `test_split` (one process per suite). On GitHub's 8 GB machine an address-sanitizer configuration completes its tests only with one process per suite: `-f configs="ubuntu-clang-release-amd64-asan" -f test_jobs=1 -f test_split=suite`, about three and a half hours. The runs of section 7.20 used these same two commands.
13. Follow-up commit (section 7.13): with the two build trees of steps 1 and 2 in place at `dd183c5` and the clone at `ca1a06f`, `build/wsl_followup.sh prep`, then `quick`, `tidy` and `full 0.0.0-dev+ca1a06f`. `build/wsl_compare_object.sh <build tree> src/libxrpl/protocol/BurnedEscrowAccounts.cpp <the file as of dd183c5>` compares the compiled code before and after.
14. Second follow-up commit (section 7.14): with both build trees at `ca1a06f` and the clone at `25b40bd`, the same four stages of `build/wsl_followup.sh`, the last as `full 0.0.0-dev+25b40bd`.
15. Third follow-up commit (section 7.15): with both build trees at `25b40bd` and the clone at `8f28b0f`, the same four stages, the last as `full 0.0.0-dev+8f28b0f`. To see the fault the commit fixes, put `src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp` as of `25b40bd` into a build tree, build, and run `./xrpld --unittest=xrpl.app.EscrowBurn`: the case "An expired credential stops a burn" fails.
16. Fourth follow-up commit (section 7.16): with both build trees at `8f28b0f` and the clone at `22a38a2`, the same four stages, the last as `full 0.0.0-dev+22a38a2`. `build/wsl_compare_object.sh <build tree> src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp <the file as of 8f28b0f>` compares the compiled code before and after.
17. Fifth follow-up commit (section 7.17): with both build trees at `22a38a2` and the clone at `52a8b31`, the same four stages, the last as `full 0.0.0-dev+52a8b31`. To see what the new condition catches, remove `&& isTesSuccess(result)` from `XRPNotCreated::finalize` in a build tree, build, and run `./xrpld --unittest=xrpl.app.EscrowBurn`: the case "XRPNotCreated allows the burn and nothing else" fails.
18. The network and randomized tests on `52a8b31` (section 7.18): steps 4 and 6 to 8 again, with `XRPLD` or `NEW` set to the `xrpld` in a build tree of step 17. The test variant is used for step 4, step 7 and the enabled run of step 8, the stock build for the others. `private-network/run_stage_52a8b31.sh <stage>` does each of them in one call; it expects the four servers at the paths named at its top.
19. The release candidate (section 7.19): `git archive` the tag `3.5.0-rc1` and the tip of `feat/escrow-burn-3.5.0-rc1` into the two files named at the top of `build/wsl_release35.sh`, then `build/wsl_release35.sh all`. It builds the unpatched server, the stock build and the test variant in turn and runs every unit test on each; about five and a half hours with two compile jobs. Then `private-network/run_stage_350rc1.sh <stage>` for each of `listed`, `mixed`, `mixed-same`, `random`, `randnet-burn`, `randnet-plain` and `run35`, one after another; about twelve hours. The computer must not sleep during a stage. `build/wsl_release35.sh tidy` then runs `clang-tidy` on the seven translation units with the compile commands of the stock build; with `TIDY_TIP=3f1d326`, and that commit's `git archive` next to the other two, it checks the follow-up commit. `build/wsl_compare_object.sh <stock build tree> src/libxrpl/protocol/BurnedEscrowAccounts.cpp <the file as of 6fc9450> <the file as of 3f1d326>` compares the compiled code. The workflows of steps 11 and 12 are set up for this base and default to `3f1d326`.
20. The second review's static checks (section 9.1): `python3 reviews/verify_review.py <documents checkout> <checkout of 25b40bd> <checkout of 4d9c957>`.

`mainnet-escrows.json` holds the escrow data copied from the main network; `fetch-mainnet-escrows.js` and `fetch-escrow-sequences.js` refresh it. `mainnet-amendments.json` holds the list of amendments enabled on the main network; `fetch-mainnet-amendments.js` refreshes it. The account evidence is reproduced by the scripts in `evidence/` (`trace-accounts.js`, `scan-ledger.js`).
