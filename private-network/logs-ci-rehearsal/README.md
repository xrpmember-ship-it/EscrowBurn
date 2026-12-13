# Logs of the CI rehearsal

Run 44877103557 of the workflow `.github/workflows/ci-rehearsal.yml`, on 2026-11-21, at the final commit `dd183c5` of the code branch. Both jobs passed every step. The test report, section 7.11, describes the run and its results.

| File | Contents |
|---|---|
| `<job>/job.log` | The complete log of the job, as GitHub recorded it: every step, with times |
| `<job>/build.log` | Output of the build step |
| `<job>/unittest.log` | Output of `xrpld --unittest` |
| `<job>/xrpl_tests.log`, `<job>/xrpld_tests.log` | Output of the two separate test programs |
| `<job>/server_definitions.json` | Output of `xrpld --definitions` |
| `ubuntu-gcc-debug-amd64-coverage/coverage.xml.gz` | The coverage report of the whole code base (Cobertura format), compressed |
| `coverage-of-added-lines.txt` | Coverage of the lines the amendment added, taken from that report |
| `coverage_of_added_lines.py` | The script that made it |

The two jobs are `ubuntu-clang-release-amd64` and `ubuntu-gcc-debug-amd64-coverage`.
