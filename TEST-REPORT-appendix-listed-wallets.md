# EscrowBurn test report, appendix: results of the listed-wallet, token and Batch run

Generated from `private-network/results-listed-wallets-commit-e2f4f1b.json` by `private-network/results-to-markdown.js`. Run of 2026-11-20, 05:27 to 06:19 UTC, on the test variant of commit `e2f4f1ba8` (assertions enabled; see section 3 of the test report). Five validators; majority period 15 minutes; the starting ledger has the main network's amendments enabled.

In this run the test can sign as a listed wallet, because the test ledger gives each of the 20 wallets a regular key of the test's own (section 6.1 of the test report). In the tables, "the listed wallet" is Ripple Escrow Wallet #16, which owns no escrow at the start, and the wallet "holding real escrows" is #02. Sections 6.3 to 6.6 of the test report explain the results. The run's own log is `private-network/logs-new-tests/listed-run.log`.

Cases passed: **52 of 52**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 5 validators: 0 invariant failures, 0 fatal messages, 0 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 202 | 2026-11-20 05:28:31 | validators 1 to 4 vote yes | 4 of 5 asked | not enabled |
| 286 | 2026-11-20 05:32:41 | vote count at ledger 257 | 4 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 286 | 2026-11-20 05:32:41 | validator 5 votes yes | 5 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 515 | 2026-11-20 05:44:11 | vote count at ledger 513 | 5 of 5 asked | not enabled; 5 of 5 validators voting yes, more than 4 needed |
| 1027 | 2026-11-20 06:09:50 | amendment enabled |  | enabled |
| 1214 | 2026-11-20 06:19:10 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-11-20 05:44:02 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-11-20 06:09:41 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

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

Checked at ledger 286.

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

Checked at ledger 515. Majority recorded since 2026-11-20 05:44:01 UTC.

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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 213 | `EE3723530C412A3F…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 227 | `E2507F33982AD8AA…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 240 | `6DAC6028F156AD1E…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 241 | `28E87211F1A2E6D9…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11), with fulfilment | tesSUCCESS | tesSUCCESS | 242 | `0513664018ED0412…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000119999990 drops (1,000,119.99999 XRP) | 1000119999990 drops (1,000,119.99999 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 242 | 0 | 0 | ok |

### pre-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 243 | `6C14CBFB74815735…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 254 | `E640262511D8AAC5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 254 | 0 | 0 | ok |

## D. Before the amendment is enabled: transactions signed by a listed wallet

### lpre-payments: A listed wallet receives and sends ordinary payments

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| alice pays the listed wallet | Payment | tesSUCCESS | tesSUCCESS | 255 | `ED382C4ECDC793B9…` |
| the listed wallet pays bob (signed with its test key) | Payment | tesSUCCESS | tesSUCCESS | 256 | `68B754D6642143DF…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is not enabled | false | false | ok |
| alice pays the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the payment | 1338050424 drops (1,338.050424 XRP) | 1338050424 drops (1,338.050424 XRP) | ok |
| payment in: drops destroyed beyond fees in ledger 255 | 0 | 0 | ok |
| the listed wallet pays bob (signed with its test key): result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received the payment | 1004000994950 drops (1,004,000.99495 XRP) | 1004000994950 drops (1,004,000.99495 XRP) | ok |
| listed wallet paid the amount and the fee | 1337050414 | 1337050414 | ok |
| payment out: drops destroyed beyond fees in ledger 256 | 0 | 0 | ok |

### lpre-own-escrow: A listed wallet's own new escrow is delivered at its time

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 10 XRP | tesSUCCESS | tesSUCCESS | 257 | `4530512529A11A8C…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tecNO_PERMISSION | tecNO_PERMISSION | 258 | `05672A4171377C65…` |
| finish after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tesSUCCESS | tesSUCCESS | 269 | `9149ACD22BD80039…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back | 1337050404 drops (1,337.050404 XRP) | 1337050404 drops (1,337.050404 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 269 | 0 | 0 | ok |

### lpre-own-cancel: A listed wallet cancels its own expired escrow and is refunded

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to carol | EscrowCreate of 20 XRP | tesSUCCESS | tesSUCCESS | 270 | `7F0FD956A3EB20C0…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 3) | tesSUCCESS | tesSUCCESS | 282 | `305B19B9B1F6882D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back, less the fee | 1337050384 drops (1,337.050384 XRP) | 1337050384 drops (1,337.050384 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 282 | 0 | 0 | ok |

### lpre-carry-over: A listed wallet creates escrows that will outlive activation

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| locked for ten years, to carol | EscrowCreate of 25 XRP | tesSUCCESS | tesSUCCESS | 283 | `D7800D2B412909CE…` |
| unlocks in 20 seconds, to itself | EscrowCreate of 30 XRP | tesSUCCESS | tesSUCCESS | 284 | `3C63710C1B008E36…` |
| expires in 40 seconds, to bob | EscrowCreate of 35 XRP | tesSUCCESS | tesSUCCESS | 285 | `4C7D42647E77B85F…` |
| one million XRP locked for ten years, by a wallet holding real escrows | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 286 | `FB9E33643AEF01CD…` |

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
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 516 | `AD7A9B5830F345B7…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 517 | `906A58B295224A0C…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 518 | `04558126F3A66AFD…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 516 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 518 | 0 | 0 | ok |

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

385 attempts, each in a different ledger, from ledger 519 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1025. Burned in ledger 1026.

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
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 1029 | `A65445271BFE309D…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1030 | `B7C1A4BEAE5D4BAE…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1031 | `2B8FEA5B3F6FA1A5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1029 | 7000000000 drops (7,000 XRP) | 7000000000 drops (7,000 XRP) | ok |
| owner's balance unchanged | 200991999 drops (200.991999 XRP) | 200991999 drops (200.991999 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| finish the same escrow again: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |
| cancel it after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-expired_post: Escrow past its cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1032 | `ACD230084C2832DB…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1033 | `BC6E99396E4ABC96…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1033 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1034 | `4B2CC4A10D596B96…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1035 | `FA56D036CEE3DA72…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1035 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1036 | `3E23C55BCF30CB16…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1037 | `58C3E487B7F8FD80…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1037 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1004000994920 drops (1,004,000.99492 XRP) | 1004000994920 drops (1,004,000.99492 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1038 | `B672BDBEA3D1CD4A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1038 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1039 | `9FD12CED75126973…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1040 | `22A302BF7E10CDCD…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1040 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 1041 | `977BF1F32519977F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1041 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 1042 | `C9EF352C95862A5A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1042 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1043 | `499F16FF4BF86D68…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 1044 | `96D53EFE9D2E0A55…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1043 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1045 | `BCA0BD3B7DEC3B4A…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 1046 | `A79E7D1D09896D21…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1046 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1047 | `1968D77E543198A9…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tecNO_PERMISSION | tecNO_PERMISSION | 1048 | `94F82231511A758C…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 1059 | `9F3557867000A76B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 1059 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1060 | `45B1F05C1DCE7B38…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 31) | tesSUCCESS | tesSUCCESS | 1071 | `66F6AB986AB77D83…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 998749989710 drops (998,749.98971 XRP) | 998749989710 drops (998,749.98971 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 1071 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1072 | `149428988CD61E84…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1073 | `F10A0CEB76141BD5…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32), with fulfilment | tesSUCCESS | tesSUCCESS | 1074 | `30CB49BA11633159…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 1074 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1075 | `F8D7C3E200FCE9DD…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 33) | tesSUCCESS | tesSUCCESS | 1085 | `06582AC79579A8E4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 1327050354 drops (1,327.050354 XRP) | 1327050354 drops (1,327.050354 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 1085 | 0 | 0 | ok |

## H. After the amendment is enabled: escrows created by a listed wallet

### lpost-carried-over: Escrows a listed wallet created before activation are burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the owner cancels its expired escrow | EscrowCancel (owner `rw2hzLZg…`, sequence 7) | tecNO_PERMISSION | tecNO_PERMISSION | 1086 | `431DD6D2C602F910…` |
| finish the expired one | EscrowFinish (owner `rw2hzLZg…`, sequence 7) | tesSUCCESS | tesSUCCESS | 1087 | `B20B8CD7E51D0FB1…` |
| finish the unlocked one | EscrowFinish (owner `rw2hzLZg…`, sequence 6) | tesSUCCESS | tesSUCCESS | 1088 | `C31BA399BABFD4B8…` |
| finish the locked one | EscrowFinish (owner `rw2hzLZg…`, sequence 5) | tesSUCCESS | tesSUCCESS | 1089 | `6AF39DDDCC599D78…` |
| finish the one-million one | EscrowFinish (owner `r9UUEXn3…`, sequence 1) | tesSUCCESS | tesSUCCESS | 1090 | `97F39BC5BA132F70…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| the owner cancels its expired escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish the expired one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the expired one: drops destroyed beyond fees in ledger 1087 | 35000000 drops (35 XRP) | 35000000 drops (35 XRP) | ok |
| finish the expired one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the expired one: owner's object count fell by one | 2 | 2 | ok |
| finish the expired one: escrow removed from the ledger | false | false | ok |
| finish the expired one: destination received nothing | 1004000989860 drops (1,004,000.98986 XRP) | 1004000989860 drops (1,004,000.98986 XRP) | ok |
| finish the unlocked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the unlocked one: drops destroyed beyond fees in ledger 1088 | 30000000 drops (30 XRP) | 30000000 drops (30 XRP) | ok |
| finish the unlocked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the unlocked one: owner's object count fell by one | 1 | 1 | ok |
| finish the unlocked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the locked one: drops destroyed beyond fees in ledger 1089 | 25000000 drops (25 XRP) | 25000000 drops (25 XRP) | ok |
| finish the locked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the locked one: owner's object count fell by one | 0 | 0 | ok |
| finish the locked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: destination received nothing | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| finish the one-million one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the one-million one: drops destroyed beyond fees in ledger 1090 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| finish the one-million one: owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |
| finish the one-million one: owner's object count fell by one | 11 | 11 | ok |
| finish the one-million one: escrow removed from the ledger | false | false | ok |

### lpost-create-then-burn: An escrow a listed wallet creates after activation can be burned at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years | EscrowCreate of 100 XRP | tesSUCCESS | tesSUCCESS | 1091 | `6404594EA71F5063…` |
| carol finishes it straight away | EscrowFinish (owner `rw2hzLZg…`, sequence 9) | tesSUCCESS | tesSUCCESS | 1092 | `30A772E09B83D9C7…` |
| cancel after the burn | EscrowCancel (owner `rw2hzLZg…`, sequence 9) | tecNO_TARGET | tecNO_TARGET | 1093 | `9E53FCAC3F879718…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| creating it took the XRP out of the wallet | 1227050334 | 1227050334 | ok |
| the wallet owns one more object | 1 | 1 | ok |
| carol finishes it straight away: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol finishes it straight away: drops destroyed beyond fees in ledger 1092 | 100000000 drops (100 XRP) | 100000000 drops (100 XRP) | ok |
| carol finishes it straight away: owner's balance unchanged | 1227050334 drops (1,227.050334 XRP) | 1227050334 drops (1,227.050334 XRP) | ok |
| carol finishes it straight away: owner's object count fell by one | 0 | 0 | ok |
| carol finishes it straight away: escrow removed from the ledger | false | false | ok |
| the wallet did not get the XRP back | 1227050334 | 1227050334 | ok |
| cancel after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### lpost-to-other-after-time: A new escrow to another account is burned even after its time, when its destination finishes it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to bob | EscrowCreate of 50 XRP | tesSUCCESS | tesSUCCESS | 1095 | `9E8907CED10310DC…` |
| bob, the destination, finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 11) | tesSUCCESS | tesSUCCESS | 1105 | `6D4BD8F9B65B6E5E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: drops destroyed beyond fees in ledger 1105 | 50000000 drops (50 XRP) | 50000000 drops (50 XRP) | ok |
| bob, the destination, finishes it after its time: owner's balance unchanged | 1177050314 drops (1,177.050314 XRP) | 1177050314 drops (1,177.050314 XRP) | ok |
| bob, the destination, finishes it after its time: owner's object count fell by one | 0 | 0 | ok |
| bob, the destination, finishes it after its time: escrow removed from the ledger | false | false | ok |
| bob, the destination, finishes it after its time: destination received nothing | 1004000989850 drops (1,004,000.98985 XRP) | 1004000989850 drops (1,004,000.98985 XRP) | ok |

### lpost-owner-finishes: The owner finishing its own escrow burns it too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 40 XRP | tesSUCCESS | tesSUCCESS | 1107 | `CCFF17F7D7748037…` |
| the listed wallet finishes it itself | EscrowFinish (owner `rw2hzLZg…`, sequence 12) | tesSUCCESS | tesSUCCESS | 1116 | `44B21254E96F693C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: drops destroyed beyond fees in ledger 1116 | 40000000 drops (40 XRP) | 40000000 drops (40 XRP) | ok |
| the listed wallet finishes it itself: owner's balance unchanged | 1137050294 drops (1,137.050294 XRP) | 1137050294 drops (1,137.050294 XRP) | ok |
| the listed wallet finishes it itself: owner's object count fell by one | 0 | 0 | ok |
| the listed wallet finishes it itself: escrow removed from the ledger | false | false | ok |

### lpost-owner-cancels: The owner cannot cancel its new escrow, expired or not

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow that expires | EscrowCreate of 45 XRP | tesSUCCESS | tesSUCCESS | 1118 | `C8D418D14D7B2F0E…` |
| the owner cancels before the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1120 | `10263D98B1DC2C6B…` |
| the owner cancels after the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1129 | `00D7B3E579E1188B…` |
| someone else cancels | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1131 | `2D31462DED659277…` |
| finish | EscrowFinish (owner `rw2hzLZg…`, sequence 14) | tesSUCCESS | tesSUCCESS | 1133 | `69D421CF9A062125…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow that expires: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the owner cancels before the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the owner cancels after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the refused cancel returned nothing | 1092050264 | 1092050264 | ok |
| someone else cancels: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1133 | 45000000 drops (45 XRP) | 45000000 drops (45 XRP) | ok |
| finish: owner's balance unchanged | 1092050264 drops (1,092.050264 XRP) | 1092050264 drops (1,092.050264 XRP) | ok |
| finish: owner's object count fell by one | 0 | 0 | ok |
| finish: escrow removed from the ledger | false | false | ok |

### lpost-conditional: A new conditional escrow needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates a conditional escrow to carol | EscrowCreate of 55 XRP | tesSUCCESS | tesSUCCESS | 1135 | `7B9131AD238C0CAA…` |
| finish without the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1137 | `A08A6B093DFE5D0D…` |
| finish with the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17), with fulfilment | tesSUCCESS | tesSUCCESS | 1139 | `F087D6020D4BEA20…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates a conditional escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish with the fulfilment: drops destroyed beyond fees in ledger 1139 | 55000000 drops (55 XRP) | 55000000 drops (55 XRP) | ok |
| finish with the fulfilment: owner's balance unchanged | 1037050254 drops (1,037.050254 XRP) | 1037050254 drops (1,037.050254 XRP) | ok |
| finish with the fulfilment: owner's object count fell by one | 0 | 0 | ok |
| finish with the fulfilment: escrow removed from the ledger | false | false | ok |
| finish with the fulfilment: destination received nothing | 1000239999950 drops (1,000,239.99995 XRP) | 1000239999950 drops (1,000,239.99995 XRP) | ok |

### lpost-real-wallet-new: A wallet holding real escrows creates a new one: burnable at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| one million XRP to itself, locked for ten years | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 1141 | `7FB18E619B40CD28…` |
| alice finishes it | EscrowFinish (owner `r9UUEXn3…`, sequence 2) | tesSUCCESS | tesSUCCESS | 1143 | `A2AB6FA579A74E00…` |

| Check | Expected | Actual | |
|---|---|---|---|
| one million XRP to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: drops destroyed beyond fees in ledger 1143 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| alice finishes it: owner's balance unchanged | 498000219727535 drops (498,000,219.727535 XRP) | 498000219727535 drops (498,000,219.727535 XRP) | ok |
| alice finishes it: owner's object count fell by one | 11 | 11 | ok |
| alice finishes it: escrow removed from the ledger | false | false | ok |
| the wallet is one million XRP and the fee poorer | 498000219727535 | 498000219727535 | ok |

### lpost-ordinary: A listed wallet's other transactions work as before

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet pays carol | Payment | tesSUCCESS | tesSUCCESS | 1145 | `47364AA57EBC7B49…` |
| the listed wallet changes a setting | AccountSet | tesSUCCESS | tesSUCCESS | 1147 | `344066CD2B7A7332…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet pays carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol received the payment | 1000241999950 drops (1,000,241.99995 XRP) | 1000241999950 drops (1,000,241.99995 XRP) | ok |
| payment: drops destroyed beyond fees in ledger 1145 | 0 | 0 | ok |
| the listed wallet changes a setting: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| account setting: drops destroyed beyond fees in ledger 1147 | 0 | 0 | ok |
| the wallet paid only the amount and two fees | 1035050234 | 1035050234 | ok |

## I. Token escrows owned by a listed wallet

### tokens-setup: carol issues a token to a listed wallet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol allows her token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1149 | `90D502F18E76E4EA…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1150 | `60B50D587922338C…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1151 | `E05DB48CC93191FB…` |
| carol pays the listed wallet 100 USD | Payment | tesSUCCESS | tesSUCCESS | 1152 | `68EB0051CFFF20C3…` |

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
| the listed wallet escrows 10 USD for bob | EscrowCreate of 10 USD | tesSUCCESS | tesSUCCESS | 1153 | `3F7B847CE7AFBCCC…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tecNO_PERMISSION | tecNO_PERMISSION | 1154 | `80F9916814A97C8C…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tesSUCCESS | tesSUCCESS | 1165 | `5DD3FC55424CE978…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 10 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "90" | "90" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| refused finish: drops destroyed beyond fees in ledger 1154 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 10 USD | "10" | "10" | ok |
| listed wallet holds 90 USD | "90" | "90" | ok |
| finish: drops destroyed beyond fees in ledger 1165 | 0 | 0 | ok |

### tokens-iou-cancelled: A listed wallet's expired token escrow can be cancelled

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet escrows 5 USD for bob | EscrowCreate of 5 USD | tesSUCCESS | tesSUCCESS | 1166 | `47C7184255CD6EA0…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 22) | tesSUCCESS | tesSUCCESS | 1178 | `8505ADB1F5A37FB4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 5 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "85" | "85" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet holds 90 USD again | "90" | "90" | ok |
| bob still holds 10 USD | "10" | "10" | ok |
| cancel: drops destroyed beyond fees in ledger 1178 | 0 | 0 | ok |

### tokens-mpt-delivered: A listed wallet's MPT escrow keeps its time lock and is delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred | MPTokenIssuanceCreate | tesSUCCESS | tesSUCCESS | 1179 | `D91688832524ABD6…` |
| the listed wallet agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1180 | `3926F129713E9429…` |
| bob agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1181 | `48DE62FCB8DD5153…` |
| carol pays the listed wallet 1000 units | Payment | tesSUCCESS | tesSUCCESS | 1182 | `465F9502A50670B5…` |
| the listed wallet escrows 100 units for bob | EscrowCreate of 100 units of an MPT | tesSUCCESS | tesSUCCESS | 1183 | `436A9CEF78D26CA4…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tecNO_PERMISSION | tecNO_PERMISSION | 1184 | `1F12BEFA88BD9E3A…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tesSUCCESS | tesSUCCESS | 1195 | `759E7B71B73853BA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol pays the listed wallet 1000 units: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet escrows 100 units for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable units | 900 | 900 | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| refused finish: drops destroyed beyond fees in ledger 1184 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 100 units | 100 | 100 | ok |
| listed wallet holds 900 units | 900 | 900 | ok |
| finish: drops destroyed beyond fees in ledger 1195 | 0 | 0 | ok |

MPT issuance: `00000008DE9541D71E0E9328A5566EA34B9312442FF1BB3E`.

## J. Burns inside Batch transactions

### batch-two-burns: Two burns in one all-or-nothing Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1196 | `159AED7FC89F65F7…` |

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
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1197 | `3710044FF3C6BB5D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1197 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000248999910 drops (1,000,248.99991 XRP) | 1000248999910 drops (1,000,248.99991 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1198 | `6047E6F6C4157391…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1198 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1199 | `A87583257DF9A633…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1199 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## K. Burning every real escrow copy, and the audit

### burnall-all-real: Every remaining copy of a real escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1201 to 1214 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,497,934,619.963199 XRP. Supply after: 68,897,934,619.962119 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1214) | 68897934619962119 drops (68,897,934,619.962119 XRP) | 68897934619962119 drops (68,897,934,619.962119 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 5 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1214, hash `229B2CCB8CB4C4A42A7F9999A0E2FFCE53411D701DFAA7C7B7A69D1B4908AEC7`. Supply at start: 100,000,000,000 XRP. Supply now: 68,897,934,619.962119 XRP. Removed in total: 31,102,065,380.037881 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.
