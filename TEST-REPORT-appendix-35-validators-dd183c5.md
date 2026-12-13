# EscrowBurn test report, appendix: results of the 35-validator run on the final commit

Generated from `private-network/results-35-validators-commit-dd183c5.json` by `private-network/results-to-markdown.js`. Run of 2026-11-20 15:27 to 20:22 UTC, on the test variant of commit `dd183c5` (see sections 3 and 7.2 of the test report). 35 validators; majority period 4 hours.

This is the same test as in `TEST-REPORT-appendix-35-validators.md`, run on the final commit. Its server logs contain six error lines, all written at 19:10:15 UTC, when the test machine's disk stalled for about ten seconds; section 7.9 of the test report gives the evidence. The run's own log and the error lines are in `private-network/logs-35-validators-dd183c5/`.

Cases passed: **38 of 38**.

Server logs of all 35 validators: 0 invariant failures, 0 fatal messages, 6 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 204 | 2026-11-20 15:29:03 | validators 1 to 28 vote yes | 28 of 35 asked | not enabled |
| 259 | 2026-11-20 15:31:42 | vote count at ledger 257 | 28 of 35 asked | not enabled; 28 of 35 validators voting yes, more than 28 needed |
| 259 | 2026-11-20 15:31:42 | validator 29 votes yes | 29 of 35 asked | not enabled; 28 of 35 validators voting yes, more than 28 needed |
| 515 | 2026-11-20 15:44:32 | vote count at ledger 513 | 29 of 35 asked | not enabled; 29 of 35 validators voting yes, more than 28 needed |
| 515 | 2026-11-20 15:44:32 | validator 29 votes no again | 28 of 35 asked | not enabled; 29 of 35 validators voting yes, more than 28 needed |
| 771 | 2026-11-20 15:57:30 | vote count at ledger 769 | 28 of 35 asked | not enabled; 28 of 35 validators voting yes, more than 28 needed |
| 771 | 2026-11-20 15:57:30 | validators 29 to 33 vote yes | 33 of 35 asked | not enabled; 28 of 35 validators voting yes, more than 28 needed |
| 1027 | 2026-11-20 16:10:20 | vote count at ledger 1025 | 33 of 35 asked | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 1102 | 2026-11-20 16:14:02 | validator 34 stopped | 33 of 34 asked | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 1405 | 2026-11-20 16:29:21 | validator 5 stopped | 32 of 34 asked | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 1550 | 2026-11-20 16:36:41 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 2147 | 2026-11-20 17:06:41 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 2744 | 2026-11-20 17:36:41 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 3341 | 2026-11-20 18:06:41 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 3938 | 2026-11-20 18:36:42 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 4533 | 2026-11-20 19:06:42 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 5124 | 2026-11-20 19:36:43 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 5721 | 2026-11-20 20:06:50 | majority still held (since 2026-11-20 16:10:11) |  | not enabled; 33 of 35 validators voting yes, more than 28 needed |
| 5920 | 2026-11-20 20:16:50 | amendment enabled |  | enabled |
| 6015 | 2026-11-20 20:21:40 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-11-20 15:44:30 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 769 | 2026-11-20 15:57:21 | lost majority | `9DB101DE8C41891351F34C052F9439D688D256332D37BC72A15C83A09761D63F` |
| 1025 | 2026-11-20 16:10:12 | got majority | `B4309403383A97533F88515D02B669611ABF4CC203D5B1225FC7EA9A6F402E2B` |
| 5889 | 2026-11-20 20:15:12 | enabled | `F011341A87ECA313FFCD206A16160D37FB36CDBDA8A625C2A92A72B27B0B1921` |

## B. Vote counts

### voting-28-of-35: 28 of 35 validators voting yes (exactly 80%) is not a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 28 | 28 | ok |
| validators counted | 35 | 35 | ok |
| yes votes needed: more than | 28 | 28 | ok |
| the ledger records a majority for the amendment | false | false | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "none" | "none" | ok |

Checked at ledger 259.

### voting-29-of-35: 29 of 35 validators voting yes is a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 29 | 29 | ok |
| validators counted | 35 | 35 | ok |
| yes votes needed: more than | 28 | 28 | ok |
| the ledger records a majority for the amendment | true | true | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "got majority" | "got majority" | ok |

Checked at ledger 515. Majority recorded since 2026-11-20 15:44:23 UTC.

### voting-lost: Dropping back to 28 of 35 loses the majority, and the waiting period is abandoned

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 28 | 28 | ok |
| validators counted | 35 | 35 | ok |
| yes votes needed: more than | 28 | 28 | ok |
| the ledger records a majority for the amendment | false | false | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "lost majority" | "lost majority" | ok |

Checked at ledger 771.

### voting-33-of-35: 33 of 35 validators voting yes regains the majority; the 4-hour wait starts again

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 33 | 33 | ok |
| validators counted | 35 | 35 | ok |
| yes votes needed: more than | 28 | 28 | ok |
| the ledger records a majority for the amendment | true | true | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "got majority" | "got majority" | ok |

Checked at ledger 1027. Majority recorded since 2026-11-20 16:10:11 UTC.

### voting-one-offline: A no-voting validator offline: its last vote is kept, the count stays 33 of 35 and the majority stands

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 33 | 33 | ok |
| validators counted | 35 | 35 | ok |
| yes votes needed: more than | 28 | 28 | ok |
| the ledger records a majority for the amendment | true | true | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "got majority" | "got majority" | ok |

Checked at ledger 1291. Majority recorded since 2026-11-20 16:10:11 UTC.

### voting-yes-voter-offline: A yes-voting validator offline: its last vote is kept, the count stays 33 of 35 and the majority stands

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 33 | 33 | ok |
| validators counted | 35 | 35 | ok |
| yes votes needed: more than | 28 | 28 | ok |
| the ledger records a majority for the amendment | true | true | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "got majority" | "got majority" | ok |

Checked at ledger 1546. Majority recorded since 2026-11-20 16:10:11 UTC.

## C. Before the amendment is enabled

### pre-listed-locked: Listed wallet's locked escrow cannot be finished or cancelled yet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 206 | `69D4B9935289BB73…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 207 | `882690F6648BDD47…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 208 | `FB0A0279B84F5DDA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 206 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 208 | 0 | 0 | ok |

### pre-listed-unlocked: Listed wallet's unlocked escrow is delivered normally

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `r9NpyVfL…`, sequence 9001) | tesSUCCESS | tesSUCCESS | 209 | `661342F4EB494140…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 1208052674 drops (1,208.052674 XRP) | 1208052674 drops (1,208.052674 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 209 | 0 | 0 | ok |

### pre-listed-expired: Listed wallet's expired escrow can be cancelled back to its owner

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish after the cancel time | EscrowFinish (owner `rfWPPQBY…`, sequence 9002) | tecNO_PERMISSION | tecNO_PERMISSION | 210 | `8DD4A6E4D42D0F98…` |
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9002) | tesSUCCESS | tesSUCCESS | 211 | `42F1B85B5C397826…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got it back | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 211 | 0 | 0 | ok |

### pre-listed-condition: Listed wallet's conditional escrow is delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 212 | `B93CA91E44BC2498…` |
| finish with the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004), with fulfilment | tesSUCCESS | tesSUCCESS | 213 | `68C60D2C1D70357C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 213 | 0 | 0 | ok |

### pre-listed-pays-bob: Listed wallet's unlocked escrow to another account is delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9006) | tesSUCCESS | tesSUCCESS | 214 | `AB913E28C322DF9B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received it | 1004000000000 drops (1,004,000 XRP) | 1004000000000 drops (1,004,000 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 214 | 0 | 0 | ok |

### pre-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 215 | `12B593D5A6BEF54C…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tecNO_PERMISSION | tecNO_PERMISSION | 216 | `ABA7400D8258BD3A…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tesSUCCESS | tesSUCCESS | 229 | `361132A48D85DCAE…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000049999990 drops (1,000,049.99999 XRP) | 1000049999990 drops (1,000,049.99999 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 229 | 0 | 0 | ok |

### pre-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 230 | `9FEF88E2073801FF…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 242 | `655A683222DCCC83…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999949994910 drops (999,949.99491 XRP) | 999949994910 drops (999,949.99491 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 242 | 0 | 0 | ok |

### pre-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 243 | `35DA941EEF9F9061…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 244 | `1EBFAE4CAD68D359…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11), with fulfilment | tesSUCCESS | tesSUCCESS | 246 | `13F0AF8C662606F4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000119999990 drops (1,000,119.99999 XRP) | 1000119999990 drops (1,000,119.99999 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 246 | 0 | 0 | ok |

### pre-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 247 | `0B4E97F0D43FBBB5…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 256 | `9BBE5465490AB6C2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 256 | 0 | 0 | ok |

## D. Majority reached, amendment not yet enabled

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
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 1029 | `7D7F2FF4014164BF…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 1031 | `F14D3A5BB41B199A…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1033 | `2479B04AE32DCBCB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 1029 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 1033 | 0 | 0 | ok |

## E. Validators stopped and started again

### restart-wiped-before: A validator restarted with empty databases, before activation, catches up

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1293 matches validator 1 | "8838D2B4FDB00D04134EE50115FC75E0AEF4636CD7F9FC27E3D0DD9146682819" | "8838D2B4FDB00D04134EE50115FC75E0AEF4636CD7F9FC27E3D0DD9146682819" | ok |
| total XRP matches validator 1 | "99999999999982500" | "99999999999982500" | ok |
| amendment enabled, as on validator 1 | false | false | ok |

Validator 34 was back on the network's ledger 5 seconds after it was started (checked at ledger 1293).

### restart-kept-before: A validator restarted with its databases catches up and still votes yes

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1550 matches validator 1 | "62BC4AA369592A129F37982E25A8F0EE064FB8563693113C2575775A53D74F7F" | "62BC4AA369592A129F37982E25A8F0EE064FB8563693113C2575775A53D74F7F" | ok |
| total XRP matches validator 1 | "99999999999980780" | "99999999999980780" | ok |
| amendment enabled, as on validator 1 | false | false | ok |
| its vote survived the restart: voting no | false | false | ok |

Validator 5 was back on the network's ledger 10 seconds after it was started (checked at ledger 1550).

### restart-wiped-after: A validator restarted with empty databases, after the burns, catches up

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 6015 matches validator 1 | "69E840E3AA3469E019C2DD96725E0639311CFA2565912289C7AFBF0598D8C727" | "69E840E3AA3469E019C2DD96725E0639311CFA2565912289C7AFBF0598D8C727" | ok |
| total XRP matches validator 1 | "68899955999939599" | "68899955999939599" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 10 was back on the network's ledger 10 seconds after it was started (checked at ledger 6015).

## F. After the amendment is enabled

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
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 5922 | `571D415468005BBC…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 5924 | `6119D25FF0E3CE52…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 5925 | `FD7C493338CD9E7C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5922 | 7000000000 drops (7,000 XRP) | 7000000000 drops (7,000 XRP) | ok |
| owner's balance unchanged | 200991999 drops (200.991999 XRP) | 200991999 drops (200.991999 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| finish the same escrow again: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |
| cancel it after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-expired_post: Escrow past its cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 5926 | `8DD4145E01B7FD31…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 5928 | `4536848C6E30F49B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5928 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 5930 | `CBE22C40A9367128…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 5932 | `9FF53A386F3B0095…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5932 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 5934 | `917E752352DF7129…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 5936 | `8FA7FC527500B29F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5936 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1003999994940 drops (1,003,999.99494 XRP) | 1003999994940 drops (1,003,999.99494 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 5938 | `6E6B3E56DAED0ADE…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5938 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 5940 | `002DFDEFAB3E26BB…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 5941 | `48C23FF63336FD30…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5941 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 5942 | `413EDCEF6BF6173D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5942 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 5943 | `2264980627B706A2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5943 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 5944 | `5EC904D3D13B9562…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 5945 | `36955756830424A4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5944 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 5946 | `C6683ECB871E6B3D…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 5947 | `18680E84C9DF638E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 5947 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 500000219727555 drops (500,000,219.727555 XRP) | 500000219727555 drops (500,000,219.727555 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 5948 | `A95327B0FB101A3A…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tecNO_PERMISSION | tecNO_PERMISSION | 5949 | `03C9A76CC36F55A8…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tesSUCCESS | tesSUCCESS | 5961 | `8212B8BD9CA9F9B4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 5961 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 5962 | `639C7D58CA39374E…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 5974 | `B25C599CDA834451…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999749989720 drops (999,749.98972 XRP) | 999749989720 drops (999,749.98972 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 5974 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 5975 | `C1BAB22516A701D0…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 5976 | `37C671411BF61D91…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31), with fulfilment | tesSUCCESS | tesSUCCESS | 5977 | `ABAB7DA4577887EB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 5977 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 5978 | `0A18118CE3C1DC9A…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tesSUCCESS | tesSUCCESS | 5988 | `0C5B95762C59808B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 418050424 drops (418.050424 XRP) | 418050424 drops (418.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 5988 | 0 | 0 | ok |

## G. Burning every real escrow copy, and the audit

### burnall-all-real: Every remaining copy of a real escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 5990 to 6003 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,499,955,999.940769 XRP. Supply after: 68,899,955,999.939689 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 6003) | 68899955999939689 drops (68,899,955,999.939689 XRP) | 68899955999939689 drops (68,899,955,999.939689 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 35 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 6003, hash `B3C02B37239FBC8FA42C967CEC1BCB60827BFECF88928D66FC865BB631237210`. Supply at start: 100,000,000,000 XRP. Supply now: 68,899,955,999.939689 XRP. Removed in total: 31,100,044,000.060311 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.
