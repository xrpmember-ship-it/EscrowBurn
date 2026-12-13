# How the tested servers were built

These are the scripts that built every server used in the test report, as they were run. They were written for one machine (Ubuntu under WSL 2, 7.8 GB of memory, a nearly full disk), so they contain checks for free disk space that another machine does not need. `BUILD.md` in the code branch is the project's own build guide.

Set `SRC_WIN` to the path of a clone of the repository before running them. Everything is built under `~/xrpburn`.

| Script | What it does |
|---|---|
| `wsl_tools.sh` | Installs CMake 4.4.3, Conan 2.33.0 and Ninja 1.13.2 into `~/xrpburn/tools` |
| `wsl_env.sh` | Paths and the version string; sourced by the others |
| `wsl_sync.sh` | Copies the clone's working tree into the Linux filesystem |
| `wsl_conan.sh`, `wsl_conan2.sh` | Build the dependencies with Conan, Release |
| `wsl_build.sh` | Configures (`-DCMAKE_BUILD_TYPE=Release -Dxrpld=ON -Dtests=ON`) and builds the given targets |
| `wsl_build_variant.sh` | Builds the test variant and runs every unit test on it |
| `wsl_build_base.sh` | Builds the server from the upstream base commit `4d9c957`, without the amendment |
| `wsl_build_release.sh` | Builds the released server 3.4.1 from its tagged source |
| `wsl_build_stock2.sh` | Builds the stock server of the final commit: the base source plus the whole code change |
| `wsl_stock_tests.sh` | Builds the stock server of the final commit with the unit tests compiled in, and runs every unit test on it |
| `wsl_fulltest.sh`, `wsl_summary.sh` | Run every unit test (`xrpld --unittest` and `xrpl_tests`) and summarize the logs |
| `wsl_lint_setup.sh`, `wsl_lint.sh`, `wsl_lint_all.sh` | Fetch clang-format and clang-tidy and run the project's checks on the changed files |
| `wsl_levelization.sh` | Runs the project's module-dependency check |
| `wsl_ci_checks.sh`, `wsl_ci_autogen.sh` | Run the two CI jobs that need no build, `check-rename` and `check-autogen`, on the source tree of the final commit |
| `wsl_followup.sh` | For the follow-up commits `ca1a06f`, `25b40bd`, `8f28b0f`, `22a38a2` and `52a8b31`: copies the changed files into both build trees, checks their format and lint, rebuilds, and runs every unit test on both builds (test report, sections 7.13 to 7.17) |
| `wsl_release35.sh` | For the release candidate on upstream `3.5.0-rc1` (test report, section 7.19): builds the unpatched release, the stock build and the test variant from `git archive` files of the tag and of the branch tip, each with its own version string, and runs every unit test on each. Stages `keep`, `base`, `stock`, `variant`, `patched`, `all`, and `tidy`: `clang-tidy` on the seven changed translation units with the compile commands of the stock build; `TIDY_TIP=<commit>` checks the archive of another commit, and stops if it differs from the build tree in anything but those files |
| `redirect_compile_commands.py` | Used by the `tidy` stage: takes the compile commands of the named files from a build tree and points them at the same files in another source folder |
| `wsl_compare_object.sh` | Compiles the old and the new version of one source file with a build tree's own compile command and compares the object files, to show whether a change alters the compiled code. A fourth argument names the new version when it is not the file in the build tree |

The sanitizer and coverage scripts are in `private-network/logs-sanitizers-coverage/`.

The CI's two default Linux build-and-test jobs are not built by a script here. They run on GitHub's machines from the workflow `.github/workflows/ci-rehearsal.yml` at the top of this branch; the test report, section 7.11, has the results. The same holds for the CI's whole-server sanitizer builds: workflow `.github/workflows/ci-rehearsal-sanitizers.yml`, results in section 7.12.

## Inputs the scripts expect next to this folder

| File | What it is |
|---|---|
| `base-4d9c957.tar` | The source tree at upstream commit `4d9c957` (`git archive 4d9c957`) |
| `release-3.4.1.tar` | The source tree at the upstream tag `3.4.1` (`git archive 3.4.1`) |
| `final-dd183c5.tar` | The source tree at the final commit (`git archive dd183c5`) |
| `amendment.patch` | The whole code change (`git diff 4d9c957 dd183c5`); the same content as `CODE-CHANGE-dd183c5.diff` at the top of this branch |

They are not stored here because each can be produced from the repository with the command given.

## The test variant

`test-variant.patch` is the only source difference between the test variant and the committed code. It reduces the fixed memory blocks the server reserves for ledger items, so that 35 validators fit in 7.8 GB. The variant is also configured with `-Dassert=ON`. Section 3 of the test report explains why, and which tests used it.

Before the patch was written out, the built source was compared with the clone at `dd183c5`, file by file, over `include/`, `src/`, `cmake/`, `CMakeLists.txt`, `conanfile.py` and `API-CHANGELOG.md`. `include/xrpl/shamap/SHAMapItem.h` was the only file that differed.

## The servers that were tested

SHA-256 of the binaries the final commit's tests ran, after `strip`. They are kept on the test machine and are not in the repository. A rebuild will not reproduce these hashes bit for bit; they identify the files should the binaries be published.

| Server | Version it reports | SHA-256 |
|---|---|---|
| Test variant of `dd183c5` | `0.0.0-dev+dd183c5` | `0a71af3f9721d7c1382c76d9b3a6f735e5792c4a9f6afc51767a98f383231a0d` |
| Stock build of `dd183c5`, server only | `0.0.0-dev+dd183c5` | `0489bd5c50064809cb016932c92d4b5086328b1adceb15e422934be7b584b61e` |
| Stock build of `dd183c5` with the unit tests compiled in (not stripped) | `0.0.0-dev+dd183c5` | `7f71dde003dc6a6f96fcc3e39b1eb11e6a46ef7adc64b494ee7fb4ca77deff38` |
| Base, `4d9c957` | `0.0.0-base+4d9c957` | `14b4d15a8ddf6bcb971c1f5681bb3f3aeb71561ed95606beb930c43a522222b6` |
| Release 3.4.1 | `3.4.1` | `4576423849d0d4e94c9a8dc7e47d4597b40c8643b8d8df9e8ec974d99896a0f4` |

The follow-up commits `ca1a06f`, `25b40bd`, `8f28b0f`, `22a38a2` and `52a8b31` were built in the same two trees, one after the other, with the unit tests compiled in. These are not stripped. The two `52a8b31` files were moved out of the trees and are kept beside them; the trees now hold the release candidate (below). Only `8f28b0f` and `52a8b31` change the server code. The two `52a8b31` files also ran the network and randomized tests of that commit (test report, section 7.18), together with the base and release 3.4.1 files of the table above:

| Server | Version it reports | SHA-256 |
|---|---|---|
| Stock build of `ca1a06f` with the unit tests compiled in | `0.0.0-dev+ca1a06f` | `1f828f7b344408c8cf903ca45d09841963f8fb5c25c149b072d171ed256a7b11` |
| Test variant of `ca1a06f` | `0.0.0-dev+ca1a06f` | `ea3c9ddfb36850c523edc580b6067aff69c8dac1fc871ba494312a217cc8da97` |
| Stock build of `25b40bd` with the unit tests compiled in | `0.0.0-dev+25b40bd` | `832358c5b26d94aadd9460ffd28a4c9ab6642f8cd09af05c5a772bcbb8c2d48f` |
| Test variant of `25b40bd` | `0.0.0-dev+25b40bd` | `ce98f6580fe2d95ad59365f5eb7749fbf5110365d11c4ed5c9b2a97418f29c55` |
| Stock build of `8f28b0f` with the unit tests compiled in | `0.0.0-dev+8f28b0f` | `f8a5a63ed7a6c9059f4d5c2284140a7e177683d1556fa6d7fbfc32155bb4d016` |
| Test variant of `8f28b0f` | `0.0.0-dev+8f28b0f` | `9fcf1a5014b20f9a097da605e06921e4d4c187fe19e0e07aeb94e751135ed182` |
| Stock build of `22a38a2` with the unit tests compiled in | `0.0.0-dev+22a38a2` | `1151514418d1a83f8dba55db44b69336907a4d95e4b14cc6b69b32b61eb3eadc` |
| Test variant of `22a38a2` | `0.0.0-dev+22a38a2` | `c91e0740cb670fcb6eca9fd3f8bc02a2ceaa2e7efbd8dab34e6517c4b6623c5c` |
| Stock build of `52a8b31` with the unit tests compiled in | `0.0.0-dev+52a8b31` | `6aad68f3dcc21d904da4afe0ed18b1117caaea006568c535d4c392455d57947c` |
| Test variant of `52a8b31` | `0.0.0-dev+52a8b31` | `b4bccc8ad61caa865a911c30ffd9b26c7a42b4067e001bd14666f4db7b74d4c6` |

The release candidate, the code on upstream `3.5.0-rc1` at commit `6fc9450` of branch `feat/escrow-burn-3.5.0-rc1`, was built with `wsl_release35.sh` on 2026-11-25 (test report, section 7.19). The branch's tip, `3f1d326`, differs from `6fc9450` by one comment and gives the same object code; no server was built from it. The first file was replaced in its build tree by the stock build; its stripped copy is the second. Release 3.4.1 is the file of the first table.

| Server | Version it reports | SHA-256 |
|---|---|---|
| Upstream `3.5.0-rc1` without the amendment, with the unit tests compiled in | `3.5.0-rc1` | `13e649724a3eba44dbbfdd27114d07ec54f095852c6dce14458a9991cf717eb6` |
| The same after `strip` | `3.5.0-rc1` | `d56d3ecacf559f0bbbf62bc32a1b3c39574ff55abb49a1d0a074bec3c19d15cf` |
| Stock build of `6fc9450` with the unit tests compiled in | `3.5.0-rc1+escrowburn.6fc9450` | `3dea28ca5057c90f7954c7165289c8c0b5bd140ab060bb3d19d1404f51e7077e` |
| Test variant of `6fc9450` | `3.5.0-rc1+escrowburn.6fc9450` | `153a85ac6b3ad865bbe50874e3273c956d8aa5d275497acad2deddc7cfc12a44` |
