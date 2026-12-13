# Logs of the CI rehearsal on the release candidate

Run 46641920171 of the workflow `.github/workflows/ci-rehearsal.yml`, on 2026-12-01, at commit `3f1d326` of the branch `feat/escrow-burn-3.5.0-rc1` (the amendment on upstream `3.5.0-rc1`). Both jobs passed every step. The test report, section 7.20, describes the run and its results.

| File | Contents |
|---|---|
| `<job>/job.log` | The complete log of the job, as GitHub recorded it: every step, with times |
| `<job>/build.log` | Output of the build step |
| `<job>/unittest.log` | Output of `xrpld --unittest` |
| `<job>/xrpl_tests.log`, `<job>/xrpld_tests.log` | Output of the two separate test programs |
| `<job>/server_definitions.json` | Output of `xrpld --definitions` |
| `ubuntu-gcc-debug-amd64-coverage/coverage.xml.gz` | The coverage report of the whole code base (Cobertura format), compressed |
| `coverage-of-added-lines.txt` | Coverage of the lines the amendment added, taken from that report |

The two jobs are `ubuntu-clang-release-amd64` and `ubuntu-gcc-debug-amd64-coverage`.

`coverage-of-added-lines.txt` was made with the script of the first rehearsal, `../logs-ci-rehearsal/coverage_of_added_lines.py`, as `python coverage_of_added_lines.py coverage.xml <clone> 3.5.0-rc1 3f1d326d62a61d17d028657ad0334d043e6f07cd`.

The logs of the first rehearsal, on `dd183c5` (the code on upstream `develop`), are in `../logs-ci-rehearsal/`.
