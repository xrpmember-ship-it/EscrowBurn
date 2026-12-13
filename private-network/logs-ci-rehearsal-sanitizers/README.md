# Logs of the sanitizer rehearsal

Runs of the workflow `.github/workflows/ci-rehearsal-sanitizers.yml` on 2026-11-21, on GitHub's machines. The test report, section 7.12, describes the runs and their results. Every job that was started is listed here, including the ones the machine stopped.

| Folder | Commit | Configuration | Result |
|---|---|---|---|
| `run-44902366702/ubuntu-clang-debug-amd64-ubsan` | `dd183c5` | Clang 23, Debug, undefined-behaviour sanitizer | Passed every step; 0 sanitizer reports |
| `run-44902366702/ubuntu-clang-release-amd64-asan` | `dd183c5` | Clang 23, Release, address sanitizer, two test processes | Built; the machine killed the embedded tests (exit code 137) and was then lost |
| `run-44902366702/ubuntu-gcc-release-amd64-ubsan` | `dd183c5` | GCC 15, Release, undefined-behaviour sanitizer | Not built: the machine killed the compiler at step 828 of 1,017, on an upstream test file |
| (no folder) `ubuntu-gcc-debug-amd64-asan`, in run 44902366702 | `dd183c5` | GCC 15, Debug, address sanitizer, two test processes | Built; the machine was lost during the embedded tests. GitHub kept no log of this job |
| `run-44914920119/ubuntu-clang-release-amd64-asan` | `dd183c5` | Clang 23, Release, address sanitizer, one test process | Built; the machine killed the embedded tests when its memory and swap were used up |
| `run-44914930248/ubuntu-clang-release-amd64-asan` | `4d9c957`, the base commit without the amendment | The same | The same: the machine killed the embedded tests when its memory and swap were used up |
| `run-44916381513/ubuntu-gcc-debug-amd64-ubsan` | `dd183c5` | GCC 15, Debug, undefined-behaviour sanitizer | Passed every step; 0 sanitizer reports |
| `run-44931998859/ubuntu-clang-release-amd64-asan` | `dd183c5` | Clang 23, Release, address sanitizer, one process per suite | Passed every step; 258 of 258 suites with exit code 0; no memory-error report; the same leak report from `xrpl_tests` as in the other address-sanitizer jobs |

| File | Contents |
|---|---|
| `job.log` | The complete log of the job, as GitHub recorded it: every step, with times. In the address-sanitizer jobs it also holds the free memory, printed once a minute during the embedded tests (lines starting with `MEMORY`) |
| `build.log` | Output of the build step |
| `unittest.log` | Output of `xrpld --unittest`. In the run with one process per suite it holds the output of all 258 processes, one after the other; after each comes a line starting with `SUITE-RESULT` with the exit code, and the last line, `SPLIT-TOTAL`, sums them up. That total counts three suites twice; the test report, section 7.12, explains why |
| `xrpl_tests.log`, `xrpld_tests.log` | Output of the two separate test programs |
| `server_definitions.json` | Output of `xrpld --definitions` |

A job that the machine stopped before its last steps uploaded no files; its folder then holds only `job.log`. The first Clang address-sanitizer job is such a case, and the GCC Release job has only its build log.
