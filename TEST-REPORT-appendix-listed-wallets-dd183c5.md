# EscrowBurn test report, appendix: listed-wallet, token, Batch and remaining cases at commit dd183c5

Generated from `private-network/results-listed-wallets-commit-dd183c5.json` by `private-network/results-to-markdown.js`. Run of 2026-11-20, 09:28 to 10:26 UTC, on the test variant of commit `dd183c5` (assertions enabled; see section 3 of the test report). Five validators; majority period 15 minutes; the starting ledger has the main network's amendments enabled.

This run repeats every case of `TEST-REPORT-appendix-listed-wallets.md` on the final commit and adds six (section K below): a listed wallet that signs through a 4-of-8 signer list, the two Batch modes not tried before, credentials on a burn, and token escrows under three issuer settings. In the tables, "the listed wallet" is Ripple Escrow Wallet #16 and, for the signer-list case, #17; the wallet "holding real escrows" is #02. In the token-setting cases a step for the ordinary owner has no expected result: its actual result is the expected result of the same step for the listed wallet. Section 7.5 of the test report explains the results. The run's own log is `private-network/logs-new-tests/listed-run-dd183c5.log`.

Cases passed: **58 of 58**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 5 validators: 0 invariant failures, 0 fatal messages, 0 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 202 | 2026-11-20 09:29:31 | validators 1 to 4 vote yes | 4 of 5 asked | not enabled |
| 292 | 2026-11-20 09:34:02 | vote count at ledger 257 | 4 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 292 | 2026-11-20 09:34:02 | validator 5 votes yes | 5 of 5 asked | not enabled; 4 of 5 validators voting yes, more than 4 needed |
| 515 | 2026-11-20 09:45:12 | vote count at ledger 513 | 5 of 5 asked | not enabled; 5 of 5 validators voting yes, more than 4 needed |
| 1026 | 2026-11-20 10:10:52 | amendment enabled |  | enabled |
| 1330 | 2026-11-20 10:26:10 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-11-20 09:45:10 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-11-20 10:10:51 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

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

Checked at ledger 292.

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

Checked at ledger 515. Majority recorded since 2026-11-20 09:45:02 UTC.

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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 213 | `410431C8DB85BC5E…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tecNO_PERMISSION | tecNO_PERMISSION | 214 | `CA5854E00930D532…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tesSUCCESS | tesSUCCESS | 225 | `7385FDD1168CC08A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000049999990 drops (1,000,049.99999 XRP) | 1000049999990 drops (1,000,049.99999 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 225 | 0 | 0 | ok |

### pre-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 226 | `561614AD6C5801CE…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 239 | `280B0E9A03B91D2A…` |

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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 241 | `D654774443CBF95A…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 243 | `7F947E5489104145…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11), with fulfilment | tesSUCCESS | tesSUCCESS | 245 | `B7E2670B9D279410…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000119999990 drops (1,000,119.99999 XRP) | 1000119999990 drops (1,000,119.99999 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 245 | 0 | 0 | ok |

### pre-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 247 | `3ED4FE0284C2D8A0…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 255 | `F6C81E7F54A7870D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 255 | 0 | 0 | ok |

## D. Before the amendment is enabled: transactions signed by a listed wallet

### lpre-payments: A listed wallet receives and sends ordinary payments

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| alice pays the listed wallet | Payment | tesSUCCESS | tesSUCCESS | 257 | `ADC00A2FA08B0DBE…` |
| the listed wallet pays bob (signed with its test key) | Payment | tesSUCCESS | tesSUCCESS | 259 | `6F88549459CA612D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is not enabled | false | false | ok |
| alice pays the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the payment | 1338050424 drops (1,338.050424 XRP) | 1338050424 drops (1,338.050424 XRP) | ok |
| payment in: drops destroyed beyond fees in ledger 257 | 0 | 0 | ok |
| the listed wallet pays bob (signed with its test key): result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received the payment | 1004000994950 drops (1,004,000.99495 XRP) | 1004000994950 drops (1,004,000.99495 XRP) | ok |
| listed wallet paid the amount and the fee | 1337050414 | 1337050414 | ok |
| payment out: drops destroyed beyond fees in ledger 259 | 0 | 0 | ok |

### lpre-own-escrow: A listed wallet's own new escrow is delivered at its time

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 10 XRP | tesSUCCESS | tesSUCCESS | 261 | `B7B8D239C5BBFB05…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tecNO_PERMISSION | tecNO_PERMISSION | 263 | `941D9A4F7172ED10…` |
| finish after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 2) | tesSUCCESS | tesSUCCESS | 272 | `E7B634BDEB74631C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back | 1337050404 drops (1,337.050404 XRP) | 1337050404 drops (1,337.050404 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 272 | 0 | 0 | ok |

### lpre-own-cancel: A listed wallet cancels its own expired escrow and is refunded

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to carol | EscrowCreate of 20 XRP | tesSUCCESS | tesSUCCESS | 274 | `27212D2B474918A6…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 3) | tesSUCCESS | tesSUCCESS | 287 | `91628B6006492019…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the wallet got its XRP back, less the fee | 1337050384 drops (1,337.050384 XRP) | 1337050384 drops (1,337.050384 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 287 | 0 | 0 | ok |

### lpre-carry-over: A listed wallet creates escrows that will outlive activation

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| locked for ten years, to carol | EscrowCreate of 25 XRP | tesSUCCESS | tesSUCCESS | 289 | `5FBC205083D02CAA…` |
| unlocks in 20 seconds, to itself | EscrowCreate of 30 XRP | tesSUCCESS | tesSUCCESS | 290 | `757944F75ADA8390…` |
| expires in 40 seconds, to bob | EscrowCreate of 35 XRP | tesSUCCESS | tesSUCCESS | 291 | `EFD087536F1DE908…` |
| one million XRP locked for ten years, by a wallet holding real escrows | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 292 | `41E4CE018F9BA943…` |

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

346 attempts, each in a different ledger, from ledger 523 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1025. Burned in ledger 1027.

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
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 1029 | `14A12B1904C3A76F…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1031 | `B7C1A4BEAE5D4BAE…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1033 | `8FCB291B14049A49…` |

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
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1035 | `73F236E65356729F…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1037 | `969899486B680148…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1037 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1039 | `AE59E0682C1E1BAD…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1041 | `9DC19D99E00E327F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1041 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1043 | `8CFE81B601D1FD70…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1045 | `3EA478460A69B661…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1045 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1004000994920 drops (1,004,000.99492 XRP) | 1004000994920 drops (1,004,000.99492 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1047 | `25A12FC22EA17F10…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1047 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1049 | `C3B375B174F11429…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1051 | `4FF1C04D4AA0146B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1051 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 1053 | `97D8B92C2FCCCE37…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1053 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 1055 | `9A69271A52584F4A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1055 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1057 | `8E08ECBE2A70BFC7…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 1059 | `7B999E97BD9B687E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1057 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1061 | `4E242B8B9E425D70…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 1063 | `E3AF15AE03C4F017…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1063 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1065 | `A1E115A108CE70FC…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tecNO_PERMISSION | tecNO_PERMISSION | 1067 | `ABA67974BF43311F…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 1077 | `925CD90766178603…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 1077 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1079 | `E7290FFDDD35A15B…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 31) | tesSUCCESS | tesSUCCESS | 1093 | `42EAEEDC7C718744…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 998749989710 drops (998,749.98971 XRP) | 998749989710 drops (998,749.98971 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 1093 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1095 | `CDD5C574339792FE…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1097 | `81C982FF4DDC3719…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 32), with fulfilment | tesSUCCESS | tesSUCCESS | 1099 | `75E8A02E86786D3A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 1099 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1101 | `BD44FFB0B56E05E9…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 33) | tesSUCCESS | tesSUCCESS | 1110 | `BB4ADCAA88A37E57…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 1327050354 drops (1,327.050354 XRP) | 1327050354 drops (1,327.050354 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 1110 | 0 | 0 | ok |

## H. After the amendment is enabled: escrows created by a listed wallet

### lpost-carried-over: Escrows a listed wallet created before activation are burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the owner cancels its expired escrow | EscrowCancel (owner `rw2hzLZg…`, sequence 7) | tecNO_PERMISSION | tecNO_PERMISSION | 1112 | `0CDF12378670F96C…` |
| finish the expired one | EscrowFinish (owner `rw2hzLZg…`, sequence 7) | tesSUCCESS | tesSUCCESS | 1114 | `4CA147801EB90DC5…` |
| finish the unlocked one | EscrowFinish (owner `rw2hzLZg…`, sequence 6) | tesSUCCESS | tesSUCCESS | 1116 | `CF723A14D2AA5165…` |
| finish the locked one | EscrowFinish (owner `rw2hzLZg…`, sequence 5) | tesSUCCESS | tesSUCCESS | 1118 | `5602F53A7036012A…` |
| finish the one-million one | EscrowFinish (owner `r9UUEXn3…`, sequence 1) | tesSUCCESS | tesSUCCESS | 1120 | `9FD42266CD425267…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| the owner cancels its expired escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish the expired one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the expired one: drops destroyed beyond fees in ledger 1114 | 35000000 drops (35 XRP) | 35000000 drops (35 XRP) | ok |
| finish the expired one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the expired one: owner's object count fell by one | 2 | 2 | ok |
| finish the expired one: escrow removed from the ledger | false | false | ok |
| finish the expired one: destination received nothing | 1004000989860 drops (1,004,000.98986 XRP) | 1004000989860 drops (1,004,000.98986 XRP) | ok |
| finish the unlocked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the unlocked one: drops destroyed beyond fees in ledger 1116 | 30000000 drops (30 XRP) | 30000000 drops (30 XRP) | ok |
| finish the unlocked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the unlocked one: owner's object count fell by one | 1 | 1 | ok |
| finish the unlocked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the locked one: drops destroyed beyond fees in ledger 1118 | 25000000 drops (25 XRP) | 25000000 drops (25 XRP) | ok |
| finish the locked one: owner's balance unchanged | 1327050344 drops (1,327.050344 XRP) | 1327050344 drops (1,327.050344 XRP) | ok |
| finish the locked one: owner's object count fell by one | 0 | 0 | ok |
| finish the locked one: escrow removed from the ledger | false | false | ok |
| finish the locked one: destination received nothing | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| finish the one-million one: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish the one-million one: drops destroyed beyond fees in ledger 1120 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| finish the one-million one: owner's balance unchanged | 499000219727545 drops (499,000,219.727545 XRP) | 499000219727545 drops (499,000,219.727545 XRP) | ok |
| finish the one-million one: owner's object count fell by one | 11 | 11 | ok |
| finish the one-million one: escrow removed from the ledger | false | false | ok |

### lpost-create-then-burn: An escrow a listed wallet creates after activation can be burned at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years | EscrowCreate of 100 XRP | tesSUCCESS | tesSUCCESS | 1122 | `77BC83639B2A9251…` |
| carol finishes it straight away | EscrowFinish (owner `rw2hzLZg…`, sequence 9) | tesSUCCESS | tesSUCCESS | 1124 | `76EE451C6EC616CA…` |
| cancel after the burn | EscrowCancel (owner `rw2hzLZg…`, sequence 9) | tecNO_TARGET | tecNO_TARGET | 1126 | `F4D86179530D3267…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| creating it took the XRP out of the wallet | 1227050334 | 1227050334 | ok |
| the wallet owns one more object | 1 | 1 | ok |
| carol finishes it straight away: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol finishes it straight away: drops destroyed beyond fees in ledger 1124 | 100000000 drops (100 XRP) | 100000000 drops (100 XRP) | ok |
| carol finishes it straight away: owner's balance unchanged | 1227050334 drops (1,227.050334 XRP) | 1227050334 drops (1,227.050334 XRP) | ok |
| carol finishes it straight away: owner's object count fell by one | 0 | 0 | ok |
| carol finishes it straight away: escrow removed from the ledger | false | false | ok |
| the wallet did not get the XRP back | 1227050334 | 1227050334 | ok |
| cancel after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### lpost-to-other-after-time: A new escrow to another account is burned even after its time, when its destination finishes it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to bob | EscrowCreate of 50 XRP | tesSUCCESS | tesSUCCESS | 1128 | `7B7DD40E209A0E51…` |
| bob, the destination, finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 11) | tesSUCCESS | tesSUCCESS | 1137 | `5D741F5F06829918…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob, the destination, finishes it after its time: drops destroyed beyond fees in ledger 1137 | 50000000 drops (50 XRP) | 50000000 drops (50 XRP) | ok |
| bob, the destination, finishes it after its time: owner's balance unchanged | 1177050314 drops (1,177.050314 XRP) | 1177050314 drops (1,177.050314 XRP) | ok |
| bob, the destination, finishes it after its time: owner's object count fell by one | 0 | 0 | ok |
| bob, the destination, finishes it after its time: escrow removed from the ledger | false | false | ok |
| bob, the destination, finishes it after its time: destination received nothing | 1004000989850 drops (1,004,000.98985 XRP) | 1004000989850 drops (1,004,000.98985 XRP) | ok |

### lpost-owner-finishes: The owner finishing its own escrow burns it too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow to itself | EscrowCreate of 40 XRP | tesSUCCESS | tesSUCCESS | 1139 | `588B6BA53656AE45…` |
| the listed wallet finishes it itself | EscrowFinish (owner `rw2hzLZg…`, sequence 12) | tesSUCCESS | tesSUCCESS | 1150 | `D453D91162E68BB6…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow to itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet finishes it itself: drops destroyed beyond fees in ledger 1150 | 40000000 drops (40 XRP) | 40000000 drops (40 XRP) | ok |
| the listed wallet finishes it itself: owner's balance unchanged | 1137050294 drops (1,137.050294 XRP) | 1137050294 drops (1,137.050294 XRP) | ok |
| the listed wallet finishes it itself: owner's object count fell by one | 0 | 0 | ok |
| the listed wallet finishes it itself: escrow removed from the ledger | false | false | ok |

### lpost-owner-cancels: The owner cannot cancel its new escrow, expired or not

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates an escrow that expires | EscrowCreate of 45 XRP | tesSUCCESS | tesSUCCESS | 1152 | `4113E1FB42DE41AE…` |
| the owner cancels before the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1153 | `D36658C2CC365CD9…` |
| the owner cancels after the cancel time | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1163 | `38615A2C9BADAC52…` |
| someone else cancels | EscrowCancel (owner `rw2hzLZg…`, sequence 14) | tecNO_PERMISSION | tecNO_PERMISSION | 1165 | `485082C004B25CBA…` |
| finish | EscrowFinish (owner `rw2hzLZg…`, sequence 14) | tesSUCCESS | tesSUCCESS | 1167 | `C2DE44821EED48F9…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates an escrow that expires: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the owner cancels before the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the owner cancels after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| the refused cancel returned nothing | 1092050264 | 1092050264 | ok |
| someone else cancels: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1167 | 45000000 drops (45 XRP) | 45000000 drops (45 XRP) | ok |
| finish: owner's balance unchanged | 1092050264 drops (1,092.050264 XRP) | 1092050264 drops (1,092.050264 XRP) | ok |
| finish: owner's object count fell by one | 0 | 0 | ok |
| finish: escrow removed from the ledger | false | false | ok |

### lpost-conditional: A new conditional escrow needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates a conditional escrow to carol | EscrowCreate of 55 XRP | tesSUCCESS | tesSUCCESS | 1169 | `B264DC52ACC06272…` |
| finish without the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1171 | `6D3BD7002464881B…` |
| finish with the fulfilment | EscrowFinish (owner `rw2hzLZg…`, sequence 17), with fulfilment | tesSUCCESS | tesSUCCESS | 1173 | `4934743A385D0001…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates a conditional escrow to carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish with the fulfilment: drops destroyed beyond fees in ledger 1173 | 55000000 drops (55 XRP) | 55000000 drops (55 XRP) | ok |
| finish with the fulfilment: owner's balance unchanged | 1037050254 drops (1,037.050254 XRP) | 1037050254 drops (1,037.050254 XRP) | ok |
| finish with the fulfilment: owner's object count fell by one | 0 | 0 | ok |
| finish with the fulfilment: escrow removed from the ledger | false | false | ok |
| finish with the fulfilment: destination received nothing | 1000239999950 drops (1,000,239.99995 XRP) | 1000239999950 drops (1,000,239.99995 XRP) | ok |

### lpost-real-wallet-new: A wallet holding real escrows creates a new one: burnable at once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| one million XRP to itself, locked for ten years | EscrowCreate of 1,000,000 XRP | tesSUCCESS | tesSUCCESS | 1175 | `6EEF14CC5C6CAEBA…` |
| alice finishes it | EscrowFinish (owner `r9UUEXn3…`, sequence 2) | tesSUCCESS | tesSUCCESS | 1177 | `A3A3860CB0913054…` |

| Check | Expected | Actual | |
|---|---|---|---|
| one million XRP to itself, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it: drops destroyed beyond fees in ledger 1177 | 1000000000000 drops (1,000,000 XRP) | 1000000000000 drops (1,000,000 XRP) | ok |
| alice finishes it: owner's balance unchanged | 498000219727535 drops (498,000,219.727535 XRP) | 498000219727535 drops (498,000,219.727535 XRP) | ok |
| alice finishes it: owner's object count fell by one | 11 | 11 | ok |
| alice finishes it: escrow removed from the ledger | false | false | ok |
| the wallet is one million XRP and the fee poorer | 498000219727535 | 498000219727535 | ok |

### lpost-ordinary: A listed wallet's other transactions work as before

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet pays carol | Payment | tesSUCCESS | tesSUCCESS | 1179 | `63882CD7429D0F3A…` |
| the listed wallet changes a setting | AccountSet | tesSUCCESS | tesSUCCESS | 1181 | `C3BF1F838CBC7995…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet pays carol: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol received the payment | 1000241999950 drops (1,000,241.99995 XRP) | 1000241999950 drops (1,000,241.99995 XRP) | ok |
| payment: drops destroyed beyond fees in ledger 1179 | 0 | 0 | ok |
| the listed wallet changes a setting: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| account setting: drops destroyed beyond fees in ledger 1181 | 0 | 0 | ok |
| the wallet paid only the amount and two fees | 1035050234 | 1035050234 | ok |

## I. Token escrows owned by a listed wallet

### tokens-setup: carol issues a token to a listed wallet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol allows her token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1183 | `AA4CD31CB4223520…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1184 | `B57393A0DA2AFC31…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1185 | `DCE85285D3F499FF…` |
| carol pays the listed wallet 100 USD | Payment | tesSUCCESS | tesSUCCESS | 1187 | `69D1DB5B4DAE1A45…` |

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
| the listed wallet escrows 10 USD for bob | EscrowCreate of 10 USD | tesSUCCESS | tesSUCCESS | 1188 | `7116AA87A0BB76D5…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tecNO_PERMISSION | tecNO_PERMISSION | 1189 | `BFB17F4C9B007C0B…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 21) | tesSUCCESS | tesSUCCESS | 1198 | `5BA55D42D5505B8B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 10 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "90" | "90" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| escrow still in the ledger | true | true | ok |
| refused finish: drops destroyed beyond fees in ledger 1189 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 10 USD | "10" | "10" | ok |
| listed wallet holds 90 USD | "90" | "90" | ok |
| finish: drops destroyed beyond fees in ledger 1198 | 0 | 0 | ok |

### tokens-iou-cancelled: A listed wallet's expired token escrow can be cancelled

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet escrows 5 USD for bob | EscrowCreate of 5 USD | tesSUCCESS | tesSUCCESS | 1199 | `CA0489EF4FD04970…` |
| the listed wallet cancels it | EscrowCancel (owner `rw2hzLZg…`, sequence 22) | tesSUCCESS | tesSUCCESS | 1209 | `9F8222D17563BA8F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet escrows 5 USD for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable USD | "85" | "85" | ok |
| the listed wallet cancels it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet holds 90 USD again | "90" | "90" | ok |
| bob still holds 10 USD | "10" | "10" | ok |
| cancel: drops destroyed beyond fees in ledger 1209 | 0 | 0 | ok |

### tokens-mpt-delivered: A listed wallet's MPT escrow keeps its time lock and is delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred | MPTokenIssuanceCreate | tesSUCCESS | tesSUCCESS | 1210 | `F8EA1711B2EEBBA7…` |
| the listed wallet agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1211 | `E83ABA9E7DEB5933…` |
| bob agrees to hold it | MPTokenAuthorize | tesSUCCESS | tesSUCCESS | 1212 | `F489D530F7B5DFC0…` |
| carol pays the listed wallet 1000 units | Payment | tesSUCCESS | tesSUCCESS | 1213 | `40A07FCED72CACE3…` |
| the listed wallet escrows 100 units for bob | EscrowCreate of 100 units of an MPT | tesSUCCESS | tesSUCCESS | 1214 | `E74FC9AC9091D092…` |
| finish while locked | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tecNO_PERMISSION | tecNO_PERMISSION | 1215 | `1676D04E7CA1B060…` |
| bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 25) | tesSUCCESS | tesSUCCESS | 1225 | `83654AA4F193B73F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| carol creates an MPT that can be escrowed and transferred: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob agrees to hold it: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| carol pays the listed wallet 1000 units: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet escrows 100 units for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's spendable units | 900 | 900 | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| refused finish: drops destroyed beyond fees in ledger 1215 | 0 | 0 | ok |
| bob finishes it after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received 100 units | 100 | 100 | ok |
| listed wallet holds 900 units | 900 | 900 | ok |
| finish: drops destroyed beyond fees in ledger 1225 | 0 | 0 | ok |

MPT issuance: `00000008DE9541D71E0E9328A5566EA34B9312442FF1BB3E`.

## J. Burns inside Batch transactions

### batch-two-burns: Two burns in one all-or-nothing Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1226 | `93223FFEFFBFDDA2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1226 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| first escrow removed | false | false | ok |
| second escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |
| bob, the second escrow's destination, received nothing | 1004000989810 drops (1,004,000.98981 XRP) | 1004000989810 drops (1,004,000.98981 XRP) | ok |

### batch-burn-and-payment: A burn and an ordinary payment in one Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1227 | `7B3834A45A1E8B2B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1227 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000248999910 drops (1,000,248.99991 XRP) | 1000248999910 drops (1,000,248.99991 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1228 | `E16EAEFD0D3DEFB1…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1228 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1229 | `7013A88C51B08BC4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1229 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## K. Remaining cases: signer lists, other Batch modes, credentials, token settings

### gaps-signer-list: A listed wallet controlled by a 4-of-8 signer list, as on the main network

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| alice pays the listed wallet 1,000 XRP to work with | Payment | tesSUCCESS | tesSUCCESS | 1230 | `8D70598EF108373F…` |
| the listed wallet sets a signer list of eight, any four to sign | SignerListSet | tesSUCCESS | tesSUCCESS | 1231 | `69515FDB9390C122…` |
| three signers try to create an escrow | EscrowCreate of 60 XRP, multi-signed by 3 signers | tefBAD_QUORUM | tefBAD_QUORUM |  | `AB0B2A19980786E4…` |
| four signers create an escrow, locked for ten years | EscrowCreate of 60 XRP, multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1232 | `5FD419D8BBBCD731…` |
| four signers cancel it | EscrowCancel (owner `rDqGA2Gf…`, sequence 2), multi-signed by 4 signers | tecNO_PERMISSION | tecNO_PERMISSION | 1233 | `55310C1A04CE1F53…` |
| an unrelated account finishes it | EscrowFinish (owner `rDqGA2Gf…`, sequence 2) | tesSUCCESS | tesSUCCESS | 1234 | `E2605FCF8BE650C6…` |
| four other signers create a second escrow | EscrowCreate of 65 XRP, multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1235 | `20BBDAC85AAAEE5B…` |
| four signers finish it for the listed wallet | EscrowFinish (owner `rDqGA2Gf…`, sequence 4), multi-signed by 4 signers | tesSUCCESS | tesSUCCESS | 1236 | `9FBAEEB07DF934A3…` |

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
| an unrelated account finishes it: drops destroyed beyond fees in ledger 1234 | 60000000 drops (60 XRP) | 60000000 drops (60 XRP) | ok |
| an unrelated account finishes it: owner's balance unchanged | 1139987229 drops (1,139.987229 XRP) | 1139987229 drops (1,139.987229 XRP) | ok |
| an unrelated account finishes it: owner's object count fell by one | 1 | 1 | ok |
| an unrelated account finishes it: escrow removed from the ledger | false | false | ok |
| four other signers create a second escrow: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| four signers finish it for the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| four signers finish it for the listed wallet: drops destroyed beyond fees in ledger 1236 | 65000000 drops (65 XRP) | 65000000 drops (65 XRP) | ok |
| four signers finish it for the listed wallet: owner's balance unchanged | 1074987029 drops (1,074.987029 XRP) | 1074987029 drops (1,074.987029 XRP) | ok |
| four signers finish it for the listed wallet: owner's object count fell by one | 1 | 1 | ok |
| four signers finish it for the listed wallet: escrow removed from the ledger | false | false | ok |

### gaps-batch-modes: The two other Batch modes: only one, and until failure

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| the listed wallet creates escrow 1 | EscrowCreate of 11 XRP | tesSUCCESS | tesSUCCESS | 1237 | `FFD7B5147126C84A…` |
| the listed wallet creates escrow 2 | EscrowCreate of 12 XRP | tesSUCCESS | tesSUCCESS | 1238 | `97E99E5404DD397E…` |
| the listed wallet creates escrow 3 | EscrowCreate of 13 XRP | tesSUCCESS | tesSUCCESS | 1239 | `BE3F23D02EBA2B36…` |
| only-one batch | Batch (only one: EscrowFinish of sequence 9999; EscrowFinish of sequence 26; EscrowFinish of sequence 27) | tesSUCCESS | tesSUCCESS | 1240 | `9858446F2B20241E…` |
| until-failure batch | Batch (until failure: EscrowFinish of sequence 27; EscrowFinish of sequence 9999; EscrowFinish of sequence 28) | tesSUCCESS | tesSUCCESS | 1241 | `3A36109CC97DE4EE…` |
| escrow 3 finished on its own | EscrowFinish (owner `rw2hzLZg…`, sequence 28) | tesSUCCESS | tesSUCCESS | 1242 | `46155DF97CBBB87D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| the listed wallet creates escrow 1: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet creates escrow 2: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the listed wallet creates escrow 3: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| only-one batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| only-one batch: inner transactions recorded in the ledger | [["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| only-one batch: drops destroyed beyond fees in ledger 1240 | 11000000 drops (11 XRP) | 11000000 drops (11 XRP) | ok |
| escrow 1 removed | false | false | ok |
| escrow 2 still in the ledger | true | true | ok |
| until-failure batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| until-failure batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"]] | ok |
| until-failure batch: drops destroyed beyond fees in ledger 1241 | 12000000 drops (12 XRP) | 12000000 drops (12 XRP) | ok |
| escrow 2 removed | false | false | ok |
| escrow 3 still in the ledger | true | true | ok |
| escrow 3 finished on its own: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrow 3 finished on its own: drops destroyed beyond fees in ledger 1242 | 13000000 drops (13 XRP) | 13000000 drops (13 XRP) | ok |
| escrow 3 finished on its own: owner's balance unchanged | 999050144 drops (999.050144 XRP) | 999050144 drops (999.050144 XRP) | ok |
| escrow 3 finished on its own: owner's object count fell by one | 2 | 2 | ok |
| escrow 3 finished on its own: escrow removed from the ledger | false | false | ok |

### gaps-credentials: Credentials on a burn are checked as on any finish

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| carol issues a credential to alice | CredentialCreate | tesSUCCESS | tesSUCCESS | 1244 | `A387D3B7C6768B65…` |
| the listed wallet creates an escrow, locked for ten years | EscrowCreate of 14 XRP | tesSUCCESS | tesSUCCESS | 1246 | `B3ACFA056A83FC15…` |
| alice finishes it, naming the credential she has not accepted | EscrowFinish (owner `rw2hzLZg…`, sequence 29) | tecBAD_CREDENTIALS | tecBAD_CREDENTIALS | 1248 | `5C5B78E70FA1A8B0…` |
| alice accepts the credential | CredentialAccept | tesSUCCESS | tesSUCCESS | 1250 | `33FF9DC975422F55…` |
| alice finishes it, naming the accepted credential | EscrowFinish (owner `rw2hzLZg…`, sequence 29) | tesSUCCESS | tesSUCCESS | 1252 | `739D5BD27B52D88B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| carol issues a credential to alice: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| the credential is in the ledger | 1 | 1 | ok |
| the listed wallet creates an escrow, locked for ten years: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the credential she has not accepted: result | "tecBAD_CREDENTIALS" | "tecBAD_CREDENTIALS" | ok |
| refused finish: drops destroyed beyond fees in ledger 1248 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |
| alice accepts the credential: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the accepted credential: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| alice finishes it, naming the accepted credential: drops destroyed beyond fees in ledger 1252 | 14000000 drops (14 XRP) | 14000000 drops (14 XRP) | ok |
| alice finishes it, naming the accepted credential: owner's balance unchanged | 985050134 drops (985.050134 XRP) | 985050134 drops (985.050134 XRP) | ok |
| alice finishes it, naming the accepted credential: owner's object count fell by one | 2 | 2 | ok |
| alice finishes it, naming the accepted credential: escrow removed from the ledger | false | false | ok |

### gaps-token-transfer-fee: Token with a transfer fee: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| frank allows the token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1253 | `FBDD32C7162488BC…` |
| frank sets a transfer fee of 1% | AccountSet | tesSUCCESS | tesSUCCESS | 1254 | `A9B64757CA47A40E…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1255 | `0373C3B476F4F2BE…` |
| alice opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1256 | `FF1488CAC86534EB…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1257 | `F729699E4F665F4F…` |
| frank pays alice 100 EUR | Payment | tesSUCCESS | tesSUCCESS | 1258 | `0D07EFB2C36E0D04…` |
| frank pays the listed wallet 100 EUR | Payment | tesSUCCESS | tesSUCCESS | 1259 | `66A43237463769BE…` |
| ordinary owner: escrows 10 EUR for bob | EscrowCreate of 10 EUR |  | tesSUCCESS | 1260 | `BA613958839FB2C4…` |
| listed wallet: escrows 10 EUR for bob | EscrowCreate of 10 EUR | tesSUCCESS | tesSUCCESS | 1261 | `D0F42A79AAC78D5B…` |
| ordinary owner's escrow: bob finishes it after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 69) |  | tesSUCCESS | 1269 | `1454107CF49D65FB…` |
| listed wallet's escrow: bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 31) | tesSUCCESS | tesSUCCESS | 1270 | `9AD064C441A528B3…` |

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
| listed wallet's escrow: bob finishes it after its time: drops destroyed beyond fees in ledger 1270 | 0 | 0 | ok |
| both owners hold the same amount afterwards | "90" | "90" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |

### gaps-token-frozen: Token line frozen by the issuer: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| ordinary owner: escrows 10 EUR for bob | EscrowCreate of 10 EUR |  | tesSUCCESS | 1271 | `B58DCFEEA05C8EAA…` |
| listed wallet: escrows 10 EUR for bob | EscrowCreate of 10 EUR | tesSUCCESS | tesSUCCESS | 1272 | `919CC1AFCCC0B43C…` |
| frank freezes the trust line of the ordinary owner | TrustSet | tesSUCCESS | tesSUCCESS | 1273 | `84F114183B4FD45F…` |
| frank freezes the trust line of the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1274 | `A67675E8A2AF917A…` |
| ordinary owner's escrow: bob finishes it while the owner's line is frozen | EscrowFinish (owner `rDtjeuUa…`, sequence 70) |  | tesSUCCESS | 1281 | `AD2CE76FA2BB5786…` |
| listed wallet's escrow: bob finishes it while the owner's line is frozen | EscrowFinish (owner `rw2hzLZg…`, sequence 32) | tesSUCCESS | tesSUCCESS | 1282 | `E1025EBDEC805907…` |
| frank unfreezes the trust line of the ordinary owner | TrustSet | tesSUCCESS | tesSUCCESS | 1283 | `9876A5065912F496…` |
| frank unfreezes the trust line of the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1284 | `2E8C39CEF097E19A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| listed wallet: escrows 10 EUR for bob: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| escrows 10 EUR for bob: created for both owners, or for neither | false | false | ok |
| frank freezes the trust line of the ordinary owner: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank freezes the trust line of the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it while the owner's line is frozen: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet's escrow: bob finishes it while the owner's line is frozen: drops destroyed beyond fees in ledger 1282 | 0 | 0 | ok |
| frank unfreezes the trust line of the ordinary owner: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| frank unfreezes the trust line of the listed wallet: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| both owners hold the same amount afterwards | "80" | "80" | ok |
| both escrows are gone | [true,true] | [true,true] | ok |

### gaps-token-authorized: Token that needs the issuer's authorization: a listed wallet's escrow behaves like anyone's

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| a new issuer account, grace, is funded | Payment | tesSUCCESS | tesSUCCESS | 1285 | `54A5A8F586A32DD2…` |
| grace requires authorization of holders | AccountSet | tesSUCCESS | tesSUCCESS | 1286 | `DF1D4CA1217B6B99…` |
| grace allows the token to be escrowed | AccountSet | tesSUCCESS | tesSUCCESS | 1287 | `12D15458A0FC29E7…` |
| the listed wallet opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1288 | `AED619A69B644418…` |
| grace authorizes the listed wallet | TrustSet | tesSUCCESS | tesSUCCESS | 1289 | `993B95AED4F34131…` |
| alice opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1290 | `CA5A263F8EECA6BE…` |
| grace authorizes alice | TrustSet | tesSUCCESS | tesSUCCESS | 1291 | `C6F90340736A148E…` |
| bob opens a trust line | TrustSet | tesSUCCESS | tesSUCCESS | 1292 | `B3DDFE8755A8BFFC…` |
| grace authorizes bob | TrustSet | tesSUCCESS | tesSUCCESS | 1293 | `8693BF20FD3FD968…` |
| grace pays alice 100 GBP | Payment | tesSUCCESS | tesSUCCESS | 1294 | `0C3EB6B9358D5C7B…` |
| grace pays the listed wallet 100 GBP | Payment | tesSUCCESS | tesSUCCESS | 1295 | `E3CF90A3150CF12F…` |
| ordinary owner: escrows 10 GBP for bob, who is authorized | EscrowCreate of 10 GBP |  | tesSUCCESS | 1296 | `B7ECAE7A7102D362…` |
| listed wallet: escrows 10 GBP for bob, who is authorized | EscrowCreate of 10 GBP | tesSUCCESS | tesSUCCESS | 1297 | `3D57A5729DDB7A38…` |
| ordinary owner's escrow: bob finishes it after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 72) |  | tesSUCCESS | 1304 | `287DE1D29A0D5355…` |
| listed wallet's escrow: bob finishes it after its time | EscrowFinish (owner `rw2hzLZg…`, sequence 34) | tesSUCCESS | tesSUCCESS | 1305 | `C6D3C183C3E42E81…` |
| ordinary owner: escrows 10 GBP for carol, who is not authorized | EscrowCreate of 10 GBP |  | tecNO_LINE | 1307 | `8190C83B75C4FE75…` |
| listed wallet: escrows 10 GBP for carol, who is not authorized | EscrowCreate of 10 GBP | tecNO_LINE | tecNO_LINE | 1309 | `D7D95147CB038ED9…` |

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
| listed wallet's escrow: bob finishes it after its time: drops destroyed beyond fees in ledger 1305 | 0 | 0 | ok |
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
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1320 to 1330 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,497,934,444.961709 XRP. Supply after: 68,897,934,444.960649 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1330) | 68897934444960649 drops (68,897,934,444.960649 XRP) | 68897934444960649 drops (68,897,934,444.960649 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 5 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1330, hash `7FA4CD4500435763A1827A8C1E199CC2E8ABD65F50C8AC9F4CFCD3DCC969C1F7`. Supply at start: 100,000,000,000 XRP. Supply now: 68,897,934,444.960649 XRP. Removed in total: 31,102,065,555.039351 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.
