# EscrowBurn test report, appendix: listed-wallet, token, Batch and remaining cases on 3.5.0-rc1

Generated from `private-network/results-listed-wallets-350rc1-6fc9450.json` by `private-network/results-to-markdown.js`. Run of 2026-11-25, 16:19 to 17:16 UTC, on the test variant of the release candidate: upstream `3.5.0-rc1` plus the amendment, commit `6fc9450` of branch `feat/escrow-burn-3.5.0-rc1` (reports `3.5.0-rc1+escrowburn.6fc9450`; assertions enabled; see section 3 of the test report). Five validators; majority period 15 minutes; the starting ledger has the main network's amendments enabled.

This run repeats every case of `TEST-REPORT-appendix-listed-wallets-52a8b31.md` on the code moved onto the upstream release branch. In the tables, "the listed wallet" is Ripple Escrow Wallet #16 and, for the signer-list case, #17; the wallet "holding real escrows" is #02. In the token-setting cases a step for the ordinary owner has no expected result: its actual result is the expected result of the same step for the listed wallet. Section 7.19 of the test report describes the run and section 7.5 explains the cases. The run's own log is `private-network/logs-new-tests/listed-run-350rc1-6fc9450.log`.

Cases passed: **58 of 58**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 5 validators: 0 invariant failures, 0 fatal messages, 0 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 202 | 2026-11-25 16:20:31 | validators 1 to 4 vote yes | 4 of 5 asked | not enabled |
| 295 | 2026-11-25 16:25:12 | vote count at ledger 257 | 4 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 295 | 2026-11-25 16:25:12 | validator 5 votes yes | 5 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 515 | 2026-11-25 16:36:12 | vote count at ledger 513 | 5 of 5 asked | not enabled; 5 of 5 validators voting yes, more than 4 needed |
| 1025 | 2026-11-25 17:01:43 | amendment enabled |  | enabled |
| 1310 | 2026-11-25 17:16:03 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-11-25 16:36:10 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-11-25 17:01:43 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

## B. Vote counts

### voting-4-of-5: 4 of 5 validators voting yes (exactly 80%) is not a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 4 | 4 | ok |
| validators counted | 5 | 5 | ok |
| yes votes needed: more than | 4 | 4 | ok |
| the ledger records a majority for the amendment | false | false | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "none" | "none" | ok |

Checked at ledger 295.

### voting-5-of-5: 5 of 5 validators voting yes is a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 5 | 5 | ok |
| validators counted | 5 | 5 | ok |
| yes votes needed: more than | 4 | 4 | ok |
| the ledger records a majority for the amendment | true | true | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "got majority" | "got majority" | ok |

Checked at ledger 515. Majority recorded since 2026-11-25 16:36:02 UTC.

## C. Before the amendment is enabled

### pre-listed-locked: Listed wallet's locked escrow cannot be finished or cancelled yet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 204 | `A985AEA4A08D8CCF…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 206 | `CE173EFB4E237541…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 208 | `10E0C4BB9A3D942B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 204 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 208 | 0 | 0 | ok |

### pre-listed-unlocked: Listed wallet's unlocked escrow is delivered normally

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `r9NpyVfL…`, sequence 9001) | tesSUCCESS | tesSUCCESS | 210 | `661342F4EB494140…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 1208052674 drops (1,208.052674 XRP) | 1208052674 drops (1,208.052674 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 210 | 0 | 0 | ok |

### pre-listed-expired: Listed wallet's expired escrow can be cancelled back to its owner

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish after the cancel time | EscrowFinish (owner `rfWPPQBY…`, sequence 9002) | tecNO_PERMISSION | tecNO_PERMISSION | 212 | `56B1ED0C02606A54…` |
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9002) | tesSUCCESS | tesSUCCESS | 214 | `5C5599262786CDFC…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got it back | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 214 | 0 | 0 | ok |

### pre-listed-condition: Listed wallet's conditional escrow is delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 216 | `143BC2D45B480EC9…` |
| finish with the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004), with fulfilment | tesSUCCESS | tesSUCCESS | 218 | `21FD08AC391C9565…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 218 | 0 | 0 | ok |

### pre-listed-pays-bob: Listed wallet's unlocked escrow to another account is delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9006) | tesSUCCESS | tesSUCCESS | 220 | `8DD36B903A859A60…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received it | 1004000000000 drops (1,004,000 XRP) | 1004000000000 drops (1,004,000 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 220 | 0 | 0 | ok |

### pre-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 222 | `31E6DAD8D5A0D68B…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tecNO_PERMISSION | tecNO_PERMISSION | 224 | `68D70934AE5EC60D…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tesSUCCESS | tesSUCCESS | 235 | `9B7680D0AD5191C1…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000049999990 drops (1,000,049.99999 XRP) | 1000049999990 drops (1,000,049.99999 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 235 | 0 | 0 | ok |

### pre-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 237 | `8E77EC11C2575C1D…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 250 | `338931B6BB52EDD2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999949994910 drops (999,949.99491 XRP) | 999949994910 drops (999,949.99491 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 250 | 0 | 0 | ok |

### pre-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 251 | `2600E8A1CE5AB65A…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 252 | `54CEB804A084A0C8…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11), with fulfilment | tesSUCCESS | tesSUCCESS | 253 | `EF8814B03A929671…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000119999990 drops (1,000,119.99999 XRP) | 1000119999990 drops (1,000,119.99999 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 253 | 0 | 0 | ok |

### pre-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 254 | `075EE35654408330…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 264 | `7FF7658EBDA995E3…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 264 | 0 | 0 | ok |

## D. Before the amendment is enabled: transactions signed by a listed wallet

### lpre-payments: A listed wallet receives and sends ordinary payments

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| alice pays the listed wallet | Payment | tesSUCCESS | tesSUCCESS | 265 | `5D4E02605DEF379C…` |
| the listed wallet pays bob (signed with its test key) | Payment | tesSUCCESS | tesSUCCESS | 266 | `851AA58D295438A8…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is not enabled | false | false | ok |
| alice pays the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the payment | 1338050424 drops (1,338.050424 XRP) | 1338050424 drops (1,338.050424 XRP) | ok |
| payment in: drops destroyed beyond fees in ledger 265 | 0 | 0 | ok |
| the listed wallet pays bob (signed with its test key): result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received the payment | 1004000994950 drops (1,004,000.99495 XRP) | 1004000994950 drops (1,004,000.99495 XRP) | ok |
| listed wallet paid the amount and the fee | 1337050414 | 1337050414 | ok |
| payment out: drops destroyed beyond fees in ledger 266 | 0 | 0 | ok |

### lpre-own-escrow: A listed wallet's own new escrow is delivered at its time

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 10 XRP | tesSUCCESS | tesSUCCESS | 267 | `42E9D2149ABE8639…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tecNO_PERMISSION | tecNO_PERMISSION | 268 | `9D4E7A0D77DD9FF9…` |
| finish after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tesSUCCESS | tesSUCCESS | 278 | `88A95B1B562E7C4B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back | 1337050404 drops (1,337.050404 XRP) | 1337050404 drops (1,337.050404 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 278 | 0 | 0 | ok |

### lpre-own-cancel: A listed wallet cancels its own expired escrow and is refunded

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to carol | EscrowCreate of 20 XRP | tesSUCCESS | tesSUCCESS | 279 | `429F842CC5AEB362…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 3) | tesSUCCESS | tesSUCCESS | 291 | `5ED92B2D8187CF81…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back, less the fee | 1337050384 drops (1,337.050384 XRP) | 1337050384 drops (1,337.050384 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 291 | 0 | 0 | ok |

### lpre-carry-over: A listed wallet creates escrows that will outlive activation

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| locked for ten years, to carol | EscrowCreate of 25 XRP | tesSUCCESS | tesSUCCESS | 292 | `525D21A61C47FE7F…` |
| unlocks in 20 seconds, to itself | EscrowCreate of 30 XRP | tesSUCCESS | tesSUCCESS | 293 | `DA8B4D56292E77A1…` |
| expires in 40 seconds, to bob | EscrowCreate of 35 XRP | tesSUCCESS | tesSUCCESS | 294 | `1D01396FDA495005…` |
| one million XRP locked for ten years, by a wallet holding real escrows | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 295 | `4F8DFE4B105E95D9…` |

| Check | Expected | Actual | |
|---|---|---|---|
| locked for ten years, to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| unlocks in 20 seconds, to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| expires in 40 seconds, to bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| one million XRP locked for ten years, by a wallet holding real escrows: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| locked: escrow is in the ledger | true | true | ok |
| unlocked: escrow is in the ledger | true | true | ok |
| expired: escrow is in the ledger | true | true | ok |
| big: escrow is in the ledger | true | true | ok |

## E. Majority reached, amendment not yet enabled

### pending-majority-not-enabled: A majority alone changes nothing

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| the ledger records a majority for the amendment | true | true | ok |
| amendment is not enabled | false | false | ok |

### pending-listed-locked: Listed wallet's locked escrow cannot be finished or cancelled yet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 517 | `AD7A9B5830F345B7…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 518 | `A3D468A8D733D24E…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 519 | `0C34A0D3311434B6…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 517 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 519 | 0 | 0 | ok |

## F. A finish attempted ledger after ledger until activation

### race-first-moment: A finish attempted ledger after ledger succeeds only after activation

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| the ledger records the activation once | 1 | 1 | ok |
| attempts before the burn all refused as time-locked | ["tecNO_PERMISSION"] | ["tecNO_PERMISSION"] | ok |
| exactly one attempt succeeded | 1 | 1 | ok |
| every refused attempt was in a ledger up to the activation ledger | true | true | ok |
| the burn is in a ledger after the activation ledger | true | true | ok |
| ledgers between activation and the burn | true | true | ok |
| drops destroyed beyond fees in the burn's ledger | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| escrow removed from the ledger | false | false | ok |

347 attempts, each in a different ledger, from ledger 520 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1025. Burned in ledger 1026.

## G. After the amendment is enabled

### post-enabled: The amendment is enabled on the network

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |

### post-simulate: A dry run reports the burn without changing the ledger

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| simulate | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) |  | tesSUCCESS |  |  |

| Check | Expected | Actual | |
|---|---|---|---|
| simulated result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrow still in the ledger afterwards | true | true | ok |

### post-locked_both: Locked escrow is burned when finished by a third party

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 1027 | `A1FB3A79D0540767…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1028 | `76C8380763A35848…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1029 | `72241D2E3ADA45E6…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1027 | 7000000000 drops (7,000 XRP) | 7000000000 drops (7,000 XRP) | ok |
| owner's balance unchanged | 200991999 drops (200.991999 XRP) | 200991999 drops (200.991999 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| finish the same escrow again: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |
| cancel it after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-expired_post: Escrow past its cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1031 | `DF4E83C38407CB05…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1032 | `B782A4CE51FCB398…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1032 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1033 | `821B5F491397AA83…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1034 | `C8B44896B7EB3E1A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1034 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1035 | `D6A445A29B1BC222…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1036 | `502E1FBF2E7F69EA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1036 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1004000994920 drops (1,004,000.99492 XRP) | 1004000994920 drops (1,004,000.99492 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1037 | `6CE803CD48BB58BD…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1037 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1038 | `ABCC56B4C9A0C17D…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1039 | `97DCF5A97CEE706A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1039 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 1040 | `CF7CC22A7C5D2531…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1040 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 1041 | `12A9DC6770190061…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1041 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1042 | `71423A4137429E9E…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 1043 | `E1D9FFB38FDDACF9…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1042 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1045 | `957ECBACFBDC9FF8…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 1047 | `A79E7D1D09896D21…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1047 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1049 | `F68F2BD4493CB637…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tecNO_PERMISSION | tecNO_PERMISSION | 1051 | `6694AD8DA7A1568A…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 1061 | `0557B2B311D7E8D1…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 1061 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1063 | `826729DD567B927A…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 31) | tesSUCCESS | tesSUCCESS | 1075 | `F4351194816C16F4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 998749989710 drops (998,749.98971 XRP) | 998749989710 drops (998,749.98971 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 1075 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1077 | `3609084A78133882…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1079 | `235DEA68BF097EAE…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32), with fulfilment | tesSUCCESS | tesSUCCESS | 1081 | `8B1FBFEB08DD728A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 1081 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1083 | `3575900E4E343F52…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 33) | tesSUCCESS | tesSUCCESS | 1092 | `D8DD357F90BF3CFA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 1327050354 drops (1,327.050354 XRP) | 1327050354 drops (1,327.050354 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 1092 | 0 | 0 | ok |

## H. After the amendment is enabled: escrows created by a listed wallet

### lpost-carried-over: Escrows a listed wallet created before activation are burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the owner cancels its expired escrow | EscrowCancel (owner `rw2hzLZg…`, sequence 7) | tecNO_PERMISSION | tecNO_PERMISSION | 1094 | `80570A949B493E2C…` |
| finish the expired one | EscrowFinish (owner `rw2hzLZg…`, sequence 7) | tesSUCCESS | tesSUCCESS | 1096 | `63D930F054D24361…` |
| finish the unlocked one | EscrowFinish (owner `rw2hzLZg…`, sequence 6) | tesSUCCESS | tesSUCCESS | 1098 | `BCC0A77A93219004…` |
| finish the locked one | EscrowFinish (owner `rw2hzLZg…`, sequence 5) | tesSUCCESS | tesSUCCESS | 1099 | `99C7DC53509E858D…` |
| finish the one-million one | EscrowFinish (owner `r9UUEXn3…`, sequence 1) | tesSUCCESS | tesSUCCESS | 1100 | `5F723B17A78275CB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| the owner cancels its expired escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish the expired one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the expired one: drops destroyed beyond fees in ledger 1096 | 35000000 drops (35 XRP) | 35000000 drops (35 XRP) | ok |
| finish the expired one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the expired one: owner's object count fell by one | 2 | 2 | ok |
| finish the expired one: escrow removed from the ledger | false | false | ok |
| finish the expired one: destination received nothing | 1004000989860 drops (1,004,000.98986 XRP) | 1004000989860 drops (1,004,000.98986 XRP) | ok |
| finish the unlocked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the unlocked one: drops destroyed beyond fees in ledger 1098 | 30000000 drops (30 XRP) | 30000000 drops (30 XRP) | ok |
| finish the unlocked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the unlocked one: owner's object count fell by one | 1 | 1 | ok |
| finish the unlocked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the locked one: drops destroyed beyond fees in ledger 1099 | 25000000 drops (25 XRP) | 25000000 drops (25 XRP) | ok |
| finish the locked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the locked one: owner's object count fell by one | 0 | 0 | ok |
| finish the locked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: destination received nothing | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| finish the one-million one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the one-million one: drops destroyed beyond fees in ledger 1100 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| finish the one-million one: owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |
| finish the one-million one: owner's object count fell by one | 11 | 11 | ok |
| finish the one-million one: escrow removed from the ledger | false | false | ok |

### lpost-create-then-burn: An escrow a listed wallet creates after activation can be burned at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years | EscrowCreate of 100 XRP | tesSUCCESS | tesSUCCESS | 1101 | `D834AF346F3A9745…` |
| carol finishes it straight away | EscrowFinish (owner `rw2hzLZg…`, sequence 9) | tesSUCCESS | tesSUCCESS | 1102 | `BB420E801A8B54EF…` |
| cancel after the burn | EscrowCancel (owner `rw2hzLZg…`, sequence 9) | tecNO_TARGET | tecNO_TARGET | 1103 | `5F82306C1C6689B2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| creating it took the XRP out of the wallet | 1227050334 | 1227050334 | ok |
| the wallet owns one more object | 1 | 1 | ok |
| carol finishes it straight away: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol finishes it straight away: drops destroyed beyond fees in ledger 1102 | 100000000 drops (100 XRP) | 100000000 drops (100 XRP) | ok |
| carol finishes it straight away: owner's balance unchanged | 1227050334 drops (1,227.050334 XRP) | 1227050334 drops (1,227.050334 XRP) | ok |
| carol finishes it straight away: owner's object count fell by one | 0 | 0 | ok |
| carol finishes it straight away: escrow removed from the ledger | false | false | ok |
| the wallet did not get the XRP back | 1227050334 | 1227050334 | ok |
| cancel after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### lpost-to-other-after-time: A new escrow to another account is burned even after its time, when its destination finishes it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to bob | EscrowCreate of 50 XRP | tesSUCCESS | tesSUCCESS | 1104 | `B2F15B41B5214A06…` |
| bob, the destination, finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 11) | tesSUCCESS | tesSUCCESS | 1113 | `F482A1A19E30065F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: drops destroyed beyond fees in ledger 1113 | 50000000 drops (50 XRP) | 50000000 drops (50 XRP) | ok |
| bob, the destination, finishes it after its time: owner's balance unchanged | 1177050314 drops (1,177.050314 XRP) | 1177050314 drops (1,177.050314 XRP) | ok |
| bob, the destination, finishes it after its time: owner's object count fell by one | 0 | 0 | ok |
| bob, the destination, finishes it after its time: escrow removed from the ledger | false | false | ok |
| bob, the destination, finishes it after its time: destination received nothing | 1004000989850 drops (1,004,000.98985 XRP) | 1004000989850 drops (1,004,000.98985 XRP) | ok |

### lpost-owner-finishes: The owner finishing its own escrow burns it too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 40 XRP | tesSUCCESS | tesSUCCESS | 1114 | `A5D7738A2A4FDA90…` |
| the listed wallet finishes it itself | EscrowFinish (owner `rw2hzLZg…`, sequence 12) | tesSUCCESS | tesSUCCESS | 1123 | `31D49CC9368D799F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: drops destroyed beyond fees in ledger 1123 | 40000000 drops (40 XRP) | 40000000 drops (40 XRP) | ok |
| the listed wallet finishes it itself: owner's balance unchanged | 1137050294 drops (1,137.050294 XRP) | 1137050294 drops (1,137.050294 XRP) | ok |
| the listed wallet finishes it itself: owner's object count fell by one | 0 | 0 | ok |
| the listed wallet finishes it itself: escrow removed from the ledger | false | false | ok |

### lpost-owner-cancels: The owner cannot cancel its new escrow, expired or not

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow that expires | EscrowCreate of 45 XRP | tesSUCCESS | tesSUCCESS | 1124 | `8DE8CE6840A85EA1…` |
| the owner cancels before the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1126 | `D64F497A1A031DCD…` |
| the owner cancels after the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1135 | `E3F697488FC78962…` |
| someone else cancels | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1136 | `FB10B40EAA08DC64…` |
| finish | EscrowFinish (owner `rw2hzLZg…`, sequence 14) | tesSUCCESS | tesSUCCESS | 1137 | `F46196AFD6C7F83D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow that expires: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the owner cancels before the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the owner cancels after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the refused cancel returned nothing | 1092050264 | 1092050264 | ok |
| someone else cancels: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1137 | 45000000 drops (45 XRP) | 45000000 drops (45 XRP) | ok |
| finish: owner's balance unchanged | 1092050264 drops (1,092.050264 XRP) | 1092050264 drops (1,092.050264 XRP) | ok |
| finish: owner's object count fell by one | 0 | 0 | ok |
| finish: escrow removed from the ledger | false | false | ok |

### lpost-conditional: A new conditional escrow needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates a conditional escrow to carol | EscrowCreate of 55 XRP | tesSUCCESS | tesSUCCESS | 1138 | `5B410B4D4BC95C94…` |
| finish without the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1139 | `9760E19F540E3C34…` |
| finish with the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17), with fulfilment | tesSUCCESS | tesSUCCESS | 1140 | `74BF485C4C09D8B5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates a conditional escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish with the fulfilment: drops destroyed beyond fees in ledger 1140 | 55000000 drops (55 XRP) | 55000000 drops (55 XRP) | ok |
| finish with the fulfilment: owner's balance unchanged | 1037050254 drops (1,037.050254 XRP) | 1037050254 drops (1,037.050254 XRP) | ok |
| finish with the fulfilment: owner's object count fell by one | 0 | 0 | ok |
| finish with the fulfilment: escrow removed from the ledger | false | false | ok |
| finish with the fulfilment: destination received nothing | 1000239999950 drops (1,000,239.99995 XRP) | 1000239999950 drops (1,000,239.99995 XRP) | ok |

### lpost-real-wallet-new: A wallet holding real escrows creates a new one: burnable at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| one million XRP to itself, locked for ten years | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 1141 | `CF5B9BF958DC553E…` |
| alice finishes it | EscrowFinish (owner `r9UUEXn3…`, sequence 2) | tesSUCCESS | tesSUCCESS | 1142 | `A2AB6FA579A74E00…` |

| Check | Expected | Actual | |
|---|---|---|---|
| one million XRP to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: drops destroyed beyond fees in ledger 1142 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| alice finishes it: owner's balance unchanged | 498000219727535 drops (498,000,219.727535 XRP) | 498000219727535 drops (498,000,219.727535 XRP) | ok |
| alice finishes it: owner's object count fell by one | 11 | 11 | ok |
| alice finishes it: escrow removed from the ledger | false | false | ok |
| the wallet is one million XRP and the fee poorer | 498000219727535 | 498000219727535 | ok |

### lpost-ordinary: A listed wallet's other transactions work as before

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet pays carol | Payment | tesSUCCESS | tesSUCCESS | 1143 | `F36E6A6D93D8AAB1…` |
| the listed wallet changes a setting | AccountSet | tesSUCCESS | tesSUCCESS | 1144 | `F1DB4ABD7A80A35A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet pays carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol received the payment | 1000241999950 drops (1,000,241.99995 XRP) | 1000241999950 drops (1,000,241.99995 XRP) | ok |
| payment: drops destroyed beyond fees in ledger 1143 | 0 | 0 | ok |
| the listed wallet changes a setting: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| account setting: drops destroyed beyond fees in ledger 1144 | 0 | 0 | ok |
| the wallet paid only the amount and two fees | 1035050234 | 1035050234 | ok |

## I. Token escrows owned by a listed wallet

### tokens-setup: carol issues a token to a listed wallet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol allows her token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1145 | `EDE8014BC886F082…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1146 | `27D417B64CE2BD72…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1147 | `2AEAD77326DA581B…` |
| carol pays the listed wallet 100 USD | Payment | tesSUCCESS | tesSUCCESS | 1148 | `3A86C2794F772897…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| carol allows her token to be escrowed: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol pays the listed wallet 100 USD: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet holds 100 USD | "100" | "100" | ok |

### tokens-iou-delivered: A listed wallet's token escrow keeps its time lock and is delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet escrows 10 USD for bob | EscrowCreate of 10 USD | tesSUCCESS | tesSUCCESS | 1149 | `5F19EE85948F291E…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tecNO_PERMISSION | tecNO_PERMISSION | 1150 | `3BB607EFE6144D6A…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tesSUCCESS | tesSUCCESS | 1160 | `40C090B8607D78EB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 10 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "90" | "90" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| refused finish: drops destroyed beyond fees in ledger 1150 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 10 USD | "10" | "10" | ok |
| listed wallet holds 90 USD | "90" | "90" | ok |
| finish: drops destroyed beyond fees in ledger 1160 | 0 | 0 | ok |

### tokens-iou-cancelled: A listed wallet's expired token escrow can be cancelled

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet escrows 5 USD for bob | EscrowCreate of 5 USD | tesSUCCESS | tesSUCCESS | 1162 | `BD6CE9506A8E1B71…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 22) | tesSUCCESS | tesSUCCESS | 1173 | `A8D4FCE853FA2BE9…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 5 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "85" | "85" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet holds 90 USD again | "90" | "90" | ok |
| bob still holds 10 USD | "10" | "10" | ok |
| cancel: drops destroyed beyond fees in ledger 1173 | 0 | 0 | ok |

### tokens-mpt-delivered: A listed wallet's MPT escrow keeps its time lock and is delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred | MPTokenIssuanceCreate | tesSUCCESS | tesSUCCESS | 1175 | `8448DB8F96A4A7F3…` |
| the listed wallet agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1177 | `45388A9BF3BDA540…` |
| bob agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1179 | `BB28454B45388F58…` |
| carol pays the listed wallet 1000 units | Payment | tesSUCCESS | tesSUCCESS | 1181 | `02E42877D039F893…` |
| the listed wallet escrows 100 units for bob | EscrowCreate of 100 units of an MPT | tesSUCCESS | tesSUCCESS | 1183 | `B7761CF4B765B1F9…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tecNO_PERMISSION | tecNO_PERMISSION | 1185 | `1F12BEFA88BD9E3A…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tesSUCCESS | tesSUCCESS | 1194 | `A0E4933709C3360D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol pays the listed wallet 1000 units: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet escrows 100 units for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable units | 900 | 900 | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| refused finish: drops destroyed beyond fees in ledger 1185 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 100 units | 100 | 100 | ok |
| listed wallet holds 900 units | 900 | 900 | ok |
| finish: drops destroyed beyond fees in ledger 1194 | 0 | 0 | ok |

MPT issuance: `00000008DE9541D71E0E9328A5566EA34B9312442FF1BB3E`.

## J. Burns inside Batch transactions

### batch-two-burns: Two burns in one all-or-nothing Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1196 | `7D77B3A53C7D76D1…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1196 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| first escrow removed | false | false | ok |
| second escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |
| bob, the second escrow's destination, received nothing | 1004000989810 drops (1,004,000.98981 XRP) | 1004000989810 drops (1,004,000.98981 XRP) | ok |

### batch-burn-and-payment: A burn and an ordinary payment in one Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1198 | `3710044FF3C6BB5D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1198 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000248999910 drops (1,000,248.99991 XRP) | 1000248999910 drops (1,000,248.99991 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1200 | `1E0F5CD6D6A436BE…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1200 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1202 | `28B26304EEE3ACBD…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1202 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## K. Remaining cases: signer lists, other Batch modes, credentials, token settings

### gaps-signer-list: A listed wallet controlled by a 4-of-8 signer list, as on the main network

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| alice pays the listed wallet 1,000 XRP to work with | Payment | tesSUCCESS | tesSUCCESS | 1204 | `6359E7899A3D1FE4…` |
| the listed wallet sets a signer list of eight, any four to sign | SignerListSet | tesSUCCESS | tesSUCCESS | 1205 | `02E086CF10CFF43B…` |
| three signers try to create an escrow | EscrowCreate of 60 XRP, multi-signed by 3 signers | tefBAD_QUORUM | tefBAD_QUORUM |  | `53E65D0F00BC3A25…` |
| four signers create an escrow, locked for ten years | EscrowCreate of 60 XRP, multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1206 | `824149F8F51EF0C5…` |
| four signers cancel it | EscrowCancel (owner `rDqGA2Gf…`, sequence 2), multi-signed by 4 signers | tecNO_PERMISSION | tecNO_PERMISSION | 1207 | `640566EC4FBF9BAE…` |
| an unrelated account finishes it | EscrowFinish (owner `rDqGA2Gf…`, sequence 2) | tesSUCCESS | tesSUCCESS | 1208 | `9A495EC92922B63F…` |
| four other signers create a second escrow | EscrowCreate of 65 XRP, multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1209 | `382698B52A8F8B03…` |
| four signers finish it for the listed wallet | EscrowFinish (owner `rDqGA2Gf…`, sequence 4), multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1210 | `6B9C82845B50530D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| alice pays the listed wallet 1,000 XRP to work with: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet sets a signer list of eight, any four to sign: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| three signers try to create an escrow: result | "tefBAD_QUORUM" | "tefBAD_QUORUM" | ok |
| four signers create an escrow, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| creating it took the XRP out of the wallet | 1139987329 | 1139987329 | ok |
| four signers cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| an unrelated account finishes it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| an unrelated account finishes it: drops destroyed beyond fees in ledger 1208 | 60000000 drops (60 XRP) | 60000000 drops (60 XRP) | ok |
| an unrelated account finishes it: owner's balance unchanged | 1139987229 drops (1,139.987229 XRP) | 1139987229 drops (1,139.987229 XRP) | ok |
| an unrelated account finishes it: owner's object count fell by one | 1 | 1 | ok |
| an unrelated account finishes it: escrow removed from the ledger | false | false | ok |
| four other signers create a second escrow: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| four signers finish it for the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| four signers finish it for the listed wallet: drops destroyed beyond fees in ledger 1210 | 65000000 drops (65 XRP) | 65000000 drops (65 XRP) | ok |
| four signers finish it for the listed wallet: owner's balance unchanged | 1074987029 drops (1,074.987029 XRP) | 1074987029 drops (1,074.987029 XRP) | ok |
| four signers finish it for the listed wallet: owner's object count fell by one | 1 | 1 | ok |
| four signers finish it for the listed wallet: escrow removed from the ledger | false | false | ok |

### gaps-batch-modes: The two other Batch modes: only one, and until failure

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates escrow 1 | EscrowCreate of 11 XRP | tesSUCCESS | tesSUCCESS | 1211 | `DA0E97F70340B186…` |
| the listed wallet creates escrow 2 | EscrowCreate of 12 XRP | tesSUCCESS | tesSUCCESS | 1212 | `D561F2CAA83A1F9B…` |
| the listed wallet creates escrow 3 | EscrowCreate of 13 XRP | tesSUCCESS | tesSUCCESS | 1213 | `F18E01D66D8F82A2…` |
| only-one batch | Batch (only one: EscrowFinish of sequence 9999; EscrowFinish of sequence 26; EscrowFinish of sequence 27) | tesSUCCESS | tesSUCCESS | 1214 | `CB070EBB74CD5CA1…` |
| until-failure batch | Batch (until failure: EscrowFinish of sequence 27; EscrowFinish of sequence 9999; EscrowFinish of sequence 28) | tesSUCCESS | tesSUCCESS | 1215 | `6C81D9BE6E51B5F6…` |
| escrow 3 finished on its own | EscrowFinish (owner `rw2hzLZg…`, sequence 28) | tesSUCCESS | tesSUCCESS | 1216 | `0D3D3FB09A7A4F13…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates escrow 1: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet creates escrow 2: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet creates escrow 3: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| only-one batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| only-one batch: inner transactions recorded in the ledger | [["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| only-one batch: drops destroyed beyond fees in ledger 1214 | 11000000 drops (11 XRP) | 11000000 drops (11 XRP) | ok |
| escrow 1 removed | false | false | ok |
| escrow 2 still in the ledger | true | true | ok |
| until-failure batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| until-failure batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"]] | ok |
| until-failure batch: drops destroyed beyond fees in ledger 1215 | 12000000 drops (12 XRP) | 12000000 drops (12 XRP) | ok |
| escrow 2 removed | false | false | ok |
| escrow 3 still in the ledger | true | true | ok |
| escrow 3 finished on its own: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrow 3 finished on its own: drops destroyed beyond fees in ledger 1216 | 13000000 drops (13 XRP) | 13000000 drops (13 XRP) | ok |
| escrow 3 finished on its own: owner's balance unchanged | 999050144 drops (999.050144 XRP) | 999050144 drops (999.050144 XRP) | ok |
| escrow 3 finished on its own: owner's object count fell by one | 2 | 2 | ok |
| escrow 3 finished on its own: escrow removed from the ledger | false | false | ok |

### gaps-credentials: Credentials on a burn are checked as on any finish

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol issues a credential to alice | CredentialCreate | tesSUCCESS | tesSUCCESS | 1217 | `36B201F15907A1C6…` |
| the listed wallet creates an escrow, locked for ten years | EscrowCreate of 14 XRP | tesSUCCESS | tesSUCCESS | 1218 | `45F8C2570F33A600…` |
| alice finishes it, naming the credential she has not accepted | EscrowFinish (owner `rw2hzLZg…`, sequence 29) | tecBAD_CREDENTIALS | tecBAD_CREDENTIALS | 1219 | `5BB903612FB29C25…` |
| alice accepts the credential | CredentialAccept | tesSUCCESS | tesSUCCESS | 1220 | `CF38716DDF99A93B…` |
| alice finishes it, naming the accepted credential | EscrowFinish (owner `rw2hzLZg…`, sequence 29) | tesSUCCESS | tesSUCCESS | 1221 | `D307FB8752CFF432…` |

| Check | Expected | Actual | |
|---|---|---|---|
| carol issues a credential to alice: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the credential is in the ledger | 1 | 1 | ok |
| the listed wallet creates an escrow, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the credential she has not accepted: result | "tecBAD_CREDENTIALS" | "tecBAD_CREDENTIALS" | ok |
| refused finish: drops destroyed beyond fees in ledger 1219 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |
| alice accepts the credential: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the accepted credential: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the accepted credential: drops destroyed beyond fees in ledger 1221 | 14000000 drops (14 XRP) | 14000000 drops (14 XRP) | ok |
| alice finishes it, naming the accepted credential: owner's balance unchanged | 985050134 drops (985.050134 XRP) | 985050134 drops (985.050134 XRP) | ok |
| alice finishes it, naming the accepted credential: owner's object count fell by one | 2 | 2 | ok |
| alice finishes it, naming the accepted credential: escrow removed from the ledger | false | false | ok |

### gaps-token-transfer-fee: Token with a transfer fee: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| frank allows the token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1222 | `58ECBD8A31AEFDA1…` |
| frank sets a transfer fee of 1% | AccountSet | tesSUCCESS | tesSUCCESS | 1223 | `7CADFE078CDF405C…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1224 | `11DA576E66A0D906…` |
| alice opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1225 | `802039FAC12DD7C0…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1226 | `407D372035180A1B…` |
| frank pays alice 100 EUR | Payment | tesSUCCESS | tesSUCCESS | 1227 | `D04FB4AAAB86408E…` |
| frank pays the listed wallet 100 EUR | Payment | tesSUCCESS | tesSUCCESS | 1228 | `DD7B08885C576949…` |
| ordinary owner: escrows 10 EUR for bob | EscrowCreate of 10 EUR |  | tesSUCCESS | 1229 | `615800915380971D…` |
| listed wallet: escrows 10 EUR for bob | EscrowCreate of 10 EUR | tesSUCCESS | tesSUCCESS | 1230 | `2E0C32F8AE4F6521…` |
| ordinary owner's escrow: bob finishes it after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 69) |  | tesSUCCESS | 1239 | `6F652E94E03A3E73…` |
| listed wallet's escrow: bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 31) | tesSUCCESS | tesSUCCESS | 1240 | `7241478D0214B8B6…` |

| Check | Expected | Actual | |
|---|---|---|---|
| frank allows the token to be escrowed: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank sets a transfer fee of 1%: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank pays alice 100 EUR: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank pays the listed wallet 100 EUR: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet: escrows 10 EUR for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrows 10 EUR for bob: created for both owners, or for neither | false | false | ok |
| listed wallet's escrow: bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it after its time: drops destroyed beyond fees in ledger 1240 | 0 | 0 | ok |
| both owners hold the same amount afterwards | "90" | "90" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |

### gaps-token-frozen: Token line frozen by the issuer: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| ordinary owner: escrows 10 EUR for bob | EscrowCreate of 10 EUR |  | tesSUCCESS | 1241 | `BC08C0F6E3854BD6…` |
| listed wallet: escrows 10 EUR for bob | EscrowCreate of 10 EUR | tesSUCCESS | tesSUCCESS | 1242 | `9C6C1F984B70D7DF…` |
| frank freezes the trust line of the ordinary owner | TrustSet | tesSUCCESS | tesSUCCESS | 1243 | `F34BCAC278590CA9…` |
| frank freezes the trust line of the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1244 | `EC7788B0460881F4…` |
| ordinary owner's escrow: bob finishes it while the owner's line is frozen | EscrowFinish (owner `rDtjeuUa…`, sequence 70) |  | tesSUCCESS | 1251 | `D8C526B69762E4DD…` |
| listed wallet's escrow: bob finishes it while the owner's line is frozen | EscrowFinish (owner `rw2hzLZg…`, sequence 32) | tesSUCCESS | tesSUCCESS | 1253 | `711149232783BB3B…` |
| frank unfreezes the trust line of the ordinary owner | TrustSet | tesSUCCESS | tesSUCCESS | 1255 | `BB0CAF564AB0514F…` |
| frank unfreezes the trust line of the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1257 | `1EFD495812C24FD2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| listed wallet: escrows 10 EUR for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrows 10 EUR for bob: created for both owners, or for neither | false | false | ok |
| frank freezes the trust line of the ordinary owner: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank freezes the trust line of the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it while the owner's line is frozen: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it while the owner's line is frozen: drops destroyed beyond fees in ledger 1253 | 0 | 0 | ok |
| frank unfreezes the trust line of the ordinary owner: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank unfreezes the trust line of the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| both owners hold the same amount afterwards | "80" | "80" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |

### gaps-token-authorized: Token that needs the issuer's authorization: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| a new issuer account, grace, is funded | Payment | tesSUCCESS | tesSUCCESS | 1259 | `EAA2CD54FDCC8021…` |
| grace requires authorization of holders | AccountSet | tesSUCCESS | tesSUCCESS | 1261 | `74DB6B27858292EB…` |
| grace allows the token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1263 | `9F63E400B5A7264A…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1264 | `CF95B5950077882A…` |
| grace authorizes the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1266 | `9DD8C903EFA925CA…` |
| alice opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1268 | `FC2A0650C0A9ED2B…` |
| grace authorizes alice | TrustSet | tesSUCCESS | tesSUCCESS | 1270 | `DAD9F777FE00C61F…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1272 | `18D10E01A82D166C…` |
| grace authorizes bob | TrustSet | tesSUCCESS | tesSUCCESS | 1274 | `B6B2D018D21007FA…` |
| grace pays alice 100 GBP | Payment | tesSUCCESS | tesSUCCESS | 1276 | `540A9ED17D390FD6…` |
| grace pays the listed wallet 100 GBP | Payment | tesSUCCESS | tesSUCCESS | 1278 | `B64D941E9D56BDB0…` |
| ordinary owner: escrows 10 GBP for bob, who is authorized | EscrowCreate of 10 GBP |  | tesSUCCESS | 1280 | `2C593A2DEA91F753…` |
| listed wallet: escrows 10 GBP for bob, who is authorized | EscrowCreate of 10 GBP | tesSUCCESS | tesSUCCESS | 1281 | `A5552555A8BADCA9…` |
| ordinary owner's escrow: bob finishes it after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 72) |  | tesSUCCESS | 1288 | `443384540BFE2EA6…` |
| listed wallet's escrow: bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 34) | tesSUCCESS | tesSUCCESS | 1289 | `D5F72F4F7246486E…` |
| ordinary owner: escrows 10 GBP for carol, who is not authorized | EscrowCreate of 10 GBP |  | tecNO_LINE | 1290 | `B30B77159F51374F…` |
| listed wallet: escrows 10 GBP for carol, who is not authorized | EscrowCreate of 10 GBP | tecNO_LINE | tecNO_LINE | 1291 | `083BD5B976BDC70D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| a new issuer account, grace, is funded: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| grace requires authorization of holders: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| grace allows the token to be escrowed: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| grace authorizes the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| grace authorizes alice: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob opens a trust line: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| grace authorizes bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| grace pays alice 100 GBP: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| grace pays the listed wallet 100 GBP: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet: escrows 10 GBP for bob, who is authorized: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrows 10 GBP for bob, who is authorized: created for both owners, or for neither | false | false | ok |
| listed wallet's escrow: bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it after its time: drops destroyed beyond fees in ledger 1289 | 0 | 0 | ok |
| both owners hold the same amount afterwards | "90" | "90" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |
| listed wallet: escrows 10 GBP for carol, who is not authorized: result | "tecNO_LINE" | "tecNO_LINE" | ok |
| escrows 10 GBP for carol, who is not authorized: created for both owners, or for neither | true | true | ok |
| both owners hold the same amount in the end | "90" | "90" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |

## L. Burning every real escrow copy, and the audit

### burnall-all-real: Every remaining copy of a real escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1302 to 1310 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,497,934,444.961819 XRP. Supply after: 68,897,934,444.960779 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1310) | 68897934444960779 drops (68,897,934,444.960779 XRP) | 68897934444960779 drops (68,897,934,444.960779 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 5 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1310, hash `CBCAE458D9B3B441AB581309241661CF8285967D4D90B17BDB04F177499BC1F4`. Supply at start: 100,000,000,000 XRP. Supply now: 68,897,934,444.960779 XRP. Removed in total: 31,102,065,555.039221 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.
