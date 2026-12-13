# Logs of the sanitizer rehearsal on the release candidate

Runs of the workflow `.github/workflows/ci-rehearsal-sanitizers.yml` on 2026-12-01, on GitHub's machines, at commit `3f1d326` of the branch `feat/escrow-burn-3.5.0-rc1` (the amendment on upstream `3.5.0-rc1`). One more job ran the address-sanitizer build on the tag commit of `3.5.0-rc1` itself, `3608433`, without the amendment, to compare the leak report of `xrpl_tests`. The test report, section 7.20, describes the runs and their results. Every job that was started is listed here; none was stopped.

| Folder | Configuration | Result |
|---|---|---|
| `run-46643075135/ubuntu-clang-debug-amd64-ubsan` | Clang 23, Debug, undefined-behaviour sanitizer | Passed every step; 0 sanitizer reports |
| `run-46643075135/ubuntu-gcc-debug-amd64-ubsan` | GCC 15, Debug, undefined-behaviour sanitizer | Passed every step; 0 sanitizer reports |
| `run-46643151663/ubuntu-clang-release-amd64-asan` | Clang 23, Release, address sanitizer, one process per suite | Passed every step; 265 of 265 suites with exit code 0; no memory-error report; a leak report from `xrpl_tests` on exit, as in the first rehearsal |
| `run-46685425864/ubuntu-clang-release-amd64-asan` | The same, on `3.5.0-rc1` without the amendment | Passed every step; 264 of 264 suites with exit code 0; no memory-error report; the same leak report from `xrpl_tests` as the patched build (372 records, 3,467,026 bytes in 43,166 allocations) |

| File | Contents |
|---|---|
| `job.log` | The complete log of the job, as GitHub recorded it: every step, with times. In the address-sanitizer job it also holds the free memory, printed once a minute during the embedded tests (lines starting with `MEMORY`) |
| `build.log` | Output of the build step |
| `unittest.log` | Output of `xrpld --unittest`. In the run with one process per suite it holds the output of all 265 processes (264 without the amendment), one after the other; after each comes a line starting with `SUITE-RESULT` with the exit code, and the last line, `SPLIT-TOTAL`, sums them up. That total counts three suites twice; the test report, section 7.12, explains why |
| `xrpl_tests.log`, `xrpld_tests.log` | Output of the two separate test programs |
| `server_definitions.json` | Output of `xrpld --definitions` |

The logs of the first rehearsal, on `dd183c5` (the code on upstream `develop`), are in `../logs-ci-rehearsal-sanitizers/`.
