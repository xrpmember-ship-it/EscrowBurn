# EscrowBurn test report, appendix: randomized test on 3.5.0, three builds

Generated from `private-network/results-random-350-1cb8ea4.json` by `private-network/random-results-to-markdown.js`. Run of 2026-12-13, 07:24 to 08:30 UTC. Section 7.21 of the test report describes it; section 6.7 describes the method.

Builds: `3.5.0+escrowburn.1cb8ea4` is the stock build of the release, upstream `3.5.0` plus the amendment at commit `1cb8ea4`. `3.5.0` is a build of the same upstream tag without the amendment, and `3.4.1` is the released server built from its tagged source; neither contains the amendment.

For each of 100 seeds a random starting ledger and a random sequence of transactions were generated and run four times on a standalone server: with the amendment enabled; with it not enabled; and with it not enabled on each of the two builds that do not contain it.

Result: **pass**. 400 runs, 600,346 transactions in 285,300 ledgers. Runs that failed: 0. Results that differ from the model: 0. Audit problems: 0.

## A. Runs by kind

| Kind of run | Build | Runs | Transactions | XRP burned | Passed |
|---|---|---|---|---|---|
| Amendment enabled | `3.5.0+escrowburn.1cb8ea4` | 100 | 150,094 | 2,337,810.062361 | 100 |
| Amendment not enabled | `3.4.1` | 100 | 150,084 | 0.000000 | 100 |
| Amendment not enabled | `3.5.0` | 100 | 150,084 | 0.000000 | 100 |
| Amendment not enabled | `3.5.0+escrowburn.1cb8ea4` | 100 | 150,084 | 0.000000 | 100 |

Runs with the amendment not enabled, compared between the builds (same starting ledger, same transactions): 100 seeds, each run on 3 builds; same result for every transaction in 100; same final ledger state in 100.

Identical malformed transactions sent twice, which a server answers the second time from its cache: 0.

## B. Transaction results

Every result below is both what the server returned and what the model expected.

| Transaction | Result | Amendment enabled | Amendment not enabled (all builds together) |
|---|---|---|---|
| EscrowCancel | `tecNO_PERMISSION` | 17,387 | 49,533 |
| EscrowCancel | `tecNO_TARGET` | 3,259 | 9,609 |
| EscrowCancel | `tesSUCCESS` | 768 | 5,319 |
| EscrowCreate | `tecNO_DST` | 1,319 | 3,954 |
| EscrowCreate | `temBAD_EXPIRATION` | 2,159 | 6,348 |
| EscrowCreate | `temMALFORMED` | 720 | 2,259 |
| EscrowCreate | `tesSUCCESS` | 24,327 | 72,435 |
| AccountSet (deposit authorization on or off) | `tesSUCCESS` | 8,517 | 25,722 |
| EscrowFinish | `tecCRYPTOCONDITION_ERROR` | 5,244 | 7,461 |
| EscrowFinish | `tecNO_DST` | 954 | 6,183 |
| EscrowFinish | `tecNO_PERMISSION` | 30,441 | 144,021 |
| EscrowFinish | `tecNO_TARGET` | 11,727 | 31,119 |
| EscrowFinish | `temMALFORMED` | 2,719 | 8,472 |
| EscrowFinish | `tesSUCCESS` | 23,607 | 26,487 |
| Payment | `tecNO_PERMISSION` | 1,161 | 3,693 |
| Payment | `tesSUCCESS` | 15,785 | 47,637 |

## C. Every run

| Seed | Kind | Build | Transactions | Ledgers | XRP burned | Escrows left | Differences from the model | Audit problems | Result |
|---|---|---|---|---|---|---|---|---|---|
| 1 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 715 | 23,207.561208 | 233 | 0 | 0 | pass |
| 1 | not enabled | `3.4.1` | 1500 | 732 | 0.000000 | 381 | 0 | 0 | pass |
| 1 | not enabled | `3.5.0` | 1500 | 732 | 0.000000 | 381 | 0 | 0 | pass |
| 1 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 732 | 0.000000 | 381 | 0 | 0 | pass |
| 2 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 674 | 22,683.379174 | 286 | 0 | 0 | pass |
| 2 | not enabled | `3.4.1` | 1500 | 710 | 0.000000 | 405 | 0 | 0 | pass |
| 2 | not enabled | `3.5.0` | 1500 | 710 | 0.000000 | 405 | 0 | 0 | pass |
| 2 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 710 | 0.000000 | 405 | 0 | 0 | pass |
| 3 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 696 | 23,141.663846 | 245 | 0 | 0 | pass |
| 3 | not enabled | `3.4.1` | 1500 | 682 | 0.000000 | 379 | 0 | 0 | pass |
| 3 | not enabled | `3.5.0` | 1500 | 682 | 0.000000 | 379 | 0 | 0 | pass |
| 3 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 682 | 0.000000 | 379 | 0 | 0 | pass |
| 4 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 727 | 25,013.921782 | 299 | 0 | 0 | pass |
| 4 | not enabled | `3.4.1` | 1502 | 735 | 0.000000 | 404 | 0 | 0 | pass |
| 4 | not enabled | `3.5.0` | 1502 | 735 | 0.000000 | 404 | 0 | 0 | pass |
| 4 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 735 | 0.000000 | 404 | 0 | 0 | pass |
| 5 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 717 | 22,655.370993 | 249 | 0 | 0 | pass |
| 5 | not enabled | `3.4.1` | 1501 | 716 | 0.000000 | 375 | 0 | 0 | pass |
| 5 | not enabled | `3.5.0` | 1501 | 716 | 0.000000 | 375 | 0 | 0 | pass |
| 5 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 716 | 0.000000 | 375 | 0 | 0 | pass |
| 6 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 704 | 33,187.646378 | 251 | 0 | 0 | pass |
| 6 | not enabled | `3.4.1` | 1500 | 715 | 0.000000 | 418 | 0 | 0 | pass |
| 6 | not enabled | `3.5.0` | 1500 | 715 | 0.000000 | 418 | 0 | 0 | pass |
| 6 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 715 | 0.000000 | 418 | 0 | 0 | pass |
| 7 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 703 | 27,213.671048 | 254 | 0 | 0 | pass |
| 7 | not enabled | `3.4.1` | 1501 | 692 | 0.000000 | 386 | 0 | 0 | pass |
| 7 | not enabled | `3.5.0` | 1501 | 692 | 0.000000 | 386 | 0 | 0 | pass |
| 7 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 692 | 0.000000 | 386 | 0 | 0 | pass |
| 8 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 738 | 21,544.133455 | 285 | 0 | 0 | pass |
| 8 | not enabled | `3.4.1` | 1500 | 716 | 0.000000 | 420 | 0 | 0 | pass |
| 8 | not enabled | `3.5.0` | 1500 | 716 | 0.000000 | 420 | 0 | 0 | pass |
| 8 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 716 | 0.000000 | 420 | 0 | 0 | pass |
| 9 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 715 | 23,935.550304 | 249 | 0 | 0 | pass |
| 9 | not enabled | `3.4.1` | 1501 | 726 | 0.000000 | 416 | 0 | 0 | pass |
| 9 | not enabled | `3.5.0` | 1501 | 726 | 0.000000 | 416 | 0 | 0 | pass |
| 9 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 726 | 0.000000 | 416 | 0 | 0 | pass |
| 10 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1504 | 705 | 19,896.621365 | 246 | 0 | 0 | pass |
| 10 | not enabled | `3.4.1` | 1500 | 726 | 0.000000 | 392 | 0 | 0 | pass |
| 10 | not enabled | `3.5.0` | 1500 | 726 | 0.000000 | 392 | 0 | 0 | pass |
| 10 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 726 | 0.000000 | 392 | 0 | 0 | pass |
| 11 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 703 | 21,040.517353 | 214 | 0 | 0 | pass |
| 11 | not enabled | `3.4.1` | 1502 | 696 | 0.000000 | 375 | 0 | 0 | pass |
| 11 | not enabled | `3.5.0` | 1502 | 696 | 0.000000 | 375 | 0 | 0 | pass |
| 11 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 696 | 0.000000 | 375 | 0 | 0 | pass |
| 12 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 707 | 29,418.769457 | 262 | 0 | 0 | pass |
| 12 | not enabled | `3.4.1` | 1501 | 702 | 0.000000 | 428 | 0 | 0 | pass |
| 12 | not enabled | `3.5.0` | 1501 | 702 | 0.000000 | 428 | 0 | 0 | pass |
| 12 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 702 | 0.000000 | 428 | 0 | 0 | pass |
| 13 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 722 | 28,322.476770 | 234 | 0 | 0 | pass |
| 13 | not enabled | `3.4.1` | 1500 | 744 | 0.000000 | 409 | 0 | 0 | pass |
| 13 | not enabled | `3.5.0` | 1500 | 744 | 0.000000 | 409 | 0 | 0 | pass |
| 13 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 744 | 0.000000 | 409 | 0 | 0 | pass |
| 14 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 708 | 29,233.602911 | 267 | 0 | 0 | pass |
| 14 | not enabled | `3.4.1` | 1500 | 723 | 0.000000 | 403 | 0 | 0 | pass |
| 14 | not enabled | `3.5.0` | 1500 | 723 | 0.000000 | 403 | 0 | 0 | pass |
| 14 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 723 | 0.000000 | 403 | 0 | 0 | pass |
| 15 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 716 | 27,551.172223 | 265 | 0 | 0 | pass |
| 15 | not enabled | `3.4.1` | 1500 | 712 | 0.000000 | 380 | 0 | 0 | pass |
| 15 | not enabled | `3.5.0` | 1500 | 712 | 0.000000 | 380 | 0 | 0 | pass |
| 15 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 712 | 0.000000 | 380 | 0 | 0 | pass |
| 16 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 710 | 24,816.595851 | 253 | 0 | 0 | pass |
| 16 | not enabled | `3.4.1` | 1500 | 712 | 0.000000 | 413 | 0 | 0 | pass |
| 16 | not enabled | `3.5.0` | 1500 | 712 | 0.000000 | 413 | 0 | 0 | pass |
| 16 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 712 | 0.000000 | 413 | 0 | 0 | pass |
| 17 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 739 | 27,050.761821 | 271 | 0 | 0 | pass |
| 17 | not enabled | `3.4.1` | 1500 | 717 | 0.000000 | 419 | 0 | 0 | pass |
| 17 | not enabled | `3.5.0` | 1500 | 717 | 0.000000 | 419 | 0 | 0 | pass |
| 17 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 717 | 0.000000 | 419 | 0 | 0 | pass |
| 18 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 714 | 17,426.035829 | 249 | 0 | 0 | pass |
| 18 | not enabled | `3.4.1` | 1500 | 689 | 0.000000 | 414 | 0 | 0 | pass |
| 18 | not enabled | `3.5.0` | 1500 | 689 | 0.000000 | 414 | 0 | 0 | pass |
| 18 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 689 | 0.000000 | 414 | 0 | 0 | pass |
| 19 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 711 | 30,284.661597 | 231 | 0 | 0 | pass |
| 19 | not enabled | `3.4.1` | 1501 | 698 | 0.000000 | 377 | 0 | 0 | pass |
| 19 | not enabled | `3.5.0` | 1501 | 698 | 0.000000 | 377 | 0 | 0 | pass |
| 19 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 698 | 0.000000 | 377 | 0 | 0 | pass |
| 20 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 726 | 24,091.521210 | 284 | 0 | 0 | pass |
| 20 | not enabled | `3.4.1` | 1500 | 715 | 0.000000 | 433 | 0 | 0 | pass |
| 20 | not enabled | `3.5.0` | 1500 | 715 | 0.000000 | 433 | 0 | 0 | pass |
| 20 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 715 | 0.000000 | 433 | 0 | 0 | pass |
| 21 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 738 | 25,682.724328 | 298 | 0 | 0 | pass |
| 21 | not enabled | `3.4.1` | 1500 | 733 | 0.000000 | 415 | 0 | 0 | pass |
| 21 | not enabled | `3.5.0` | 1500 | 733 | 0.000000 | 415 | 0 | 0 | pass |
| 21 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 733 | 0.000000 | 415 | 0 | 0 | pass |
| 22 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 719 | 27,826.400273 | 256 | 0 | 0 | pass |
| 22 | not enabled | `3.4.1` | 1501 | 711 | 0.000000 | 412 | 0 | 0 | pass |
| 22 | not enabled | `3.5.0` | 1501 | 711 | 0.000000 | 412 | 0 | 0 | pass |
| 22 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 711 | 0.000000 | 412 | 0 | 0 | pass |
| 23 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 723 | 21,647.204199 | 245 | 0 | 0 | pass |
| 23 | not enabled | `3.4.1` | 1500 | 729 | 0.000000 | 380 | 0 | 0 | pass |
| 23 | not enabled | `3.5.0` | 1500 | 729 | 0.000000 | 380 | 0 | 0 | pass |
| 23 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 729 | 0.000000 | 380 | 0 | 0 | pass |
| 24 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 747 | 23,109.434789 | 276 | 0 | 0 | pass |
| 24 | not enabled | `3.4.1` | 1500 | 718 | 0.000000 | 374 | 0 | 0 | pass |
| 24 | not enabled | `3.5.0` | 1500 | 718 | 0.000000 | 374 | 0 | 0 | pass |
| 24 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 718 | 0.000000 | 374 | 0 | 0 | pass |
| 25 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 726 | 20,977.300771 | 258 | 0 | 0 | pass |
| 25 | not enabled | `3.4.1` | 1501 | 719 | 0.000000 | 363 | 0 | 0 | pass |
| 25 | not enabled | `3.5.0` | 1501 | 719 | 0.000000 | 363 | 0 | 0 | pass |
| 25 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 719 | 0.000000 | 363 | 0 | 0 | pass |
| 26 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 716 | 28,618.021143 | 236 | 0 | 0 | pass |
| 26 | not enabled | `3.4.1` | 1501 | 713 | 0.000000 | 366 | 0 | 0 | pass |
| 26 | not enabled | `3.5.0` | 1501 | 713 | 0.000000 | 366 | 0 | 0 | pass |
| 26 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 713 | 0.000000 | 366 | 0 | 0 | pass |
| 27 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 718 | 21,017.877504 | 296 | 0 | 0 | pass |
| 27 | not enabled | `3.4.1` | 1501 | 731 | 0.000000 | 441 | 0 | 0 | pass |
| 27 | not enabled | `3.5.0` | 1501 | 731 | 0.000000 | 441 | 0 | 0 | pass |
| 27 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 731 | 0.000000 | 441 | 0 | 0 | pass |
| 28 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 713 | 19,559.618388 | 249 | 0 | 0 | pass |
| 28 | not enabled | `3.4.1` | 1500 | 717 | 0.000000 | 390 | 0 | 0 | pass |
| 28 | not enabled | `3.5.0` | 1500 | 717 | 0.000000 | 390 | 0 | 0 | pass |
| 28 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 717 | 0.000000 | 390 | 0 | 0 | pass |
| 29 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 701 | 23,082.747749 | 260 | 0 | 0 | pass |
| 29 | not enabled | `3.4.1` | 1500 | 717 | 0.000000 | 373 | 0 | 0 | pass |
| 29 | not enabled | `3.5.0` | 1500 | 717 | 0.000000 | 373 | 0 | 0 | pass |
| 29 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 717 | 0.000000 | 373 | 0 | 0 | pass |
| 30 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 702 | 18,267.815502 | 283 | 0 | 0 | pass |
| 30 | not enabled | `3.4.1` | 1501 | 719 | 0.000000 | 414 | 0 | 0 | pass |
| 30 | not enabled | `3.5.0` | 1501 | 719 | 0.000000 | 414 | 0 | 0 | pass |
| 30 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 719 | 0.000000 | 414 | 0 | 0 | pass |
| 31 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 719 | 21,334.832791 | 260 | 0 | 0 | pass |
| 31 | not enabled | `3.4.1` | 1500 | 728 | 0.000000 | 414 | 0 | 0 | pass |
| 31 | not enabled | `3.5.0` | 1500 | 728 | 0.000000 | 414 | 0 | 0 | pass |
| 31 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 728 | 0.000000 | 414 | 0 | 0 | pass |
| 32 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 692 | 19,958.264225 | 254 | 0 | 0 | pass |
| 32 | not enabled | `3.4.1` | 1500 | 698 | 0.000000 | 378 | 0 | 0 | pass |
| 32 | not enabled | `3.5.0` | 1500 | 698 | 0.000000 | 378 | 0 | 0 | pass |
| 32 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 698 | 0.000000 | 378 | 0 | 0 | pass |
| 33 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 729 | 21,560.949786 | 259 | 0 | 0 | pass |
| 33 | not enabled | `3.4.1` | 1501 | 711 | 0.000000 | 363 | 0 | 0 | pass |
| 33 | not enabled | `3.5.0` | 1501 | 711 | 0.000000 | 363 | 0 | 0 | pass |
| 33 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 711 | 0.000000 | 363 | 0 | 0 | pass |
| 34 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 719 | 19,244.158563 | 251 | 0 | 0 | pass |
| 34 | not enabled | `3.4.1` | 1500 | 720 | 0.000000 | 433 | 0 | 0 | pass |
| 34 | not enabled | `3.5.0` | 1500 | 720 | 0.000000 | 433 | 0 | 0 | pass |
| 34 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 720 | 0.000000 | 433 | 0 | 0 | pass |
| 35 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 744 | 26,289.306599 | 249 | 0 | 0 | pass |
| 35 | not enabled | `3.4.1` | 1501 | 726 | 0.000000 | 331 | 0 | 0 | pass |
| 35 | not enabled | `3.5.0` | 1501 | 726 | 0.000000 | 331 | 0 | 0 | pass |
| 35 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 726 | 0.000000 | 331 | 0 | 0 | pass |
| 36 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 734 | 23,165.657793 | 262 | 0 | 0 | pass |
| 36 | not enabled | `3.4.1` | 1500 | 721 | 0.000000 | 384 | 0 | 0 | pass |
| 36 | not enabled | `3.5.0` | 1500 | 721 | 0.000000 | 384 | 0 | 0 | pass |
| 36 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 721 | 0.000000 | 384 | 0 | 0 | pass |
| 37 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 699 | 22,688.398446 | 260 | 0 | 0 | pass |
| 37 | not enabled | `3.4.1` | 1501 | 717 | 0.000000 | 384 | 0 | 0 | pass |
| 37 | not enabled | `3.5.0` | 1501 | 717 | 0.000000 | 384 | 0 | 0 | pass |
| 37 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 717 | 0.000000 | 384 | 0 | 0 | pass |
| 38 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 717 | 28,400.805884 | 264 | 0 | 0 | pass |
| 38 | not enabled | `3.4.1` | 1500 | 717 | 0.000000 | 433 | 0 | 0 | pass |
| 38 | not enabled | `3.5.0` | 1500 | 717 | 0.000000 | 433 | 0 | 0 | pass |
| 38 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 717 | 0.000000 | 433 | 0 | 0 | pass |
| 39 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 693 | 29,121.423089 | 263 | 0 | 0 | pass |
| 39 | not enabled | `3.4.1` | 1502 | 687 | 0.000000 | 401 | 0 | 0 | pass |
| 39 | not enabled | `3.5.0` | 1502 | 687 | 0.000000 | 401 | 0 | 0 | pass |
| 39 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 687 | 0.000000 | 401 | 0 | 0 | pass |
| 40 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 701 | 22,083.229650 | 235 | 0 | 0 | pass |
| 40 | not enabled | `3.4.1` | 1500 | 710 | 0.000000 | 421 | 0 | 0 | pass |
| 40 | not enabled | `3.5.0` | 1500 | 710 | 0.000000 | 421 | 0 | 0 | pass |
| 40 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 710 | 0.000000 | 421 | 0 | 0 | pass |
| 41 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 729 | 26,133.140323 | 266 | 0 | 0 | pass |
| 41 | not enabled | `3.4.1` | 1501 | 715 | 0.000000 | 413 | 0 | 0 | pass |
| 41 | not enabled | `3.5.0` | 1501 | 715 | 0.000000 | 413 | 0 | 0 | pass |
| 41 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 715 | 0.000000 | 413 | 0 | 0 | pass |
| 42 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 712 | 26,798.473700 | 234 | 0 | 0 | pass |
| 42 | not enabled | `3.4.1` | 1503 | 708 | 0.000000 | 399 | 0 | 0 | pass |
| 42 | not enabled | `3.5.0` | 1503 | 708 | 0.000000 | 399 | 0 | 0 | pass |
| 42 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 708 | 0.000000 | 399 | 0 | 0 | pass |
| 43 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 712 | 23,897.448116 | 264 | 0 | 0 | pass |
| 43 | not enabled | `3.4.1` | 1503 | 715 | 0.000000 | 405 | 0 | 0 | pass |
| 43 | not enabled | `3.5.0` | 1503 | 715 | 0.000000 | 405 | 0 | 0 | pass |
| 43 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 715 | 0.000000 | 405 | 0 | 0 | pass |
| 44 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 704 | 21,487.859052 | 290 | 0 | 0 | pass |
| 44 | not enabled | `3.4.1` | 1503 | 713 | 0.000000 | 391 | 0 | 0 | pass |
| 44 | not enabled | `3.5.0` | 1503 | 713 | 0.000000 | 391 | 0 | 0 | pass |
| 44 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 713 | 0.000000 | 391 | 0 | 0 | pass |
| 45 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 696 | 20,091.894701 | 265 | 0 | 0 | pass |
| 45 | not enabled | `3.4.1` | 1503 | 709 | 0.000000 | 384 | 0 | 0 | pass |
| 45 | not enabled | `3.5.0` | 1503 | 709 | 0.000000 | 384 | 0 | 0 | pass |
| 45 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 709 | 0.000000 | 384 | 0 | 0 | pass |
| 46 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 734 | 23,775.570823 | 292 | 0 | 0 | pass |
| 46 | not enabled | `3.4.1` | 1500 | 698 | 0.000000 | 413 | 0 | 0 | pass |
| 46 | not enabled | `3.5.0` | 1500 | 698 | 0.000000 | 413 | 0 | 0 | pass |
| 46 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 698 | 0.000000 | 413 | 0 | 0 | pass |
| 47 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 719 | 24,884.441797 | 246 | 0 | 0 | pass |
| 47 | not enabled | `3.4.1` | 1501 | 689 | 0.000000 | 361 | 0 | 0 | pass |
| 47 | not enabled | `3.5.0` | 1501 | 689 | 0.000000 | 361 | 0 | 0 | pass |
| 47 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 689 | 0.000000 | 361 | 0 | 0 | pass |
| 48 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 730 | 19,929.725233 | 250 | 0 | 0 | pass |
| 48 | not enabled | `3.4.1` | 1500 | 710 | 0.000000 | 340 | 0 | 0 | pass |
| 48 | not enabled | `3.5.0` | 1500 | 710 | 0.000000 | 340 | 0 | 0 | pass |
| 48 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 710 | 0.000000 | 340 | 0 | 0 | pass |
| 49 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 700 | 19,089.368587 | 261 | 0 | 0 | pass |
| 49 | not enabled | `3.4.1` | 1500 | 690 | 0.000000 | 400 | 0 | 0 | pass |
| 49 | not enabled | `3.5.0` | 1500 | 690 | 0.000000 | 400 | 0 | 0 | pass |
| 49 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 690 | 0.000000 | 400 | 0 | 0 | pass |
| 50 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 700 | 22,732.407404 | 253 | 0 | 0 | pass |
| 50 | not enabled | `3.4.1` | 1502 | 722 | 0.000000 | 414 | 0 | 0 | pass |
| 50 | not enabled | `3.5.0` | 1502 | 722 | 0.000000 | 414 | 0 | 0 | pass |
| 50 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 722 | 0.000000 | 414 | 0 | 0 | pass |
| 51 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 696 | 20,556.853382 | 255 | 0 | 0 | pass |
| 51 | not enabled | `3.4.1` | 1500 | 698 | 0.000000 | 402 | 0 | 0 | pass |
| 51 | not enabled | `3.5.0` | 1500 | 698 | 0.000000 | 402 | 0 | 0 | pass |
| 51 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 698 | 0.000000 | 402 | 0 | 0 | pass |
| 52 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 717 | 20,159.883980 | 278 | 0 | 0 | pass |
| 52 | not enabled | `3.4.1` | 1500 | 711 | 0.000000 | 403 | 0 | 0 | pass |
| 52 | not enabled | `3.5.0` | 1500 | 711 | 0.000000 | 403 | 0 | 0 | pass |
| 52 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 711 | 0.000000 | 403 | 0 | 0 | pass |
| 53 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 720 | 16,400.740694 | 251 | 0 | 0 | pass |
| 53 | not enabled | `3.4.1` | 1501 | 739 | 0.000000 | 398 | 0 | 0 | pass |
| 53 | not enabled | `3.5.0` | 1501 | 739 | 0.000000 | 398 | 0 | 0 | pass |
| 53 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 739 | 0.000000 | 398 | 0 | 0 | pass |
| 54 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 722 | 29,320.800607 | 225 | 0 | 0 | pass |
| 54 | not enabled | `3.4.1` | 1501 | 693 | 0.000000 | 368 | 0 | 0 | pass |
| 54 | not enabled | `3.5.0` | 1501 | 693 | 0.000000 | 368 | 0 | 0 | pass |
| 54 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 693 | 0.000000 | 368 | 0 | 0 | pass |
| 55 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 711 | 17,935.915513 | 268 | 0 | 0 | pass |
| 55 | not enabled | `3.4.1` | 1503 | 702 | 0.000000 | 408 | 0 | 0 | pass |
| 55 | not enabled | `3.5.0` | 1503 | 702 | 0.000000 | 408 | 0 | 0 | pass |
| 55 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 702 | 0.000000 | 408 | 0 | 0 | pass |
| 56 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 725 | 24,732.653434 | 251 | 0 | 0 | pass |
| 56 | not enabled | `3.4.1` | 1500 | 719 | 0.000000 | 372 | 0 | 0 | pass |
| 56 | not enabled | `3.5.0` | 1500 | 719 | 0.000000 | 372 | 0 | 0 | pass |
| 56 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 719 | 0.000000 | 372 | 0 | 0 | pass |
| 57 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 703 | 13,051.448421 | 288 | 0 | 0 | pass |
| 57 | not enabled | `3.4.1` | 1500 | 709 | 0.000000 | 401 | 0 | 0 | pass |
| 57 | not enabled | `3.5.0` | 1500 | 709 | 0.000000 | 401 | 0 | 0 | pass |
| 57 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 709 | 0.000000 | 401 | 0 | 0 | pass |
| 58 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 703 | 25,683.633495 | 237 | 0 | 0 | pass |
| 58 | not enabled | `3.4.1` | 1504 | 702 | 0.000000 | 373 | 0 | 0 | pass |
| 58 | not enabled | `3.5.0` | 1504 | 702 | 0.000000 | 373 | 0 | 0 | pass |
| 58 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1504 | 702 | 0.000000 | 373 | 0 | 0 | pass |
| 59 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 710 | 21,999.223059 | 232 | 0 | 0 | pass |
| 59 | not enabled | `3.4.1` | 1500 | 704 | 0.000000 | 391 | 0 | 0 | pass |
| 59 | not enabled | `3.5.0` | 1500 | 704 | 0.000000 | 391 | 0 | 0 | pass |
| 59 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 704 | 0.000000 | 391 | 0 | 0 | pass |
| 60 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 730 | 28,025.241372 | 246 | 0 | 0 | pass |
| 60 | not enabled | `3.4.1` | 1501 | 713 | 0.000000 | 390 | 0 | 0 | pass |
| 60 | not enabled | `3.5.0` | 1501 | 713 | 0.000000 | 390 | 0 | 0 | pass |
| 60 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 713 | 0.000000 | 390 | 0 | 0 | pass |
| 61 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 727 | 19,170.444801 | 283 | 0 | 0 | pass |
| 61 | not enabled | `3.4.1` | 1501 | 714 | 0.000000 | 387 | 0 | 0 | pass |
| 61 | not enabled | `3.5.0` | 1501 | 714 | 0.000000 | 387 | 0 | 0 | pass |
| 61 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 714 | 0.000000 | 387 | 0 | 0 | pass |
| 62 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 716 | 22,459.030874 | 255 | 0 | 0 | pass |
| 62 | not enabled | `3.4.1` | 1502 | 686 | 0.000000 | 407 | 0 | 0 | pass |
| 62 | not enabled | `3.5.0` | 1502 | 686 | 0.000000 | 407 | 0 | 0 | pass |
| 62 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 686 | 0.000000 | 407 | 0 | 0 | pass |
| 63 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 699 | 24,235.501553 | 246 | 0 | 0 | pass |
| 63 | not enabled | `3.4.1` | 1501 | 723 | 0.000000 | 396 | 0 | 0 | pass |
| 63 | not enabled | `3.5.0` | 1501 | 723 | 0.000000 | 396 | 0 | 0 | pass |
| 63 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 723 | 0.000000 | 396 | 0 | 0 | pass |
| 64 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 723 | 25,738.935935 | 268 | 0 | 0 | pass |
| 64 | not enabled | `3.4.1` | 1502 | 715 | 0.000000 | 398 | 0 | 0 | pass |
| 64 | not enabled | `3.5.0` | 1502 | 715 | 0.000000 | 398 | 0 | 0 | pass |
| 64 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 715 | 0.000000 | 398 | 0 | 0 | pass |
| 65 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 736 | 24,426.140706 | 286 | 0 | 0 | pass |
| 65 | not enabled | `3.4.1` | 1501 | 716 | 0.000000 | 430 | 0 | 0 | pass |
| 65 | not enabled | `3.5.0` | 1501 | 716 | 0.000000 | 430 | 0 | 0 | pass |
| 65 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 716 | 0.000000 | 430 | 0 | 0 | pass |
| 66 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 711 | 28,351.884293 | 253 | 0 | 0 | pass |
| 66 | not enabled | `3.4.1` | 1500 | 707 | 0.000000 | 419 | 0 | 0 | pass |
| 66 | not enabled | `3.5.0` | 1500 | 707 | 0.000000 | 419 | 0 | 0 | pass |
| 66 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 707 | 0.000000 | 419 | 0 | 0 | pass |
| 67 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 705 | 23,199.444391 | 275 | 0 | 0 | pass |
| 67 | not enabled | `3.4.1` | 1500 | 720 | 0.000000 | 391 | 0 | 0 | pass |
| 67 | not enabled | `3.5.0` | 1500 | 720 | 0.000000 | 391 | 0 | 0 | pass |
| 67 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 720 | 0.000000 | 391 | 0 | 0 | pass |
| 68 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 691 | 20,451.089818 | 262 | 0 | 0 | pass |
| 68 | not enabled | `3.4.1` | 1502 | 726 | 0.000000 | 402 | 0 | 0 | pass |
| 68 | not enabled | `3.5.0` | 1502 | 726 | 0.000000 | 402 | 0 | 0 | pass |
| 68 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 726 | 0.000000 | 402 | 0 | 0 | pass |
| 69 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 691 | 30,284.708732 | 244 | 0 | 0 | pass |
| 69 | not enabled | `3.4.1` | 1500 | 685 | 0.000000 | 389 | 0 | 0 | pass |
| 69 | not enabled | `3.5.0` | 1500 | 685 | 0.000000 | 389 | 0 | 0 | pass |
| 69 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 685 | 0.000000 | 389 | 0 | 0 | pass |
| 70 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 728 | 25,926.772026 | 258 | 0 | 0 | pass |
| 70 | not enabled | `3.4.1` | 1500 | 728 | 0.000000 | 403 | 0 | 0 | pass |
| 70 | not enabled | `3.5.0` | 1500 | 728 | 0.000000 | 403 | 0 | 0 | pass |
| 70 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 728 | 0.000000 | 403 | 0 | 0 | pass |
| 71 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 705 | 20,197.306259 | 250 | 0 | 0 | pass |
| 71 | not enabled | `3.4.1` | 1500 | 713 | 0.000000 | 401 | 0 | 0 | pass |
| 71 | not enabled | `3.5.0` | 1500 | 713 | 0.000000 | 401 | 0 | 0 | pass |
| 71 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 713 | 0.000000 | 401 | 0 | 0 | pass |
| 72 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 714 | 23,303.327833 | 251 | 0 | 0 | pass |
| 72 | not enabled | `3.4.1` | 1500 | 726 | 0.000000 | 395 | 0 | 0 | pass |
| 72 | not enabled | `3.5.0` | 1500 | 726 | 0.000000 | 395 | 0 | 0 | pass |
| 72 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 726 | 0.000000 | 395 | 0 | 0 | pass |
| 73 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 714 | 23,526.894299 | 284 | 0 | 0 | pass |
| 73 | not enabled | `3.4.1` | 1500 | 701 | 0.000000 | 408 | 0 | 0 | pass |
| 73 | not enabled | `3.5.0` | 1500 | 701 | 0.000000 | 408 | 0 | 0 | pass |
| 73 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 701 | 0.000000 | 408 | 0 | 0 | pass |
| 74 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 711 | 21,347.448703 | 259 | 0 | 0 | pass |
| 74 | not enabled | `3.4.1` | 1503 | 707 | 0.000000 | 376 | 0 | 0 | pass |
| 74 | not enabled | `3.5.0` | 1503 | 707 | 0.000000 | 376 | 0 | 0 | pass |
| 74 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 707 | 0.000000 | 376 | 0 | 0 | pass |
| 75 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 729 | 22,196.745174 | 270 | 0 | 0 | pass |
| 75 | not enabled | `3.4.1` | 1501 | 718 | 0.000000 | 393 | 0 | 0 | pass |
| 75 | not enabled | `3.5.0` | 1501 | 718 | 0.000000 | 393 | 0 | 0 | pass |
| 75 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 718 | 0.000000 | 393 | 0 | 0 | pass |
| 76 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 688 | 26,340.882269 | 304 | 0 | 0 | pass |
| 76 | not enabled | `3.4.1` | 1501 | 704 | 0.000000 | 414 | 0 | 0 | pass |
| 76 | not enabled | `3.5.0` | 1501 | 704 | 0.000000 | 414 | 0 | 0 | pass |
| 76 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 704 | 0.000000 | 414 | 0 | 0 | pass |
| 77 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 701 | 18,791.413816 | 276 | 0 | 0 | pass |
| 77 | not enabled | `3.4.1` | 1500 | 714 | 0.000000 | 409 | 0 | 0 | pass |
| 77 | not enabled | `3.5.0` | 1500 | 714 | 0.000000 | 409 | 0 | 0 | pass |
| 77 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 714 | 0.000000 | 409 | 0 | 0 | pass |
| 78 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 703 | 20,171.531821 | 227 | 0 | 0 | pass |
| 78 | not enabled | `3.4.1` | 1502 | 696 | 0.000000 | 353 | 0 | 0 | pass |
| 78 | not enabled | `3.5.0` | 1502 | 696 | 0.000000 | 353 | 0 | 0 | pass |
| 78 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 696 | 0.000000 | 353 | 0 | 0 | pass |
| 79 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 748 | 15,523.778476 | 268 | 0 | 0 | pass |
| 79 | not enabled | `3.4.1` | 1500 | 739 | 0.000000 | 399 | 0 | 0 | pass |
| 79 | not enabled | `3.5.0` | 1500 | 739 | 0.000000 | 399 | 0 | 0 | pass |
| 79 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 739 | 0.000000 | 399 | 0 | 0 | pass |
| 80 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 696 | 21,646.157800 | 302 | 0 | 0 | pass |
| 80 | not enabled | `3.4.1` | 1504 | 719 | 0.000000 | 381 | 0 | 0 | pass |
| 80 | not enabled | `3.5.0` | 1504 | 719 | 0.000000 | 381 | 0 | 0 | pass |
| 80 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1504 | 719 | 0.000000 | 381 | 0 | 0 | pass |
| 81 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 709 | 23,734.506625 | 263 | 0 | 0 | pass |
| 81 | not enabled | `3.4.1` | 1503 | 702 | 0.000000 | 390 | 0 | 0 | pass |
| 81 | not enabled | `3.5.0` | 1503 | 702 | 0.000000 | 390 | 0 | 0 | pass |
| 81 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 702 | 0.000000 | 390 | 0 | 0 | pass |
| 82 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 689 | 21,532.809155 | 283 | 0 | 0 | pass |
| 82 | not enabled | `3.4.1` | 1501 | 709 | 0.000000 | 394 | 0 | 0 | pass |
| 82 | not enabled | `3.5.0` | 1501 | 709 | 0.000000 | 394 | 0 | 0 | pass |
| 82 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 709 | 0.000000 | 394 | 0 | 0 | pass |
| 83 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 712 | 25,870.381757 | 249 | 0 | 0 | pass |
| 83 | not enabled | `3.4.1` | 1500 | 697 | 0.000000 | 416 | 0 | 0 | pass |
| 83 | not enabled | `3.5.0` | 1500 | 697 | 0.000000 | 416 | 0 | 0 | pass |
| 83 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 697 | 0.000000 | 416 | 0 | 0 | pass |
| 84 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 694 | 25,382.364329 | 263 | 0 | 0 | pass |
| 84 | not enabled | `3.4.1` | 1500 | 714 | 0.000000 | 387 | 0 | 0 | pass |
| 84 | not enabled | `3.5.0` | 1500 | 714 | 0.000000 | 387 | 0 | 0 | pass |
| 84 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 714 | 0.000000 | 387 | 0 | 0 | pass |
| 85 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 701 | 17,154.647261 | 277 | 0 | 0 | pass |
| 85 | not enabled | `3.4.1` | 1503 | 704 | 0.000000 | 411 | 0 | 0 | pass |
| 85 | not enabled | `3.5.0` | 1503 | 704 | 0.000000 | 411 | 0 | 0 | pass |
| 85 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 704 | 0.000000 | 411 | 0 | 0 | pass |
| 86 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 722 | 22,601.421996 | 274 | 0 | 0 | pass |
| 86 | not enabled | `3.4.1` | 1501 | 723 | 0.000000 | 394 | 0 | 0 | pass |
| 86 | not enabled | `3.5.0` | 1501 | 723 | 0.000000 | 394 | 0 | 0 | pass |
| 86 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 723 | 0.000000 | 394 | 0 | 0 | pass |
| 87 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 732 | 22,757.675593 | 271 | 0 | 0 | pass |
| 87 | not enabled | `3.4.1` | 1502 | 704 | 0.000000 | 407 | 0 | 0 | pass |
| 87 | not enabled | `3.5.0` | 1502 | 704 | 0.000000 | 407 | 0 | 0 | pass |
| 87 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 704 | 0.000000 | 407 | 0 | 0 | pass |
| 88 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 711 | 23,190.816478 | 279 | 0 | 0 | pass |
| 88 | not enabled | `3.4.1` | 1500 | 725 | 0.000000 | 413 | 0 | 0 | pass |
| 88 | not enabled | `3.5.0` | 1500 | 725 | 0.000000 | 413 | 0 | 0 | pass |
| 88 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 725 | 0.000000 | 413 | 0 | 0 | pass |
| 89 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 716 | 20,515.830703 | 271 | 0 | 0 | pass |
| 89 | not enabled | `3.4.1` | 1501 | 700 | 0.000000 | 405 | 0 | 0 | pass |
| 89 | not enabled | `3.5.0` | 1501 | 700 | 0.000000 | 405 | 0 | 0 | pass |
| 89 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 700 | 0.000000 | 405 | 0 | 0 | pass |
| 90 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 716 | 25,087.592645 | 223 | 0 | 0 | pass |
| 90 | not enabled | `3.4.1` | 1501 | 702 | 0.000000 | 402 | 0 | 0 | pass |
| 90 | not enabled | `3.5.0` | 1501 | 702 | 0.000000 | 402 | 0 | 0 | pass |
| 90 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 702 | 0.000000 | 402 | 0 | 0 | pass |
| 91 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 735 | 20,541.247223 | 224 | 0 | 0 | pass |
| 91 | not enabled | `3.4.1` | 1500 | 714 | 0.000000 | 391 | 0 | 0 | pass |
| 91 | not enabled | `3.5.0` | 1500 | 714 | 0.000000 | 391 | 0 | 0 | pass |
| 91 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 714 | 0.000000 | 391 | 0 | 0 | pass |
| 92 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 715 | 24,904.880536 | 275 | 0 | 0 | pass |
| 92 | not enabled | `3.4.1` | 1500 | 736 | 0.000000 | 409 | 0 | 0 | pass |
| 92 | not enabled | `3.5.0` | 1500 | 736 | 0.000000 | 409 | 0 | 0 | pass |
| 92 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 736 | 0.000000 | 409 | 0 | 0 | pass |
| 93 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1503 | 709 | 23,543.272207 | 243 | 0 | 0 | pass |
| 93 | not enabled | `3.4.1` | 1500 | 705 | 0.000000 | 377 | 0 | 0 | pass |
| 93 | not enabled | `3.5.0` | 1500 | 705 | 0.000000 | 377 | 0 | 0 | pass |
| 93 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 705 | 0.000000 | 377 | 0 | 0 | pass |
| 94 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 717 | 29,753.497800 | 274 | 0 | 0 | pass |
| 94 | not enabled | `3.4.1` | 1501 | 692 | 0.000000 | 405 | 0 | 0 | pass |
| 94 | not enabled | `3.5.0` | 1501 | 692 | 0.000000 | 405 | 0 | 0 | pass |
| 94 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 692 | 0.000000 | 405 | 0 | 0 | pass |
| 95 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 715 | 27,749.704156 | 214 | 0 | 0 | pass |
| 95 | not enabled | `3.4.1` | 1502 | 717 | 0.000000 | 362 | 0 | 0 | pass |
| 95 | not enabled | `3.5.0` | 1502 | 717 | 0.000000 | 362 | 0 | 0 | pass |
| 95 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 717 | 0.000000 | 362 | 0 | 0 | pass |
| 96 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 726 | 25,671.763792 | 269 | 0 | 0 | pass |
| 96 | not enabled | `3.4.1` | 1502 | 715 | 0.000000 | 361 | 0 | 0 | pass |
| 96 | not enabled | `3.5.0` | 1502 | 715 | 0.000000 | 361 | 0 | 0 | pass |
| 96 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 715 | 0.000000 | 361 | 0 | 0 | pass |
| 97 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 725 | 21,845.359479 | 251 | 0 | 0 | pass |
| 97 | not enabled | `3.4.1` | 1500 | 722 | 0.000000 | 395 | 0 | 0 | pass |
| 97 | not enabled | `3.5.0` | 1500 | 722 | 0.000000 | 395 | 0 | 0 | pass |
| 97 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 722 | 0.000000 | 395 | 0 | 0 | pass |
| 98 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 720 | 19,280.330895 | 262 | 0 | 0 | pass |
| 98 | not enabled | `3.4.1` | 1501 | 738 | 0.000000 | 373 | 0 | 0 | pass |
| 98 | not enabled | `3.5.0` | 1501 | 738 | 0.000000 | 373 | 0 | 0 | pass |
| 98 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 738 | 0.000000 | 373 | 0 | 0 | pass |
| 99 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 743 | 27,207.119509 | 250 | 0 | 0 | pass |
| 99 | not enabled | `3.4.1` | 1501 | 721 | 0.000000 | 405 | 0 | 0 | pass |
| 99 | not enabled | `3.5.0` | 1501 | 721 | 0.000000 | 405 | 0 | 0 | pass |
| 99 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1501 | 721 | 0.000000 | 405 | 0 | 0 | pass |
| 100 | enabled | `3.5.0+escrowburn.1cb8ea4` | 1502 | 726 | 20,156.870903 | 223 | 0 | 0 | pass |
| 100 | not enabled | `3.4.1` | 1500 | 730 | 0.000000 | 372 | 0 | 0 | pass |
| 100 | not enabled | `3.5.0` | 1500 | 730 | 0.000000 | 372 | 0 | 0 | pass |
| 100 | not enabled | `3.5.0+escrowburn.1cb8ea4` | 1500 | 730 | 0.000000 | 372 | 0 | 0 | pass |

