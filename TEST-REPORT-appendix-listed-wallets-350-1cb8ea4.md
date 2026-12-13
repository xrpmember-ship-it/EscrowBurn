# EscrowBurn test report, appendix: listed-wallet, token, Batch and remaining cases on 3.5.0

Generated from `private-network/results-listed-wallets-350-1cb8ea4.json` by `private-network/results-to-markdown.js`. Run of 2026-12-13, 04:47 to 05:45 UTC, on the test variant of the release build: upstream `3.5.0` plus the amendment, commit `1cb8ea4` of branch `feat/escrow-burn-3.5.0` (reports `3.5.0+escrowburn.1cb8ea4`; assertions enabled; see section 3 of the test report). Five validators.

This run repeats every case of `TEST-REPORT-appendix-listed-wallets-350rc1-6fc9450.md` on the code moved onto the final upstream release. In the tables, "the listed wallet" is Ripple Escrow Wallet #16 and, for the signer-list case, #17; the wallet "holding real escrows" is #02. In the token-setting cases a step for the ordinary owner has no expected result: its actual result is the expected result of the same step for the listed wallet.

Cases passed: **58 of 58**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 5 validators: 0 invariant failures, 0 fatal messages, 0 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 202 | 2026-12-13 04:49:00 | validators 1 to 4 vote yes | 4 of 5 asked | not enabled |
| 283 | 2026-12-13 04:52:52 | vote count at ledger 257 | 4 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 283 | 2026-12-13 04:52:52 | validator 5 votes yes | 5 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 515 | 2026-12-13 05:04:40 | vote count at ledger 513 | 5 of 5 asked | not enabled; 5 of 5 validators voting yes, more than 4 needed |
| 1025 | 2026-12-13 05:30:20 | amendment enabled |  | enabled |
| 1325 | 2026-12-13 05:45:20 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-12-13 05:04:32 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-12-13 05:30:20 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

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

Checked at ledger 283.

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

Checked at ledger 515. Majority recorded since 2026-12-13 05:04:31 UTC.

## C. Before the amendment is enabled

### pre-listed-locked: Listed wallet's locked escrow cannot be finished or cancelled yet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 204 | `A985AEA4A08D8CCF…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 205 | `CE173EFB4E237541…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 206 | `8AD9575479C5F520…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 204 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 206 | 0 | 0 | ok |

### pre-listed-unlocked: Listed wallet's unlocked escrow is delivered normally

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `r9NpyVfL…`, sequence 9001) | tesSUCCESS | tesSUCCESS | 207 | `EBBC859915502B01…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 1208052674 drops (1,208.052674 XRP) | 1208052674 drops (1,208.052674 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 207 | 0 | 0 | ok |

### pre-listed-expired: Listed wallet's expired escrow can be cancelled back to its owner

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish after the cancel time | EscrowFinish (owner `rfWPPQBY…`, sequence 9002) | tecNO_PERMISSION | tecNO_PERMISSION | 208 | `A24CDC5850C4AD9A…` |
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9002) | tesSUCCESS | tesSUCCESS | 209 | `407A7A0753571DE8…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got it back | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 209 | 0 | 0 | ok |

### pre-listed-condition: Listed wallet's conditional escrow is delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 210 | `B6788B1579FEC3AC…` |
| finish with the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004), with fulfilment | tesSUCCESS | tesSUCCESS | 211 | `AD659ECA696E5F2E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 211 | 0 | 0 | ok |

### pre-listed-pays-bob: Listed wallet's unlocked escrow to another account is delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9006) | tesSUCCESS | tesSUCCESS | 212 | `59474038C0C8FB09…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received it | 1004000000000 drops (1,004,000 XRP) | 1004000000000 drops (1,004,000 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 212 | 0 | 0 | ok |

### pre-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 213 | `361CA2DC4D3C8259…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tecNO_PERMISSION | tecNO_PERMISSION | 214 | `CA5854E00930D532…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tesSUCCESS | tesSUCCESS | 226 | `8157666883171105…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000049999990 drops (1,000,049.99999 XRP) | 1000049999990 drops (1,000,049.99999 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 226 | 0 | 0 | ok |

### pre-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 227 | `B4F010DE36605C0D…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 239 | `B641A28551DD0E07…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999949994910 drops (999,949.99491 XRP) | 999949994910 drops (999,949.99491 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 239 | 0 | 0 | ok |

### pre-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 240 | `2CF578C60EF2D59F…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 242 | `28E87211F1A2E6D9…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11), with fulfilment | tesSUCCESS | tesSUCCESS | 243 | `C85AA9D2A5AE5AFC…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000119999990 drops (1,000,119.99999 XRP) | 1000119999990 drops (1,000,119.99999 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 243 | 0 | 0 | ok |

### pre-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 244 | `1CA46723E7ADB65F…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 252 | `D597ECBAD1FA475F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 252 | 0 | 0 | ok |

## D. Before the amendment is enabled: transactions signed by a listed wallet

### lpre-payments: A listed wallet receives and sends ordinary payments

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| alice pays the listed wallet | Payment | tesSUCCESS | tesSUCCESS | 253 | `13E02DB45A528730…` |
| the listed wallet pays bob (signed with its test key) | Payment | tesSUCCESS | tesSUCCESS | 254 | `0A35712C6E2232D7…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is not enabled | false | false | ok |
| alice pays the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the payment | 1338050424 drops (1,338.050424 XRP) | 1338050424 drops (1,338.050424 XRP) | ok |
| payment in: drops destroyed beyond fees in ledger 253 | 0 | 0 | ok |
| the listed wallet pays bob (signed with its test key): result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received the payment | 1004000994950 drops (1,004,000.99495 XRP) | 1004000994950 drops (1,004,000.99495 XRP) | ok |
| listed wallet paid the amount and the fee | 1337050414 | 1337050414 | ok |
| payment out: drops destroyed beyond fees in ledger 254 | 0 | 0 | ok |

### lpre-own-escrow: A listed wallet's own new escrow is delivered at its time

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 10 XRP | tesSUCCESS | tesSUCCESS | 255 | `08A215C4A099D3F7…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tecNO_PERMISSION | tecNO_PERMISSION | 256 | `902688EC225D1AE0…` |
| finish after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tesSUCCESS | tesSUCCESS | 266 | `840DDBE52709B2CC…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back | 1337050404 drops (1,337.050404 XRP) | 1337050404 drops (1,337.050404 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 266 | 0 | 0 | ok |

### lpre-own-cancel: A listed wallet cancels its own expired escrow and is refunded

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to carol | EscrowCreate of 20 XRP | tesSUCCESS | tesSUCCESS | 267 | `C6FEA0ED6926E554…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 3) | tesSUCCESS | tesSUCCESS | 279 | `5D2B16626E1808A2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back, less the fee | 1337050384 drops (1,337.050384 XRP) | 1337050384 drops (1,337.050384 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 279 | 0 | 0 | ok |

### lpre-carry-over: A listed wallet creates escrows that will outlive activation

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| locked for ten years, to carol | EscrowCreate of 25 XRP | tesSUCCESS | tesSUCCESS | 280 | `6410AB8C6ECC040F…` |
| unlocks in 20 seconds, to itself | EscrowCreate of 30 XRP | tesSUCCESS | tesSUCCESS | 281 | `B40DC5253864EBA0…` |
| expires in 40 seconds, to bob | EscrowCreate of 35 XRP | tesSUCCESS | tesSUCCESS | 282 | `D257E94185037943…` |
| one million XRP locked for ten years, by a wallet holding real escrows | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 283 | `32E21B4D78E9A532…` |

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
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 519 | `A3D468A8D733D24E…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 521 | `869F509A1FF4A9CF…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 517 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 521 | 0 | 0 | ok |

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

353 attempts, each in a different ledger, from ledger 523 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1025. Burned in ledger 1026.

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
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1030 | `72241D2E3ADA45E6…` |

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
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1032 | `5B64869FD898A5CD…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1034 | `BC6E99396E4ABC96…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1034 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1036 | `F794E56D0577362F…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1038 | `EE776E7220F5149B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1038 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1040 | `1BE02DE6EF73C1CB…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1042 | `1E35B0A358A47865…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1042 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1004000994920 drops (1,004,000.99492 XRP) | 1004000994920 drops (1,004,000.99492 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1044 | `1E1D2BBA71D0B4A6…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1044 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1046 | `EB0B1C5CEDC0102C…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1048 | `C95DF7F9B29676DF…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1048 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 1050 | `2CDF860D07B4EDAA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1050 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 1052 | `A97105740B641C6B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1052 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1054 | `89FA895A019EF669…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 1056 | `74E8DF84DD05418A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1054 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1058 | `3278022A545DD018…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 1060 | `C6D88593CECD3725…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1060 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1062 | `A8A5C25B53448F1D…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tecNO_PERMISSION | tecNO_PERMISSION | 1064 | `82FE8C959594C7DB…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 1074 | `B4FCA767A917B2DD…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 1074 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1076 | `F0A37427E220EC5E…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 31) | tesSUCCESS | tesSUCCESS | 1088 | `E6F293FC3E911996…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 998749989710 drops (998,749.98971 XRP) | 998749989710 drops (998,749.98971 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 1088 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1091 | `6230D6C539941E0B…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1093 | `E49F3CC8C36D2A8D…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32), with fulfilment | tesSUCCESS | tesSUCCESS | 1095 | `5540F9AB39DAE24B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 1095 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1097 | `F70E7A58281D0E94…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 33) | tesSUCCESS | tesSUCCESS | 1107 | `99CB2E6DE33D02F7…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 1327050354 drops (1,327.050354 XRP) | 1327050354 drops (1,327.050354 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 1107 | 0 | 0 | ok |

## H. After the amendment is enabled: escrows created by a listed wallet

### lpost-carried-over: Escrows a listed wallet created before activation are burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the owner cancels its expired escrow | EscrowCancel (owner `rw2hzLZg…`, sequence 7) | tecNO_PERMISSION | tecNO_PERMISSION | 1108 | `DA0099ECD803C48C…` |
| finish the expired one | EscrowFinish (owner `rw2hzLZg…`, sequence 7) | tesSUCCESS | tesSUCCESS | 1109 | `3AD27835E9E7D076…` |
| finish the unlocked one | EscrowFinish (owner `rw2hzLZg…`, sequence 6) | tesSUCCESS | tesSUCCESS | 1110 | `DEF20D8099741F5F…` |
| finish the locked one | EscrowFinish (owner `rw2hzLZg…`, sequence 5) | tesSUCCESS | tesSUCCESS | 1111 | `D666BB2B1BA583DE…` |
| finish the one-million one | EscrowFinish (owner `r9UUEXn3…`, sequence 1) | tesSUCCESS | tesSUCCESS | 1112 | `BD9C59B1CBDBC379…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| the owner cancels its expired escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish the expired one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the expired one: drops destroyed beyond fees in ledger 1109 | 35000000 drops (35 XRP) | 35000000 drops (35 XRP) | ok |
| finish the expired one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the expired one: owner's object count fell by one | 2 | 2 | ok |
| finish the expired one: escrow removed from the ledger | false | false | ok |
| finish the expired one: destination received nothing | 1004000989860 drops (1,004,000.98986 XRP) | 1004000989860 drops (1,004,000.98986 XRP) | ok |
| finish the unlocked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the unlocked one: drops destroyed beyond fees in ledger 1110 | 30000000 drops (30 XRP) | 30000000 drops (30 XRP) | ok |
| finish the unlocked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the unlocked one: owner's object count fell by one | 1 | 1 | ok |
| finish the unlocked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the locked one: drops destroyed beyond fees in ledger 1111 | 25000000 drops (25 XRP) | 25000000 drops (25 XRP) | ok |
| finish the locked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the locked one: owner's object count fell by one | 0 | 0 | ok |
| finish the locked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: destination received nothing | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| finish the one-million one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the one-million one: drops destroyed beyond fees in ledger 1112 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| finish the one-million one: owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |
| finish the one-million one: owner's object count fell by one | 11 | 11 | ok |
| finish the one-million one: escrow removed from the ledger | false | false | ok |

### lpost-create-then-burn: An escrow a listed wallet creates after activation can be burned at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years | EscrowCreate of 100 XRP | tesSUCCESS | tesSUCCESS | 1113 | `4E5A883D6B42DAD4…` |
| carol finishes it straight away | EscrowFinish (owner `rw2hzLZg…`, sequence 9) | tesSUCCESS | tesSUCCESS | 1114 | `808034EC9E3E65A1…` |
| cancel after the burn | EscrowCancel (owner `rw2hzLZg…`, sequence 9) | tecNO_TARGET | tecNO_TARGET | 1115 | `D329E2A92C1EE4D4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| creating it took the XRP out of the wallet | 1227050334 | 1227050334 | ok |
| the wallet owns one more object | 1 | 1 | ok |
| carol finishes it straight away: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol finishes it straight away: drops destroyed beyond fees in ledger 1114 | 100000000 drops (100 XRP) | 100000000 drops (100 XRP) | ok |
| carol finishes it straight away: owner's balance unchanged | 1227050334 drops (1,227.050334 XRP) | 1227050334 drops (1,227.050334 XRP) | ok |
| carol finishes it straight away: owner's object count fell by one | 0 | 0 | ok |
| carol finishes it straight away: escrow removed from the ledger | false | false | ok |
| the wallet did not get the XRP back | 1227050334 | 1227050334 | ok |
| cancel after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### lpost-to-other-after-time: A new escrow to another account is burned even after its time, when its destination finishes it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to bob | EscrowCreate of 50 XRP | tesSUCCESS | tesSUCCESS | 1116 | `683AD9EA26173261…` |
| bob, the destination, finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 11) | tesSUCCESS | tesSUCCESS | 1126 | `CECB6F79A89C0DE4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: drops destroyed beyond fees in ledger 1126 | 50000000 drops (50 XRP) | 50000000 drops (50 XRP) | ok |
| bob, the destination, finishes it after its time: owner's balance unchanged | 1177050314 drops (1,177.050314 XRP) | 1177050314 drops (1,177.050314 XRP) | ok |
| bob, the destination, finishes it after its time: owner's object count fell by one | 0 | 0 | ok |
| bob, the destination, finishes it after its time: escrow removed from the ledger | false | false | ok |
| bob, the destination, finishes it after its time: destination received nothing | 1004000989850 drops (1,004,000.98985 XRP) | 1004000989850 drops (1,004,000.98985 XRP) | ok |

### lpost-owner-finishes: The owner finishing its own escrow burns it too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 40 XRP | tesSUCCESS | tesSUCCESS | 1127 | `F97E8BD64C291E8D…` |
| the listed wallet finishes it itself | EscrowFinish (owner `rw2hzLZg…`, sequence 12) | tesSUCCESS | tesSUCCESS | 1136 | `52A4C36059F2911E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: drops destroyed beyond fees in ledger 1136 | 40000000 drops (40 XRP) | 40000000 drops (40 XRP) | ok |
| the listed wallet finishes it itself: owner's balance unchanged | 1137050294 drops (1,137.050294 XRP) | 1137050294 drops (1,137.050294 XRP) | ok |
| the listed wallet finishes it itself: owner's object count fell by one | 0 | 0 | ok |
| the listed wallet finishes it itself: escrow removed from the ledger | false | false | ok |

### lpost-owner-cancels: The owner cannot cancel its new escrow, expired or not

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow that expires | EscrowCreate of 45 XRP | tesSUCCESS | tesSUCCESS | 1137 | `3CB9A0F0521F4438…` |
| the owner cancels before the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1138 | `EBEFB2B30A83AC74…` |
| the owner cancels after the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1148 | `1F7EA2081FA3E2C0…` |
| someone else cancels | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1149 | `516636D13C7D19BF…` |
| finish | EscrowFinish (owner `rw2hzLZg…`, sequence 14) | tesSUCCESS | tesSUCCESS | 1150 | `D0B0C85D737A0BE9…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow that expires: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the owner cancels before the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the owner cancels after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the refused cancel returned nothing | 1092050264 | 1092050264 | ok |
| someone else cancels: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1150 | 45000000 drops (45 XRP) | 45000000 drops (45 XRP) | ok |
| finish: owner's balance unchanged | 1092050264 drops (1,092.050264 XRP) | 1092050264 drops (1,092.050264 XRP) | ok |
| finish: owner's object count fell by one | 0 | 0 | ok |
| finish: escrow removed from the ledger | false | false | ok |

### lpost-conditional: A new conditional escrow needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates a conditional escrow to carol | EscrowCreate of 55 XRP | tesSUCCESS | tesSUCCESS | 1151 | `1072FC532C381ABA…` |
| finish without the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1152 | `CC56A2153687A3D8…` |
| finish with the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17), with fulfilment | tesSUCCESS | tesSUCCESS | 1153 | `9E616CC8E003DEDB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates a conditional escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish with the fulfilment: drops destroyed beyond fees in ledger 1153 | 55000000 drops (55 XRP) | 55000000 drops (55 XRP) | ok |
| finish with the fulfilment: owner's balance unchanged | 1037050254 drops (1,037.050254 XRP) | 1037050254 drops (1,037.050254 XRP) | ok |
| finish with the fulfilment: owner's object count fell by one | 0 | 0 | ok |
| finish with the fulfilment: escrow removed from the ledger | false | false | ok |
| finish with the fulfilment: destination received nothing | 1000239999950 drops (1,000,239.99995 XRP) | 1000239999950 drops (1,000,239.99995 XRP) | ok |

### lpost-real-wallet-new: A wallet holding real escrows creates a new one: burnable at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| one million XRP to itself, locked for ten years | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 1154 | `2848880EB74ECC27…` |
| alice finishes it | EscrowFinish (owner `r9UUEXn3…`, sequence 2) | tesSUCCESS | tesSUCCESS | 1155 | `00484C900257E0FF…` |

| Check | Expected | Actual | |
|---|---|---|---|
| one million XRP to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: drops destroyed beyond fees in ledger 1155 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| alice finishes it: owner's balance unchanged | 498000219727535 drops (498,000,219.727535 XRP) | 498000219727535 drops (498,000,219.727535 XRP) | ok |
| alice finishes it: owner's object count fell by one | 11 | 11 | ok |
| alice finishes it: escrow removed from the ledger | false | false | ok |
| the wallet is one million XRP and the fee poorer | 498000219727535 | 498000219727535 | ok |

### lpost-ordinary: A listed wallet's other transactions work as before

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet pays carol | Payment | tesSUCCESS | tesSUCCESS | 1156 | `CFD3C06FD6065FF0…` |
| the listed wallet changes a setting | AccountSet | tesSUCCESS | tesSUCCESS | 1157 | `805CD07A855642F5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet pays carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol received the payment | 1000241999950 drops (1,000,241.99995 XRP) | 1000241999950 drops (1,000,241.99995 XRP) | ok |
| payment: drops destroyed beyond fees in ledger 1156 | 0 | 0 | ok |
| the listed wallet changes a setting: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| account setting: drops destroyed beyond fees in ledger 1157 | 0 | 0 | ok |
| the wallet paid only the amount and two fees | 1035050234 | 1035050234 | ok |

## I. Token escrows owned by a listed wallet

### tokens-setup: carol issues a token to a listed wallet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol allows her token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1159 | `A388C66CAC03A987…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1161 | `5B83A1E6A7AC7E01…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1163 | `C4BDFEC5D297E888…` |
| carol pays the listed wallet 100 USD | Payment | tesSUCCESS | tesSUCCESS | 1165 | `BE75374BCF3719F0…` |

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
| the listed wallet escrows 10 USD for bob | EscrowCreate of 10 USD | tesSUCCESS | tesSUCCESS | 1167 | `F80A8CE17517238F…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tecNO_PERMISSION | tecNO_PERMISSION | 1169 | `9291E8DC73A6AC70…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tesSUCCESS | tesSUCCESS | 1177 | `6DCDEB107E6B3564…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 10 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "90" | "90" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| refused finish: drops destroyed beyond fees in ledger 1169 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 10 USD | "10" | "10" | ok |
| listed wallet holds 90 USD | "90" | "90" | ok |
| finish: drops destroyed beyond fees in ledger 1177 | 0 | 0 | ok |

### tokens-iou-cancelled: A listed wallet's expired token escrow can be cancelled

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet escrows 5 USD for bob | EscrowCreate of 5 USD | tesSUCCESS | tesSUCCESS | 1179 | `64CD3C85E7065E73…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 22) | tesSUCCESS | tesSUCCESS | 1191 | `BF276A7E647502BE…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 5 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "85" | "85" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet holds 90 USD again | "90" | "90" | ok |
| bob still holds 10 USD | "10" | "10" | ok |
| cancel: drops destroyed beyond fees in ledger 1191 | 0 | 0 | ok |

### tokens-mpt-delivered: A listed wallet's MPT escrow keeps its time lock and is delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred | MPTokenIssuanceCreate | tesSUCCESS | tesSUCCESS | 1193 | `D10B73842945347D…` |
| the listed wallet agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1195 | `4AB481D02691DDA8…` |
| bob agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1197 | `C7397C63E503CD8F…` |
| carol pays the listed wallet 1000 units | Payment | tesSUCCESS | tesSUCCESS | 1199 | `E04F615F13D8708D…` |
| the listed wallet escrows 100 units for bob | EscrowCreate of 100 units of an MPT | tesSUCCESS | tesSUCCESS | 1201 | `9A8A83CBFD5FD9A6…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tecNO_PERMISSION | tecNO_PERMISSION | 1203 | `0D1C269286F67ED5…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tesSUCCESS | tesSUCCESS | 1212 | `E137F8BA014E0C2B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol pays the listed wallet 1000 units: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet escrows 100 units for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable units | 900 | 900 | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| refused finish: drops destroyed beyond fees in ledger 1203 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 100 units | 100 | 100 | ok |
| listed wallet holds 900 units | 900 | 900 | ok |
| finish: drops destroyed beyond fees in ledger 1212 | 0 | 0 | ok |

MPT issuance: `00000008DE9541D71E0E9328A5566EA34B9312442FF1BB3E`.

## J. Burns inside Batch transactions

### batch-two-burns: Two burns in one all-or-nothing Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1214 | `152286B0F2B730EA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1214 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| first escrow removed | false | false | ok |
| second escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |
| bob, the second escrow's destination, received nothing | 1004000989810 drops (1,004,000.98981 XRP) | 1004000989810 drops (1,004,000.98981 XRP) | ok |

### batch-burn-and-payment: A burn and an ordinary payment in one Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1216 | `F98FB9632238C33C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1216 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000248999910 drops (1,000,248.99991 XRP) | 1000248999910 drops (1,000,248.99991 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1218 | `847F3A4BECE41E52…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1218 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1219 | `DEDD8307519E2CA2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1219 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## K. Remaining cases: signer lists, other Batch modes, credentials, token settings

### gaps-signer-list: A listed wallet controlled by a 4-of-8 signer list, as on the main network

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| alice pays the listed wallet 1,000 XRP to work with | Payment | tesSUCCESS | tesSUCCESS | 1220 | `8DF1B070A6A62F70…` |
| the listed wallet sets a signer list of eight, any four to sign | SignerListSet | tesSUCCESS | tesSUCCESS | 1221 | `9FEAEB064C9B8685…` |
| three signers try to create an escrow | EscrowCreate of 60 XRP, multi-signed by 3 signers | tefBAD_QUORUM | tefBAD_QUORUM |  | `0B1E036345F6C594…` |
| four signers create an escrow, locked for ten years | EscrowCreate of 60 XRP, multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1222 | `83D9CA9B679E613B…` |
| four signers cancel it | EscrowCancel (owner `rDqGA2Gf…`, sequence 2), multi-signed by 4 signers | tecNO_PERMISSION | tecNO_PERMISSION | 1223 | `91E7C573C63DD7D6…` |
| an unrelated account finishes it | EscrowFinish (owner `rDqGA2Gf…`, sequence 2) | tesSUCCESS | tesSUCCESS | 1224 | `3B48559E818759B7…` |
| four other signers create a second escrow | EscrowCreate of 65 XRP, multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1225 | `93A7F06A7698F6BD…` |
| four signers finish it for the listed wallet | EscrowFinish (owner `rDqGA2Gf…`, sequence 4), multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1226 | `40BDE551A65EB5F5…` |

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
| an unrelated account finishes it: drops destroyed beyond fees in ledger 1224 | 60000000 drops (60 XRP) | 60000000 drops (60 XRP) | ok |
| an unrelated account finishes it: owner's balance unchanged | 1139987229 drops (1,139.987229 XRP) | 1139987229 drops (1,139.987229 XRP) | ok |
| an unrelated account finishes it: owner's object count fell by one | 1 | 1 | ok |
| an unrelated account finishes it: escrow removed from the ledger | false | false | ok |
| four other signers create a second escrow: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| four signers finish it for the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| four signers finish it for the listed wallet: drops destroyed beyond fees in ledger 1226 | 65000000 drops (65 XRP) | 65000000 drops (65 XRP) | ok |
| four signers finish it for the listed wallet: owner's balance unchanged | 1074987029 drops (1,074.987029 XRP) | 1074987029 drops (1,074.987029 XRP) | ok |
| four signers finish it for the listed wallet: owner's object count fell by one | 1 | 1 | ok |
| four signers finish it for the listed wallet: escrow removed from the ledger | false | false | ok |

### gaps-batch-modes: The two other Batch modes: only one, and until failure

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates escrow 1 | EscrowCreate of 11 XRP | tesSUCCESS | tesSUCCESS | 1227 | `53D63079E92B2532…` |
| the listed wallet creates escrow 2 | EscrowCreate of 12 XRP | tesSUCCESS | tesSUCCESS | 1228 | `0DBA3F357B62772B…` |
| the listed wallet creates escrow 3 | EscrowCreate of 13 XRP | tesSUCCESS | tesSUCCESS | 1229 | `978F4FE7DAA63CA9…` |
| only-one batch | Batch (only one: EscrowFinish of sequence 9999; EscrowFinish of sequence 26; EscrowFinish of sequence 27) | tesSUCCESS | tesSUCCESS | 1230 | `4FD538D881C8408A…` |
| until-failure batch | Batch (until failure: EscrowFinish of sequence 27; EscrowFinish of sequence 9999; EscrowFinish of sequence 28) | tesSUCCESS | tesSUCCESS | 1231 | `27229FD7A1E9333F…` |
| escrow 3 finished on its own | EscrowFinish (owner `rw2hzLZg…`, sequence 28) | tesSUCCESS | tesSUCCESS | 1232 | `94690590E6DBFDB0…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates escrow 1: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet creates escrow 2: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet creates escrow 3: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| only-one batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| only-one batch: inner transactions recorded in the ledger | [["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| only-one batch: drops destroyed beyond fees in ledger 1230 | 11000000 drops (11 XRP) | 11000000 drops (11 XRP) | ok |
| escrow 1 removed | false | false | ok |
| escrow 2 still in the ledger | true | true | ok |
| until-failure batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| until-failure batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"]] | ok |
| until-failure batch: drops destroyed beyond fees in ledger 1231 | 12000000 drops (12 XRP) | 12000000 drops (12 XRP) | ok |
| escrow 2 removed | false | false | ok |
| escrow 3 still in the ledger | true | true | ok |
| escrow 3 finished on its own: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrow 3 finished on its own: drops destroyed beyond fees in ledger 1232 | 13000000 drops (13 XRP) | 13000000 drops (13 XRP) | ok |
| escrow 3 finished on its own: owner's balance unchanged | 999050144 drops (999.050144 XRP) | 999050144 drops (999.050144 XRP) | ok |
| escrow 3 finished on its own: owner's object count fell by one | 2 | 2 | ok |
| escrow 3 finished on its own: escrow removed from the ledger | false | false | ok |

### gaps-credentials: Credentials on a burn are checked as on any finish

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol issues a credential to alice | CredentialCreate | tesSUCCESS | tesSUCCESS | 1233 | `F31A259E5802C67A…` |
| the listed wallet creates an escrow, locked for ten years | EscrowCreate of 14 XRP | tesSUCCESS | tesSUCCESS | 1234 | `0FC696DFE24AF40F…` |
| alice finishes it, naming the credential she has not accepted | EscrowFinish (owner `rw2hzLZg…`, sequence 29) | tecBAD_CREDENTIALS | tecBAD_CREDENTIALS | 1235 | `19F355DB29C422EF…` |
| alice accepts the credential | CredentialAccept | tesSUCCESS | tesSUCCESS | 1236 | `777AC6B3A56E6378…` |
| alice finishes it, naming the accepted credential | EscrowFinish (owner `rw2hzLZg…`, sequence 29) | tesSUCCESS | tesSUCCESS | 1237 | `5D08E41653DC6183…` |

| Check | Expected | Actual | |
|---|---|---|---|
| carol issues a credential to alice: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the credential is in the ledger | 1 | 1 | ok |
| the listed wallet creates an escrow, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the credential she has not accepted: result | "tecBAD_CREDENTIALS" | "tecBAD_CREDENTIALS" | ok |
| refused finish: drops destroyed beyond fees in ledger 1235 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |
| alice accepts the credential: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the accepted credential: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the accepted credential: drops destroyed beyond fees in ledger 1237 | 14000000 drops (14 XRP) | 14000000 drops (14 XRP) | ok |
| alice finishes it, naming the accepted credential: owner's balance unchanged | 985050134 drops (985.050134 XRP) | 985050134 drops (985.050134 XRP) | ok |
| alice finishes it, naming the accepted credential: owner's object count fell by one | 2 | 2 | ok |
| alice finishes it, naming the accepted credential: escrow removed from the ledger | false | false | ok |

### gaps-token-transfer-fee: Token with a transfer fee: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| frank allows the token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1238 | `77580E4697903A76…` |
| frank sets a transfer fee of 1% | AccountSet | tesSUCCESS | tesSUCCESS | 1239 | `831A631547790421…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1241 | `1F9B9820E974F5CA…` |
| alice opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1243 | `2FC10A051216522C…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1244 | `44E60FFE8007D173…` |
| frank pays alice 100 EUR | Payment | tesSUCCESS | tesSUCCESS | 1245 | `C4E36D862816676C…` |
| frank pays the listed wallet 100 EUR | Payment | tesSUCCESS | tesSUCCESS | 1246 | `B5231EA83CB6E1AD…` |
| ordinary owner: escrows 10 EUR for bob | EscrowCreate of 10 EUR |  | tesSUCCESS | 1247 | `478AFB7950912FD2…` |
| listed wallet: escrows 10 EUR for bob | EscrowCreate of 10 EUR | tesSUCCESS | tesSUCCESS | 1248 | `D62BF5357F9A0ACB…` |
| ordinary owner's escrow: bob finishes it after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 69) |  | tesSUCCESS | 1256 | `E654263F564F6989…` |
| listed wallet's escrow: bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 31) | tesSUCCESS | tesSUCCESS | 1258 | `EF373457D7187D44…` |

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
| listed wallet's escrow: bob finishes it after its time: drops destroyed beyond fees in ledger 1258 | 0 | 0 | ok |
| both owners hold the same amount afterwards | "90" | "90" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |

### gaps-token-frozen: Token line frozen by the issuer: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| ordinary owner: escrows 10 EUR for bob | EscrowCreate of 10 EUR |  | tesSUCCESS | 1259 | `2FC314AC6581A35B…` |
| listed wallet: escrows 10 EUR for bob | EscrowCreate of 10 EUR | tesSUCCESS | tesSUCCESS | 1260 | `0BFADA4F85F7927A…` |
| frank freezes the trust line of the ordinary owner | TrustSet | tesSUCCESS | tesSUCCESS | 1261 | `5597ABBFA8D95740…` |
| frank freezes the trust line of the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1262 | `DCFC134CCFE9D970…` |
| ordinary owner's escrow: bob finishes it while the owner's line is frozen | EscrowFinish (owner `rDtjeuUa…`, sequence 70) |  | tesSUCCESS | 1269 | `398E1E7B39D4B1CB…` |
| listed wallet's escrow: bob finishes it while the owner's line is frozen | EscrowFinish (owner `rw2hzLZg…`, sequence 32) | tesSUCCESS | tesSUCCESS | 1270 | `C1410998637732DC…` |
| frank unfreezes the trust line of the ordinary owner | TrustSet | tesSUCCESS | tesSUCCESS | 1271 | `26B5AA9B32D61ABE…` |
| frank unfreezes the trust line of the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1272 | `A0761B64C6A9B9A8…` |

| Check | Expected | Actual | |
|---|---|---|---|
| listed wallet: escrows 10 EUR for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrows 10 EUR for bob: created for both owners, or for neither | false | false | ok |
| frank freezes the trust line of the ordinary owner: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank freezes the trust line of the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it while the owner's line is frozen: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it while the owner's line is frozen: drops destroyed beyond fees in ledger 1270 | 0 | 0 | ok |
| frank unfreezes the trust line of the ordinary owner: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank unfreezes the trust line of the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| both owners hold the same amount afterwards | "80" | "80" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |

### gaps-token-authorized: Token that needs the issuer's authorization: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| a new issuer account, grace, is funded | Payment | tesSUCCESS | tesSUCCESS | 1273 | `644448372FB9BB92…` |
| grace requires authorization of holders | AccountSet | tesSUCCESS | tesSUCCESS | 1274 | `F62D36D451065930…` |
| grace allows the token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1275 | `54914D49CFA0B22F…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1276 | `76AA20366FD004DA…` |
| grace authorizes the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1277 | `E9179DA486AEFADA…` |
| alice opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1278 | `CB3ACAF33A187ABA…` |
| grace authorizes alice | TrustSet | tesSUCCESS | tesSUCCESS | 1279 | `97D646FCF3A804D7…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1280 | `8401FC02154AF7BF…` |
| grace authorizes bob | TrustSet | tesSUCCESS | tesSUCCESS | 1281 | `322D76181074FB68…` |
| grace pays alice 100 GBP | Payment | tesSUCCESS | tesSUCCESS | 1283 | `7F2252E3C6B56405…` |
| grace pays the listed wallet 100 GBP | Payment | tesSUCCESS | tesSUCCESS | 1287 | `37E6C0A9F0149001…` |
| ordinary owner: escrows 10 GBP for bob, who is authorized | EscrowCreate of 10 GBP |  | tesSUCCESS | 1289 | `2DC69CE7A97C55F5…` |
| listed wallet: escrows 10 GBP for bob, who is authorized | EscrowCreate of 10 GBP | tesSUCCESS | tesSUCCESS | 1291 | `939B6979E7627E5B…` |
| ordinary owner's escrow: bob finishes it after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 72) |  | tesSUCCESS | 1297 | `87B13AC0FD776D6D…` |
| listed wallet's escrow: bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 34) | tesSUCCESS | tesSUCCESS | 1299 | `0A0CD9D3E6588CB2…` |
| ordinary owner: escrows 10 GBP for carol, who is not authorized | EscrowCreate of 10 GBP |  | tecNO_LINE | 1301 | `0946C43A365BB101…` |
| listed wallet: escrows 10 GBP for carol, who is not authorized | EscrowCreate of 10 GBP | tecNO_LINE | tecNO_LINE | 1303 | `F80BA6D6DF7D81AD…` |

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
| listed wallet's escrow: bob finishes it after its time: drops destroyed beyond fees in ledger 1299 | 0 | 0 | ok |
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
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1314 to 1325 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,497,934,444.961659 XRP. Supply after: 68,897,934,444.960589 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1325) | 68897934444960589 drops (68,897,934,444.960589 XRP) | 68897934444960589 drops (68,897,934,444.960589 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 5 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1325, hash `C9773D36F3AC913AC3797F9812A80CFF9CC806E71CD724DE718977A0CA4BE843`. Supply at start: 100,000,000,000 XRP. Supply now: 68,897,934,444.960589 XRP. Removed in total: 31,102,065,555.039411 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.

