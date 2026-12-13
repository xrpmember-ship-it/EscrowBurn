# EscrowBurn test report, appendix: randomized test on 3.5.0-rc1, three builds

Generated from `private-network/results-random-350rc1-6fc9450.json` by `private-network/random-results-to-markdown.js`. Run of 2026-11-25, 18:55 to 20:08 UTC. Section 7.19 of the test report describes it; section 6.7 describes the method.

Builds: `3.5.0-rc1+escrowburn.6fc9450` is the stock build of the release candidate, upstream `3.5.0-rc1` plus the amendment at commit `6fc9450`. `3.5.0-rc1` is a build of the same upstream tag without the amendment, and `3.4.1` is the released server built from its tagged source; neither contains the amendment.

For each of 100 seeds a random starting ledger and a random sequence of transactions were generated and run four times on a standalone server: with the amendment enabled; with it not enabled; and with it not enabled on each of the two builds that do not contain it. The seeds are those of `TEST-REPORT-appendix-randomized-52a8b31.md`, but the transactions are not the same ones: a starting ledger is built around the time of the run. The run's own log is `private-network/logs-new-tests/random-run-350rc1-6fc9450.log`.

Result: **pass**. 400 runs, 600,341 transactions in 285,154 ledgers. Runs that failed: 0. Results that differ from the model: 0. Audit problems: 0.

## A. Runs by kind

| Kind of run | Build | Runs | Transactions | XRP burned | Passed |
|---|---|---|---|---|---|
| Amendment enabled | `3.5.0-rc1+escrowburn.6fc9450` | 100 | 150,089 | 2,331,362.519306 | 100 |
| Amendment not enabled | `3.4.1` | 100 | 150,084 | 0.000000 | 100 |
| Amendment not enabled | `3.5.0-rc1` | 100 | 150,084 | 0.000000 | 100 |
| Amendment not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 100 | 150,084 | 0.000000 | 100 |

Runs with the amendment not enabled, compared between the builds (same starting ledger, same transactions): 100 seeds, each run on 3 builds; same result for every transaction in 100; same final ledger state in 100.

Identical malformed transactions sent twice, which a server answers the second time from its cache: 1.

## B. Transaction results

Every result below is both what the server returned and what the model expected.

| Transaction | Result | Amendment enabled | Amendment not enabled (all builds together) |
|---|---|---|---|
| EscrowCancel | `tecNO_PERMISSION` | 17,429 | 49,524 |
| EscrowCancel | `tecNO_TARGET` | 3,250 | 9,579 |
| EscrowCancel | `tesSUCCESS` | 776 | 5,283 |
| EscrowCreate | `tecNO_DST` | 1,309 | 3,927 |
| EscrowCreate | `temBAD_EXPIRATION` | 2,158 | 6,336 |
| EscrowCreate | `temMALFORMED` | 726 | 2,271 |
| EscrowCreate | `tesSUCCESS` | 24,244 | 72,492 |
| AccountSet (deposit authorization on or off) | `tesSUCCESS` | 8,496 | 25,707 |
| EscrowFinish | `tecCRYPTOCONDITION_ERROR` | 5,279 | 7,476 |
| EscrowFinish | `tecNO_DST` | 986 | 6,105 |
| EscrowFinish | `tecNO_PERMISSION` | 30,318 | 144,258 |
| EscrowFinish | `tecNO_TARGET` | 11,774 | 31,095 |
| EscrowFinish | `temMALFORMED` | 2,775 | 8,421 |
| EscrowFinish | `tesSUCCESS` | 23,590 | 26,463 |
| Payment | `tecNO_PERMISSION` | 1,206 | 3,681 |
| Payment | `tesSUCCESS` | 15,773 | 47,634 |

## C. Every run

| Seed | Kind | Build | Transactions | Ledgers | XRP burned | Escrows left | Differences from the model | Audit problems | Result |
|---|---|---|---|---|---|---|---|---|---|
| 1 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 712 | 22,759.108501 | 247 | 0 | 0 | pass |
| 1 | not enabled | `3.4.1` | 1502 | 733 | 0.000000 | 374 | 0 | 0 | pass |
| 1 | not enabled | `3.5.0-rc1` | 1502 | 733 | 0.000000 | 374 | 0 | 0 | pass |
| 1 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 733 | 0.000000 | 374 | 0 | 0 | pass |
| 2 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 681 | 20,712.359257 | 284 | 0 | 0 | pass |
| 2 | not enabled | `3.4.1` | 1500 | 710 | 0.000000 | 405 | 0 | 0 | pass |
| 2 | not enabled | `3.5.0-rc1` | 1500 | 710 | 0.000000 | 405 | 0 | 0 | pass |
| 2 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 710 | 0.000000 | 405 | 0 | 0 | pass |
| 3 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 699 | 22,337.306583 | 259 | 0 | 0 | pass |
| 3 | not enabled | `3.4.1` | 1500 | 682 | 0.000000 | 379 | 0 | 0 | pass |
| 3 | not enabled | `3.5.0-rc1` | 1500 | 682 | 0.000000 | 379 | 0 | 0 | pass |
| 3 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 682 | 0.000000 | 379 | 0 | 0 | pass |
| 4 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 717 | 25,372.962696 | 265 | 0 | 0 | pass |
| 4 | not enabled | `3.4.1` | 1501 | 728 | 0.000000 | 412 | 0 | 0 | pass |
| 4 | not enabled | `3.5.0-rc1` | 1501 | 728 | 0.000000 | 412 | 0 | 0 | pass |
| 4 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 728 | 0.000000 | 412 | 0 | 0 | pass |
| 5 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 720 | 24,812.292736 | 267 | 0 | 0 | pass |
| 5 | not enabled | `3.4.1` | 1501 | 716 | 0.000000 | 375 | 0 | 0 | pass |
| 5 | not enabled | `3.5.0-rc1` | 1501 | 716 | 0.000000 | 375 | 0 | 0 | pass |
| 5 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 716 | 0.000000 | 375 | 0 | 0 | pass |
| 6 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 705 | 32,423.273910 | 252 | 0 | 0 | pass |
| 6 | not enabled | `3.4.1` | 1501 | 713 | 0.000000 | 418 | 0 | 0 | pass |
| 6 | not enabled | `3.5.0-rc1` | 1501 | 713 | 0.000000 | 418 | 0 | 0 | pass |
| 6 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 713 | 0.000000 | 418 | 0 | 0 | pass |
| 7 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 712 | 28,397.051014 | 282 | 0 | 0 | pass |
| 7 | not enabled | `3.4.1` | 1501 | 699 | 0.000000 | 388 | 0 | 0 | pass |
| 7 | not enabled | `3.5.0-rc1` | 1501 | 699 | 0.000000 | 388 | 0 | 0 | pass |
| 7 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 699 | 0.000000 | 388 | 0 | 0 | pass |
| 8 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 729 | 21,391.203444 | 286 | 0 | 0 | pass |
| 8 | not enabled | `3.4.1` | 1503 | 719 | 0.000000 | 431 | 0 | 0 | pass |
| 8 | not enabled | `3.5.0-rc1` | 1503 | 719 | 0.000000 | 431 | 0 | 0 | pass |
| 8 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 719 | 0.000000 | 431 | 0 | 0 | pass |
| 9 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 712 | 25,016.268948 | 242 | 0 | 0 | pass |
| 9 | not enabled | `3.4.1` | 1500 | 730 | 0.000000 | 415 | 0 | 0 | pass |
| 9 | not enabled | `3.5.0-rc1` | 1500 | 730 | 0.000000 | 415 | 0 | 0 | pass |
| 9 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 730 | 0.000000 | 415 | 0 | 0 | pass |
| 10 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 707 | 19,743.566219 | 240 | 0 | 0 | pass |
| 10 | not enabled | `3.4.1` | 1500 | 726 | 0.000000 | 392 | 0 | 0 | pass |
| 10 | not enabled | `3.5.0-rc1` | 1500 | 726 | 0.000000 | 392 | 0 | 0 | pass |
| 10 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 726 | 0.000000 | 392 | 0 | 0 | pass |
| 11 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 707 | 21,822.541615 | 215 | 0 | 0 | pass |
| 11 | not enabled | `3.4.1` | 1502 | 696 | 0.000000 | 375 | 0 | 0 | pass |
| 11 | not enabled | `3.5.0-rc1` | 1502 | 696 | 0.000000 | 375 | 0 | 0 | pass |
| 11 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 696 | 0.000000 | 375 | 0 | 0 | pass |
| 12 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 700 | 24,794.321000 | 293 | 0 | 0 | pass |
| 12 | not enabled | `3.4.1` | 1501 | 702 | 0.000000 | 428 | 0 | 0 | pass |
| 12 | not enabled | `3.5.0-rc1` | 1501 | 702 | 0.000000 | 428 | 0 | 0 | pass |
| 12 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 702 | 0.000000 | 428 | 0 | 0 | pass |
| 13 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 729 | 28,326.197167 | 240 | 0 | 0 | pass |
| 13 | not enabled | `3.4.1` | 1501 | 737 | 0.000000 | 410 | 0 | 0 | pass |
| 13 | not enabled | `3.5.0-rc1` | 1501 | 737 | 0.000000 | 410 | 0 | 0 | pass |
| 13 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 737 | 0.000000 | 410 | 0 | 0 | pass |
| 14 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 708 | 29,233.953163 | 267 | 0 | 0 | pass |
| 14 | not enabled | `3.4.1` | 1500 | 723 | 0.000000 | 403 | 0 | 0 | pass |
| 14 | not enabled | `3.5.0-rc1` | 1500 | 723 | 0.000000 | 403 | 0 | 0 | pass |
| 14 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 723 | 0.000000 | 403 | 0 | 0 | pass |
| 15 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 711 | 25,532.358369 | 233 | 0 | 0 | pass |
| 15 | not enabled | `3.4.1` | 1500 | 712 | 0.000000 | 380 | 0 | 0 | pass |
| 15 | not enabled | `3.5.0-rc1` | 1500 | 712 | 0.000000 | 380 | 0 | 0 | pass |
| 15 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 712 | 0.000000 | 380 | 0 | 0 | pass |
| 16 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 710 | 24,949.328435 | 248 | 0 | 0 | pass |
| 16 | not enabled | `3.4.1` | 1500 | 712 | 0.000000 | 413 | 0 | 0 | pass |
| 16 | not enabled | `3.5.0-rc1` | 1500 | 712 | 0.000000 | 413 | 0 | 0 | pass |
| 16 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 712 | 0.000000 | 413 | 0 | 0 | pass |
| 17 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 723 | 25,641.154625 | 279 | 0 | 0 | pass |
| 17 | not enabled | `3.4.1` | 1500 | 713 | 0.000000 | 419 | 0 | 0 | pass |
| 17 | not enabled | `3.5.0-rc1` | 1500 | 713 | 0.000000 | 419 | 0 | 0 | pass |
| 17 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 713 | 0.000000 | 419 | 0 | 0 | pass |
| 18 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 698 | 17,993.604636 | 275 | 0 | 0 | pass |
| 18 | not enabled | `3.4.1` | 1500 | 689 | 0.000000 | 414 | 0 | 0 | pass |
| 18 | not enabled | `3.5.0-rc1` | 1500 | 689 | 0.000000 | 414 | 0 | 0 | pass |
| 18 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 689 | 0.000000 | 414 | 0 | 0 | pass |
| 19 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 715 | 31,621.532275 | 228 | 0 | 0 | pass |
| 19 | not enabled | `3.4.1` | 1501 | 698 | 0.000000 | 377 | 0 | 0 | pass |
| 19 | not enabled | `3.5.0-rc1` | 1501 | 698 | 0.000000 | 377 | 0 | 0 | pass |
| 19 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 698 | 0.000000 | 377 | 0 | 0 | pass |
| 20 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 720 | 23,762.537495 | 265 | 0 | 0 | pass |
| 20 | not enabled | `3.4.1` | 1500 | 715 | 0.000000 | 432 | 0 | 0 | pass |
| 20 | not enabled | `3.5.0-rc1` | 1500 | 715 | 0.000000 | 432 | 0 | 0 | pass |
| 20 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 715 | 0.000000 | 432 | 0 | 0 | pass |
| 21 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 745 | 23,693.288348 | 281 | 0 | 0 | pass |
| 21 | not enabled | `3.4.1` | 1500 | 733 | 0.000000 | 415 | 0 | 0 | pass |
| 21 | not enabled | `3.5.0-rc1` | 1500 | 733 | 0.000000 | 415 | 0 | 0 | pass |
| 21 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 733 | 0.000000 | 415 | 0 | 0 | pass |
| 22 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 720 | 27,511.203036 | 242 | 0 | 0 | pass |
| 22 | not enabled | `3.4.1` | 1501 | 711 | 0.000000 | 413 | 0 | 0 | pass |
| 22 | not enabled | `3.5.0-rc1` | 1501 | 711 | 0.000000 | 413 | 0 | 0 | pass |
| 22 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 711 | 0.000000 | 413 | 0 | 0 | pass |
| 23 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 721 | 21,475.581214 | 263 | 0 | 0 | pass |
| 23 | not enabled | `3.4.1` | 1500 | 729 | 0.000000 | 380 | 0 | 0 | pass |
| 23 | not enabled | `3.5.0-rc1` | 1500 | 729 | 0.000000 | 380 | 0 | 0 | pass |
| 23 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 729 | 0.000000 | 380 | 0 | 0 | pass |
| 24 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 724 | 21,495.022145 | 287 | 0 | 0 | pass |
| 24 | not enabled | `3.4.1` | 1500 | 722 | 0.000000 | 370 | 0 | 0 | pass |
| 24 | not enabled | `3.5.0-rc1` | 1500 | 722 | 0.000000 | 370 | 0 | 0 | pass |
| 24 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 722 | 0.000000 | 370 | 0 | 0 | pass |
| 25 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 724 | 20,982.615043 | 250 | 0 | 0 | pass |
| 25 | not enabled | `3.4.1` | 1501 | 719 | 0.000000 | 364 | 0 | 0 | pass |
| 25 | not enabled | `3.5.0-rc1` | 1501 | 719 | 0.000000 | 364 | 0 | 0 | pass |
| 25 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 719 | 0.000000 | 364 | 0 | 0 | pass |
| 26 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 708 | 28,264.402976 | 244 | 0 | 0 | pass |
| 26 | not enabled | `3.4.1` | 1501 | 714 | 0.000000 | 368 | 0 | 0 | pass |
| 26 | not enabled | `3.5.0-rc1` | 1501 | 714 | 0.000000 | 368 | 0 | 0 | pass |
| 26 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 714 | 0.000000 | 368 | 0 | 0 | pass |
| 27 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 713 | 20,765.212280 | 294 | 0 | 0 | pass |
| 27 | not enabled | `3.4.1` | 1501 | 731 | 0.000000 | 440 | 0 | 0 | pass |
| 27 | not enabled | `3.5.0-rc1` | 1501 | 731 | 0.000000 | 440 | 0 | 0 | pass |
| 27 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 731 | 0.000000 | 440 | 0 | 0 | pass |
| 28 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 708 | 18,868.095761 | 252 | 0 | 0 | pass |
| 28 | not enabled | `3.4.1` | 1501 | 710 | 0.000000 | 386 | 0 | 0 | pass |
| 28 | not enabled | `3.5.0-rc1` | 1501 | 710 | 0.000000 | 386 | 0 | 0 | pass |
| 28 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 710 | 0.000000 | 386 | 0 | 0 | pass |
| 29 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 703 | 25,106.015893 | 260 | 0 | 0 | pass |
| 29 | not enabled | `3.4.1` | 1500 | 717 | 0.000000 | 374 | 0 | 0 | pass |
| 29 | not enabled | `3.5.0-rc1` | 1500 | 717 | 0.000000 | 374 | 0 | 0 | pass |
| 29 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 717 | 0.000000 | 374 | 0 | 0 | pass |
| 30 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 710 | 17,431.107497 | 267 | 0 | 0 | pass |
| 30 | not enabled | `3.4.1` | 1500 | 715 | 0.000000 | 415 | 0 | 0 | pass |
| 30 | not enabled | `3.5.0-rc1` | 1500 | 715 | 0.000000 | 415 | 0 | 0 | pass |
| 30 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 715 | 0.000000 | 415 | 0 | 0 | pass |
| 31 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 722 | 23,152.168421 | 251 | 0 | 0 | pass |
| 31 | not enabled | `3.4.1` | 1500 | 728 | 0.000000 | 417 | 0 | 0 | pass |
| 31 | not enabled | `3.5.0-rc1` | 1500 | 728 | 0.000000 | 417 | 0 | 0 | pass |
| 31 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 728 | 0.000000 | 417 | 0 | 0 | pass |
| 32 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 690 | 20,246.983960 | 261 | 0 | 0 | pass |
| 32 | not enabled | `3.4.1` | 1500 | 698 | 0.000000 | 378 | 0 | 0 | pass |
| 32 | not enabled | `3.5.0-rc1` | 1500 | 698 | 0.000000 | 378 | 0 | 0 | pass |
| 32 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 698 | 0.000000 | 378 | 0 | 0 | pass |
| 33 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1505 | 736 | 20,836.119515 | 270 | 0 | 0 | pass |
| 33 | not enabled | `3.4.1` | 1500 | 710 | 0.000000 | 389 | 0 | 0 | pass |
| 33 | not enabled | `3.5.0-rc1` | 1500 | 710 | 0.000000 | 389 | 0 | 0 | pass |
| 33 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 710 | 0.000000 | 389 | 0 | 0 | pass |
| 34 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 711 | 20,674.175114 | 252 | 0 | 0 | pass |
| 34 | not enabled | `3.4.1` | 1500 | 720 | 0.000000 | 433 | 0 | 0 | pass |
| 34 | not enabled | `3.5.0-rc1` | 1500 | 720 | 0.000000 | 433 | 0 | 0 | pass |
| 34 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 720 | 0.000000 | 433 | 0 | 0 | pass |
| 35 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 737 | 26,285.163728 | 246 | 0 | 0 | pass |
| 35 | not enabled | `3.4.1` | 1502 | 726 | 0.000000 | 339 | 0 | 0 | pass |
| 35 | not enabled | `3.5.0-rc1` | 1502 | 726 | 0.000000 | 339 | 0 | 0 | pass |
| 35 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 726 | 0.000000 | 339 | 0 | 0 | pass |
| 36 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 721 | 23,945.511418 | 267 | 0 | 0 | pass |
| 36 | not enabled | `3.4.1` | 1501 | 721 | 0.000000 | 379 | 0 | 0 | pass |
| 36 | not enabled | `3.5.0-rc1` | 1501 | 721 | 0.000000 | 379 | 0 | 0 | pass |
| 36 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 721 | 0.000000 | 379 | 0 | 0 | pass |
| 37 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 697 | 22,689.670363 | 261 | 0 | 0 | pass |
| 37 | not enabled | `3.4.1` | 1503 | 720 | 0.000000 | 380 | 0 | 0 | pass |
| 37 | not enabled | `3.5.0-rc1` | 1503 | 720 | 0.000000 | 380 | 0 | 0 | pass |
| 37 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 720 | 0.000000 | 380 | 0 | 0 | pass |
| 38 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 716 | 28,404.306213 | 258 | 0 | 0 | pass |
| 38 | not enabled | `3.4.1` | 1500 | 717 | 0.000000 | 433 | 0 | 0 | pass |
| 38 | not enabled | `3.5.0-rc1` | 1500 | 717 | 0.000000 | 433 | 0 | 0 | pass |
| 38 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 717 | 0.000000 | 433 | 0 | 0 | pass |
| 39 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 691 | 26,239.459641 | 279 | 0 | 0 | pass |
| 39 | not enabled | `3.4.1` | 1502 | 687 | 0.000000 | 401 | 0 | 0 | pass |
| 39 | not enabled | `3.5.0-rc1` | 1502 | 687 | 0.000000 | 401 | 0 | 0 | pass |
| 39 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 687 | 0.000000 | 401 | 0 | 0 | pass |
| 40 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 701 | 22,734.269965 | 234 | 0 | 0 | pass |
| 40 | not enabled | `3.4.1` | 1501 | 708 | 0.000000 | 421 | 0 | 0 | pass |
| 40 | not enabled | `3.5.0-rc1` | 1501 | 708 | 0.000000 | 421 | 0 | 0 | pass |
| 40 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 708 | 0.000000 | 421 | 0 | 0 | pass |
| 41 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 725 | 25,720.035592 | 265 | 0 | 0 | pass |
| 41 | not enabled | `3.4.1` | 1501 | 715 | 0.000000 | 415 | 0 | 0 | pass |
| 41 | not enabled | `3.5.0-rc1` | 1501 | 715 | 0.000000 | 415 | 0 | 0 | pass |
| 41 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 715 | 0.000000 | 415 | 0 | 0 | pass |
| 42 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 712 | 26,790.453209 | 231 | 0 | 0 | pass |
| 42 | not enabled | `3.4.1` | 1503 | 708 | 0.000000 | 399 | 0 | 0 | pass |
| 42 | not enabled | `3.5.0-rc1` | 1503 | 708 | 0.000000 | 399 | 0 | 0 | pass |
| 42 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 708 | 0.000000 | 399 | 0 | 0 | pass |
| 43 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 703 | 22,495.714022 | 274 | 0 | 0 | pass |
| 43 | not enabled | `3.4.1` | 1503 | 715 | 0.000000 | 407 | 0 | 0 | pass |
| 43 | not enabled | `3.5.0-rc1` | 1503 | 715 | 0.000000 | 407 | 0 | 0 | pass |
| 43 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 715 | 0.000000 | 407 | 0 | 0 | pass |
| 44 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 686 | 21,061.154615 | 252 | 0 | 0 | pass |
| 44 | not enabled | `3.4.1` | 1501 | 709 | 0.000000 | 399 | 0 | 0 | pass |
| 44 | not enabled | `3.5.0-rc1` | 1501 | 709 | 0.000000 | 399 | 0 | 0 | pass |
| 44 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 709 | 0.000000 | 399 | 0 | 0 | pass |
| 45 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 684 | 18,965.558941 | 271 | 0 | 0 | pass |
| 45 | not enabled | `3.4.1` | 1503 | 709 | 0.000000 | 383 | 0 | 0 | pass |
| 45 | not enabled | `3.5.0-rc1` | 1503 | 709 | 0.000000 | 383 | 0 | 0 | pass |
| 45 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 709 | 0.000000 | 383 | 0 | 0 | pass |
| 46 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 723 | 27,616.990820 | 273 | 0 | 0 | pass |
| 46 | not enabled | `3.4.1` | 1500 | 698 | 0.000000 | 412 | 0 | 0 | pass |
| 46 | not enabled | `3.5.0-rc1` | 1500 | 698 | 0.000000 | 412 | 0 | 0 | pass |
| 46 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 698 | 0.000000 | 412 | 0 | 0 | pass |
| 47 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 719 | 24,884.441797 | 246 | 0 | 0 | pass |
| 47 | not enabled | `3.4.1` | 1501 | 689 | 0.000000 | 361 | 0 | 0 | pass |
| 47 | not enabled | `3.5.0-rc1` | 1501 | 689 | 0.000000 | 361 | 0 | 0 | pass |
| 47 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 689 | 0.000000 | 361 | 0 | 0 | pass |
| 48 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 732 | 20,808.819969 | 249 | 0 | 0 | pass |
| 48 | not enabled | `3.4.1` | 1500 | 710 | 0.000000 | 338 | 0 | 0 | pass |
| 48 | not enabled | `3.5.0-rc1` | 1500 | 710 | 0.000000 | 338 | 0 | 0 | pass |
| 48 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 710 | 0.000000 | 338 | 0 | 0 | pass |
| 49 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 707 | 20,414.143041 | 253 | 0 | 0 | pass |
| 49 | not enabled | `3.4.1` | 1500 | 690 | 0.000000 | 399 | 0 | 0 | pass |
| 49 | not enabled | `3.5.0-rc1` | 1500 | 690 | 0.000000 | 399 | 0 | 0 | pass |
| 49 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 690 | 0.000000 | 399 | 0 | 0 | pass |
| 50 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 696 | 22,492.296897 | 253 | 0 | 0 | pass |
| 50 | not enabled | `3.4.1` | 1501 | 723 | 0.000000 | 411 | 0 | 0 | pass |
| 50 | not enabled | `3.5.0-rc1` | 1501 | 723 | 0.000000 | 411 | 0 | 0 | pass |
| 50 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 723 | 0.000000 | 411 | 0 | 0 | pass |
| 51 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 696 | 22,132.982241 | 250 | 0 | 0 | pass |
| 51 | not enabled | `3.4.1` | 1500 | 698 | 0.000000 | 402 | 0 | 0 | pass |
| 51 | not enabled | `3.5.0-rc1` | 1500 | 698 | 0.000000 | 402 | 0 | 0 | pass |
| 51 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 698 | 0.000000 | 402 | 0 | 0 | pass |
| 52 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 712 | 20,550.123110 | 278 | 0 | 0 | pass |
| 52 | not enabled | `3.4.1` | 1502 | 712 | 0.000000 | 402 | 0 | 0 | pass |
| 52 | not enabled | `3.5.0-rc1` | 1502 | 712 | 0.000000 | 402 | 0 | 0 | pass |
| 52 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 712 | 0.000000 | 402 | 0 | 0 | pass |
| 53 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 722 | 18,890.980479 | 245 | 0 | 0 | pass |
| 53 | not enabled | `3.4.1` | 1501 | 736 | 0.000000 | 398 | 0 | 0 | pass |
| 53 | not enabled | `3.5.0-rc1` | 1501 | 736 | 0.000000 | 398 | 0 | 0 | pass |
| 53 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 736 | 0.000000 | 398 | 0 | 0 | pass |
| 54 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 720 | 30,064.830475 | 250 | 0 | 0 | pass |
| 54 | not enabled | `3.4.1` | 1501 | 693 | 0.000000 | 368 | 0 | 0 | pass |
| 54 | not enabled | `3.5.0-rc1` | 1501 | 693 | 0.000000 | 368 | 0 | 0 | pass |
| 54 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 693 | 0.000000 | 368 | 0 | 0 | pass |
| 55 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 722 | 19,049.270467 | 276 | 0 | 0 | pass |
| 55 | not enabled | `3.4.1` | 1503 | 702 | 0.000000 | 408 | 0 | 0 | pass |
| 55 | not enabled | `3.5.0-rc1` | 1503 | 702 | 0.000000 | 408 | 0 | 0 | pass |
| 55 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 702 | 0.000000 | 408 | 0 | 0 | pass |
| 56 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 734 | 23,744.221593 | 248 | 0 | 0 | pass |
| 56 | not enabled | `3.4.1` | 1500 | 719 | 0.000000 | 371 | 0 | 0 | pass |
| 56 | not enabled | `3.5.0-rc1` | 1500 | 719 | 0.000000 | 371 | 0 | 0 | pass |
| 56 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 719 | 0.000000 | 371 | 0 | 0 | pass |
| 57 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 704 | 13,047.722742 | 286 | 0 | 0 | pass |
| 57 | not enabled | `3.4.1` | 1500 | 709 | 0.000000 | 399 | 0 | 0 | pass |
| 57 | not enabled | `3.5.0-rc1` | 1500 | 709 | 0.000000 | 399 | 0 | 0 | pass |
| 57 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 709 | 0.000000 | 399 | 0 | 0 | pass |
| 58 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 700 | 24,013.111551 | 231 | 0 | 0 | pass |
| 58 | not enabled | `3.4.1` | 1501 | 704 | 0.000000 | 383 | 0 | 0 | pass |
| 58 | not enabled | `3.5.0-rc1` | 1501 | 704 | 0.000000 | 383 | 0 | 0 | pass |
| 58 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 704 | 0.000000 | 383 | 0 | 0 | pass |
| 59 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 702 | 24,725.237937 | 243 | 0 | 0 | pass |
| 59 | not enabled | `3.4.1` | 1501 | 703 | 0.000000 | 389 | 0 | 0 | pass |
| 59 | not enabled | `3.5.0-rc1` | 1501 | 703 | 0.000000 | 389 | 0 | 0 | pass |
| 59 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 703 | 0.000000 | 389 | 0 | 0 | pass |
| 60 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 731 | 27,418.538241 | 242 | 0 | 0 | pass |
| 60 | not enabled | `3.4.1` | 1500 | 710 | 0.000000 | 388 | 0 | 0 | pass |
| 60 | not enabled | `3.5.0-rc1` | 1500 | 710 | 0.000000 | 388 | 0 | 0 | pass |
| 60 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 710 | 0.000000 | 388 | 0 | 0 | pass |
| 61 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 707 | 19,877.904492 | 289 | 0 | 0 | pass |
| 61 | not enabled | `3.4.1` | 1501 | 714 | 0.000000 | 389 | 0 | 0 | pass |
| 61 | not enabled | `3.5.0-rc1` | 1501 | 714 | 0.000000 | 389 | 0 | 0 | pass |
| 61 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 714 | 0.000000 | 389 | 0 | 0 | pass |
| 62 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 705 | 22,176.737695 | 272 | 0 | 0 | pass |
| 62 | not enabled | `3.4.1` | 1502 | 686 | 0.000000 | 407 | 0 | 0 | pass |
| 62 | not enabled | `3.5.0-rc1` | 1502 | 686 | 0.000000 | 407 | 0 | 0 | pass |
| 62 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 686 | 0.000000 | 407 | 0 | 0 | pass |
| 63 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 699 | 24,240.616857 | 246 | 0 | 0 | pass |
| 63 | not enabled | `3.4.1` | 1501 | 723 | 0.000000 | 399 | 0 | 0 | pass |
| 63 | not enabled | `3.5.0-rc1` | 1501 | 723 | 0.000000 | 399 | 0 | 0 | pass |
| 63 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 723 | 0.000000 | 399 | 0 | 0 | pass |
| 64 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 711 | 25,619.947007 | 287 | 0 | 0 | pass |
| 64 | not enabled | `3.4.1` | 1502 | 715 | 0.000000 | 402 | 0 | 0 | pass |
| 64 | not enabled | `3.5.0-rc1` | 1502 | 715 | 0.000000 | 402 | 0 | 0 | pass |
| 64 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 715 | 0.000000 | 402 | 0 | 0 | pass |
| 65 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 729 | 25,362.487402 | 268 | 0 | 0 | pass |
| 65 | not enabled | `3.4.1` | 1501 | 716 | 0.000000 | 430 | 0 | 0 | pass |
| 65 | not enabled | `3.5.0-rc1` | 1501 | 716 | 0.000000 | 430 | 0 | 0 | pass |
| 65 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 716 | 0.000000 | 430 | 0 | 0 | pass |
| 66 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 713 | 27,839.180688 | 251 | 0 | 0 | pass |
| 66 | not enabled | `3.4.1` | 1500 | 701 | 0.000000 | 422 | 0 | 0 | pass |
| 66 | not enabled | `3.5.0-rc1` | 1500 | 701 | 0.000000 | 422 | 0 | 0 | pass |
| 66 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 701 | 0.000000 | 422 | 0 | 0 | pass |
| 67 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 671 | 25,521.126028 | 242 | 0 | 0 | pass |
| 67 | not enabled | `3.4.1` | 1500 | 720 | 0.000000 | 387 | 0 | 0 | pass |
| 67 | not enabled | `3.5.0-rc1` | 1500 | 720 | 0.000000 | 387 | 0 | 0 | pass |
| 67 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 720 | 0.000000 | 387 | 0 | 0 | pass |
| 68 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 714 | 20,362.663212 | 261 | 0 | 0 | pass |
| 68 | not enabled | `3.4.1` | 1502 | 726 | 0.000000 | 403 | 0 | 0 | pass |
| 68 | not enabled | `3.5.0-rc1` | 1502 | 726 | 0.000000 | 403 | 0 | 0 | pass |
| 68 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 726 | 0.000000 | 403 | 0 | 0 | pass |
| 69 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 684 | 28,506.118743 | 227 | 0 | 0 | pass |
| 69 | not enabled | `3.4.1` | 1500 | 685 | 0.000000 | 389 | 0 | 0 | pass |
| 69 | not enabled | `3.5.0-rc1` | 1500 | 685 | 0.000000 | 389 | 0 | 0 | pass |
| 69 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 685 | 0.000000 | 389 | 0 | 0 | pass |
| 70 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 725 | 24,280.553989 | 262 | 0 | 0 | pass |
| 70 | not enabled | `3.4.1` | 1500 | 728 | 0.000000 | 403 | 0 | 0 | pass |
| 70 | not enabled | `3.5.0-rc1` | 1500 | 728 | 0.000000 | 403 | 0 | 0 | pass |
| 70 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 728 | 0.000000 | 403 | 0 | 0 | pass |
| 71 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 707 | 18,759.920644 | 242 | 0 | 0 | pass |
| 71 | not enabled | `3.4.1` | 1501 | 711 | 0.000000 | 399 | 0 | 0 | pass |
| 71 | not enabled | `3.5.0-rc1` | 1501 | 711 | 0.000000 | 399 | 0 | 0 | pass |
| 71 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 711 | 0.000000 | 399 | 0 | 0 | pass |
| 72 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 726 | 24,528.632530 | 258 | 0 | 0 | pass |
| 72 | not enabled | `3.4.1` | 1500 | 726 | 0.000000 | 395 | 0 | 0 | pass |
| 72 | not enabled | `3.5.0-rc1` | 1500 | 726 | 0.000000 | 395 | 0 | 0 | pass |
| 72 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 726 | 0.000000 | 395 | 0 | 0 | pass |
| 73 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 711 | 25,024.188184 | 260 | 0 | 0 | pass |
| 73 | not enabled | `3.4.1` | 1500 | 701 | 0.000000 | 408 | 0 | 0 | pass |
| 73 | not enabled | `3.5.0-rc1` | 1500 | 701 | 0.000000 | 408 | 0 | 0 | pass |
| 73 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 701 | 0.000000 | 408 | 0 | 0 | pass |
| 74 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 715 | 20,943.765732 | 267 | 0 | 0 | pass |
| 74 | not enabled | `3.4.1` | 1503 | 707 | 0.000000 | 377 | 0 | 0 | pass |
| 74 | not enabled | `3.5.0-rc1` | 1503 | 707 | 0.000000 | 377 | 0 | 0 | pass |
| 74 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 707 | 0.000000 | 377 | 0 | 0 | pass |
| 75 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 730 | 21,325.031879 | 268 | 0 | 0 | pass |
| 75 | not enabled | `3.4.1` | 1501 | 717 | 0.000000 | 393 | 0 | 0 | pass |
| 75 | not enabled | `3.5.0-rc1` | 1501 | 717 | 0.000000 | 393 | 0 | 0 | pass |
| 75 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 717 | 0.000000 | 393 | 0 | 0 | pass |
| 76 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 703 | 25,107.248925 | 298 | 0 | 0 | pass |
| 76 | not enabled | `3.4.1` | 1501 | 704 | 0.000000 | 413 | 0 | 0 | pass |
| 76 | not enabled | `3.5.0-rc1` | 1501 | 704 | 0.000000 | 413 | 0 | 0 | pass |
| 76 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 704 | 0.000000 | 413 | 0 | 0 | pass |
| 77 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 723 | 18,119.613381 | 276 | 0 | 0 | pass |
| 77 | not enabled | `3.4.1` | 1500 | 714 | 0.000000 | 408 | 0 | 0 | pass |
| 77 | not enabled | `3.5.0-rc1` | 1500 | 714 | 0.000000 | 408 | 0 | 0 | pass |
| 77 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 714 | 0.000000 | 408 | 0 | 0 | pass |
| 78 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 707 | 20,606.642429 | 229 | 0 | 0 | pass |
| 78 | not enabled | `3.4.1` | 1501 | 712 | 0.000000 | 345 | 0 | 0 | pass |
| 78 | not enabled | `3.5.0-rc1` | 1501 | 712 | 0.000000 | 345 | 0 | 0 | pass |
| 78 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 712 | 0.000000 | 345 | 0 | 0 | pass |
| 79 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1505 | 744 | 16,864.055154 | 268 | 0 | 0 | pass |
| 79 | not enabled | `3.4.1` | 1500 | 739 | 0.000000 | 399 | 0 | 0 | pass |
| 79 | not enabled | `3.5.0-rc1` | 1500 | 739 | 0.000000 | 399 | 0 | 0 | pass |
| 79 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 739 | 0.000000 | 399 | 0 | 0 | pass |
| 80 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 715 | 24,261.054675 | 298 | 0 | 0 | pass |
| 80 | not enabled | `3.4.1` | 1500 | 722 | 0.000000 | 381 | 0 | 0 | pass |
| 80 | not enabled | `3.5.0-rc1` | 1500 | 722 | 0.000000 | 381 | 0 | 0 | pass |
| 80 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 722 | 0.000000 | 381 | 0 | 0 | pass |
| 81 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 707 | 23,171.854894 | 265 | 0 | 0 | pass |
| 81 | not enabled | `3.4.1` | 1503 | 702 | 0.000000 | 389 | 0 | 0 | pass |
| 81 | not enabled | `3.5.0-rc1` | 1503 | 702 | 0.000000 | 389 | 0 | 0 | pass |
| 81 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 702 | 0.000000 | 389 | 0 | 0 | pass |
| 82 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 695 | 21,564.891183 | 272 | 0 | 0 | pass |
| 82 | not enabled | `3.4.1` | 1501 | 709 | 0.000000 | 393 | 0 | 0 | pass |
| 82 | not enabled | `3.5.0-rc1` | 1501 | 709 | 0.000000 | 393 | 0 | 0 | pass |
| 82 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 709 | 0.000000 | 393 | 0 | 0 | pass |
| 83 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 706 | 25,865.046491 | 241 | 0 | 0 | pass |
| 83 | not enabled | `3.4.1` | 1500 | 697 | 0.000000 | 417 | 0 | 0 | pass |
| 83 | not enabled | `3.5.0-rc1` | 1500 | 697 | 0.000000 | 417 | 0 | 0 | pass |
| 83 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 697 | 0.000000 | 417 | 0 | 0 | pass |
| 84 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 705 | 24,343.730059 | 256 | 0 | 0 | pass |
| 84 | not enabled | `3.4.1` | 1501 | 718 | 0.000000 | 395 | 0 | 0 | pass |
| 84 | not enabled | `3.5.0-rc1` | 1501 | 718 | 0.000000 | 395 | 0 | 0 | pass |
| 84 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 718 | 0.000000 | 395 | 0 | 0 | pass |
| 85 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 704 | 16,585.810379 | 273 | 0 | 0 | pass |
| 85 | not enabled | `3.4.1` | 1503 | 704 | 0.000000 | 411 | 0 | 0 | pass |
| 85 | not enabled | `3.5.0-rc1` | 1503 | 704 | 0.000000 | 411 | 0 | 0 | pass |
| 85 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 704 | 0.000000 | 411 | 0 | 0 | pass |
| 86 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 726 | 22,075.982760 | 280 | 0 | 0 | pass |
| 86 | not enabled | `3.4.1` | 1502 | 724 | 0.000000 | 385 | 0 | 0 | pass |
| 86 | not enabled | `3.5.0-rc1` | 1502 | 724 | 0.000000 | 385 | 0 | 0 | pass |
| 86 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 724 | 0.000000 | 385 | 0 | 0 | pass |
| 87 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 724 | 24,109.871914 | 244 | 0 | 0 | pass |
| 87 | not enabled | `3.4.1` | 1500 | 700 | 0.000000 | 408 | 0 | 0 | pass |
| 87 | not enabled | `3.5.0-rc1` | 1500 | 700 | 0.000000 | 408 | 0 | 0 | pass |
| 87 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 700 | 0.000000 | 408 | 0 | 0 | pass |
| 88 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 716 | 25,016.234496 | 267 | 0 | 0 | pass |
| 88 | not enabled | `3.4.1` | 1500 | 725 | 0.000000 | 413 | 0 | 0 | pass |
| 88 | not enabled | `3.5.0-rc1` | 1500 | 725 | 0.000000 | 413 | 0 | 0 | pass |
| 88 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 725 | 0.000000 | 413 | 0 | 0 | pass |
| 89 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 723 | 17,693.477949 | 285 | 0 | 0 | pass |
| 89 | not enabled | `3.4.1` | 1500 | 703 | 0.000000 | 408 | 0 | 0 | pass |
| 89 | not enabled | `3.5.0-rc1` | 1500 | 703 | 0.000000 | 408 | 0 | 0 | pass |
| 89 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 703 | 0.000000 | 408 | 0 | 0 | pass |
| 90 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 717 | 22,208.316598 | 234 | 0 | 0 | pass |
| 90 | not enabled | `3.4.1` | 1500 | 703 | 0.000000 | 394 | 0 | 0 | pass |
| 90 | not enabled | `3.5.0-rc1` | 1500 | 703 | 0.000000 | 394 | 0 | 0 | pass |
| 90 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 703 | 0.000000 | 394 | 0 | 0 | pass |
| 91 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 738 | 22,683.036213 | 239 | 0 | 0 | pass |
| 91 | not enabled | `3.4.1` | 1500 | 714 | 0.000000 | 392 | 0 | 0 | pass |
| 91 | not enabled | `3.5.0-rc1` | 1500 | 714 | 0.000000 | 392 | 0 | 0 | pass |
| 91 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 714 | 0.000000 | 392 | 0 | 0 | pass |
| 92 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 711 | 24,623.646655 | 254 | 0 | 0 | pass |
| 92 | not enabled | `3.4.1` | 1501 | 736 | 0.000000 | 409 | 0 | 0 | pass |
| 92 | not enabled | `3.5.0-rc1` | 1501 | 736 | 0.000000 | 409 | 0 | 0 | pass |
| 92 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 736 | 0.000000 | 409 | 0 | 0 | pass |
| 93 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 708 | 21,325.867791 | 246 | 0 | 0 | pass |
| 93 | not enabled | `3.4.1` | 1500 | 705 | 0.000000 | 377 | 0 | 0 | pass |
| 93 | not enabled | `3.5.0-rc1` | 1500 | 705 | 0.000000 | 377 | 0 | 0 | pass |
| 93 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 705 | 0.000000 | 377 | 0 | 0 | pass |
| 94 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1503 | 708 | 29,597.236290 | 266 | 0 | 0 | pass |
| 94 | not enabled | `3.4.1` | 1501 | 692 | 0.000000 | 407 | 0 | 0 | pass |
| 94 | not enabled | `3.5.0-rc1` | 1501 | 692 | 0.000000 | 407 | 0 | 0 | pass |
| 94 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 692 | 0.000000 | 407 | 0 | 0 | pass |
| 95 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 709 | 28,024.824567 | 217 | 0 | 0 | pass |
| 95 | not enabled | `3.4.1` | 1502 | 717 | 0.000000 | 360 | 0 | 0 | pass |
| 95 | not enabled | `3.5.0-rc1` | 1502 | 717 | 0.000000 | 360 | 0 | 0 | pass |
| 95 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 717 | 0.000000 | 360 | 0 | 0 | pass |
| 96 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 736 | 23,167.728754 | 280 | 0 | 0 | pass |
| 96 | not enabled | `3.4.1` | 1502 | 715 | 0.000000 | 361 | 0 | 0 | pass |
| 96 | not enabled | `3.5.0-rc1` | 1502 | 715 | 0.000000 | 361 | 0 | 0 | pass |
| 96 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1502 | 715 | 0.000000 | 361 | 0 | 0 | pass |
| 97 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 710 | 22,239.187085 | 242 | 0 | 0 | pass |
| 97 | not enabled | `3.4.1` | 1500 | 722 | 0.000000 | 397 | 0 | 0 | pass |
| 97 | not enabled | `3.5.0-rc1` | 1500 | 722 | 0.000000 | 397 | 0 | 0 | pass |
| 97 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 722 | 0.000000 | 397 | 0 | 0 | pass |
| 98 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 725 | 18,336.404955 | 258 | 0 | 0 | pass |
| 98 | not enabled | `3.4.1` | 1501 | 738 | 0.000000 | 373 | 0 | 0 | pass |
| 98 | not enabled | `3.5.0-rc1` | 1501 | 738 | 0.000000 | 373 | 0 | 0 | pass |
| 98 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 738 | 0.000000 | 373 | 0 | 0 | pass |
| 99 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 733 | 26,418.844462 | 253 | 0 | 0 | pass |
| 99 | not enabled | `3.4.1` | 1501 | 721 | 0.000000 | 405 | 0 | 0 | pass |
| 99 | not enabled | `3.5.0-rc1` | 1501 | 721 | 0.000000 | 405 | 0 | 0 | pass |
| 99 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 721 | 0.000000 | 405 | 0 | 0 | pass |
| 100 | enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1501 | 722 | 20,653.113807 | 235 | 0 | 0 | pass |
| 100 | not enabled | `3.4.1` | 1500 | 730 | 0.000000 | 372 | 0 | 0 | pass |
| 100 | not enabled | `3.5.0-rc1` | 1500 | 730 | 0.000000 | 372 | 0 | 0 | pass |
| 100 | not enabled | `3.5.0-rc1+escrowburn.6fc9450` | 1500 | 730 | 0.000000 | 372 | 0 | 0 | pass |
