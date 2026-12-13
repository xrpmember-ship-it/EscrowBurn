# EscrowBurn test report, appendix: mixed-version network, patched and unpatched 3.5.0-rc1

Generated from `private-network/results-mixed-same-release-350rc1-6fc9450.json` by `private-network/results-to-markdown.js`. Run of 2026-11-25, 18:06 to 18:55 UTC. Ten validators and one server that does not validate; majority period 15 minutes; the starting ledger has the main network's amendments enabled.

This is the mixed-network test of `TEST-REPORT-appendix-mixed-release-350rc1-6fc9450.md` with the builds without the amendment exchanged, so that the servers that vote for the amendment and the validators that do not know it run **the same upstream release**. Validators 1 to 8 ran the stock build of the release candidate, upstream `3.5.0-rc1` plus the amendment at commit `6fc9450` (reports `3.5.0-rc1+escrowburn.6fc9450`). Validators 9 and 10 started on upstream `3.5.0-rc1` without the amendment (reports `3.5.0-rc1`). Server 11, which does not validate, started on the released server 3.4.1 (reports `3.4.1`). Validator 9 was upgraded before the majority, validator 10 and server 11 after activation. Section 7.19 of the test report describes the run and section 7.4 explains the cases.

The 176 error lines are all in the logs of servers 10 and 11 (93 and 83), from the time they ran a build without the amendment. The kinds are those of the run with 3.4.1. Validator 10, on unpatched `3.5.0-rc1`, has 13 lines that say it moved to the network's ledger, all between the moment it was blocked and its upgrade. Servers 1 to 9 have no error line. The lines are in `private-network/logs-new-tests/error-lines-other-networks-350rc1-6fc9450.txt`, and the run's own log is `private-network/logs-new-tests/mixed-same-release-run-350rc1-6fc9450.log`.

Cases passed: **46 of 46**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 11 servers: 0 invariant failures, 0 fatal messages, 176 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 203 | 2026-11-25 18:08:00 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 8 of 10 asked | not enabled |
| 260 | 2026-11-25 18:10:40 | vote count at ledger 257 | 8 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 262 | 2026-11-25 18:10:42 | validator 9 upgraded, votes yes | 9 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 515 | 2026-11-25 18:23:30 | vote count at ledger 513 | 9 of 10 asked | not enabled; 9 of 10 validators voting yes, more than 8 needed |
| 1025 | 2026-11-25 18:49:20 | amendment enabled |  | enabled |
| 1126 | 2026-11-25 18:54:22 | burns done with two servers blocked |  | enabled |
| 1131 | 2026-11-25 18:54:41 | all servers upgraded |  | enabled |
| 1143 | 2026-11-25 18:55:20 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-11-25 18:23:21 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-11-25 18:49:20 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

Servers at each event (the numbers are server numbers):

| Ledger | Event | Build without the amendment | Voting yes | Amendment blocked | Not taking part |
|---|---|---|---|---|---|
| 203 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 260 | vote count at ledger 257 | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 262 | validator 9 upgraded, votes yes | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 515 | vote count at ledger 513 | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 1025 | amendment enabled | 10, 11 |  | 10, 11 | 10, 11 |
| 1126 | burns done with two servers blocked | 10, 11 |  | 10, 11 | 10, 11 |
| 1131 | all servers upgraded | none |  | none | none |
| 1143 | end | none |  | none | none |

## B. Vote counts

### voting-8-of-10: 8 of 10 validators voting yes is not a majority; a validator without the amendment counts as a no

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 8 | 8 | ok |
| validators counted | 10 | 10 | ok |
| yes votes needed: more than | 8 | 8 | ok |
| the ledger records a majority for the amendment | false | false | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "none" | "none" | ok |

Checked at ledger 260.

### voting-9-of-10: 9 of 10 validators voting yes is a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| validators voting yes at the last count | 9 | 9 | ok |
| validators counted | 10 | 10 | ok |
| yes votes needed: more than | 8 | 8 | ok |
| the ledger records a majority for the amendment | true | true | ok |
| amendment enabled | false | false | ok |
| latest amendment pseudo-transaction | "got majority" | "got majority" | ok |

Checked at ledger 515. Majority recorded since 2026-11-25 18:23:20 UTC.

## C. Before the amendment is enabled

### pre-listed-locked: Listed wallet's locked escrow cannot be finished or cancelled yet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 205 | `6A5D01A1E7A9E149…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 206 | `84E990A13DF93F3D…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 207 | `10E0C4BB9A3D942B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 205 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 207 | 0 | 0 | ok |

### pre-listed-unlocked: Listed wallet's unlocked escrow is delivered normally

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `r9NpyVfL…`, sequence 9001) | tesSUCCESS | tesSUCCESS | 208 | `F51FC48AFD77324A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 1208052674 drops (1,208.052674 XRP) | 1208052674 drops (1,208.052674 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 208 | 0 | 0 | ok |

### pre-listed-expired: Listed wallet's expired escrow can be cancelled back to its owner

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish after the cancel time | EscrowFinish (owner `rfWPPQBY…`, sequence 9002) | tecNO_PERMISSION | tecNO_PERMISSION | 209 | `2639D9836F3FAC6A…` |
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9002) | tesSUCCESS | tesSUCCESS | 210 | `1442A5D761572930…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got it back | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 210 | 0 | 0 | ok |

### pre-listed-condition: Listed wallet's conditional escrow is delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 211 | `DFA2D4EB5FAFC358…` |
| finish with the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004), with fulfilment | tesSUCCESS | tesSUCCESS | 212 | `18B12F47FFD38CF3…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 212 | 0 | 0 | ok |

### pre-listed-pays-bob: Listed wallet's unlocked escrow to another account is delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9006) | tesSUCCESS | tesSUCCESS | 214 | `2454A50061C9EA10…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received it | 1004000000000 drops (1,004,000 XRP) | 1004000000000 drops (1,004,000 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 214 | 0 | 0 | ok |

### pre-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 216 | `F773AC185231A714…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tecNO_PERMISSION | tecNO_PERMISSION | 218 | `97B389F3ABD07BED…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tesSUCCESS | tesSUCCESS | 228 | `E4F15DEDC781C24E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000049999990 drops (1,000,049.99999 XRP) | 1000049999990 drops (1,000,049.99999 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 228 | 0 | 0 | ok |

### pre-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 230 | `DA0C928352D3B646…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 242 | `A173AE9A7D3FA14A…` |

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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 244 | `448935ED10CC2FDF…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 246 | `834825FB3CEAB6B5…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11), with fulfilment | tesSUCCESS | tesSUCCESS | 248 | `379AB279CDD548B8…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000119999990 drops (1,000,119.99999 XRP) | 1000119999990 drops (1,000,119.99999 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 248 | 0 | 0 | ok |

### pre-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 250 | `2E1BDF3566702D08…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 259 | `5B987B11A002A2FD…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 259 | 0 | 0 | ok |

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
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 517 | `2C0C4F00FC1AC2A2…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 519 | `EDD7670303761AFE…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 521 | `A0050E8CFC0CE214…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 517 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 521 | 0 | 0 | ok |

## E. Validators stopped and started again

### restart-upgraded-before: A validator upgraded before the vote rejoins and votes yes

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 262 matches validator 1 | "F4A9C6639FC1B53F61EA04B0E40F642E99E9747B6082808C39D3B2D5AFD0E1FB" | "F4A9C6639FC1B53F61EA04B0E40F642E99E9747B6082808C39D3B2D5AFD0E1FB" | ok |
| total XRP matches validator 1 | "99999999999989440" | "99999999999989440" | ok |
| amendment enabled, as on validator 1 | false | false | ok |

Validator 9 was back on the network's ledger 5 seconds after it was started (checked at ledger 262).

### restart-upgraded-after: A blocked validator upgraded after activation catches up and validates again

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1128 matches validator 1 | "2D2B3F129C487699B2B9A6FE96FF0CEDADD8A2166BE182E5601210DF58A38A48" | "2D2B3F129C487699B2B9A6FE96FF0CEDADD8A2166BE182E5601210DF58A38A48" | ok |
| total XRP matches validator 1 | "99499934999969049" | "99499934999969049" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 10 was back on the network's ledger 5 seconds after it was started (checked at ledger 1128).

### restart-upgraded-after-wiped: A blocked non-validating server upgraded with empty databases catches up

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1131 matches validator 1 | "DFE79E54F7D6D0D7E97EB43B2AF1328476F751568F6692BA11AD570E945E8D89" | "DFE79E54F7D6D0D7E97EB43B2AF1328476F751568F6692BA11AD570E945E8D89" | ok |
| total XRP matches validator 1 | "99499934999969029" | "99499934999969029" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 11 was back on the network's ledger 5 seconds after it was started (checked at ledger 1131).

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

393 attempts, each in a different ledger, from ledger 523 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1025. Burned in ledger 1026.

## G. Servers running a build without the amendment

### mixed-before-vote: Builds with and without the amendment agree on every ledger while it is not enabled

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [9,10,11] | [9,10,11] | ok |
| servers that returned ledger 259 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 259, hash `023FA19CB9C63B5672C929DCCCE094685FAB0492444D4C9CF48FD6491481C53F`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 9, 10, 11. Builds: 3.5.0-rc1+escrowburn.6fc9450 and 3.5.0-rc1 and 3.4.1.

### mixed-old-warned: Servers without the amendment warn their operators once it has a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| the ledger records a majority for the amendment | true | true | ok |
| server 10: still running normally | true | true | ok |
| server 10: not amendment blocked | false | false | ok |
| server 10: warns that an unsupported amendment has a majority | true | true | ok |
| server 10: activation time it announces (majority time plus the waiting period) | 848947100 | 848947100 | ok |
| server 11: still running normally | true | true | ok |
| server 11: not amendment blocked | false | false | ok |
| server 11: warns that an unsupported amendment has a majority | true | true | ok |
| server 11: activation time it announces (majority time plus the waiting period) | 848947100 | 848947100 | ok |

Server 10 at ledger 521 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Nov-25 18:38:20.000000000 UTC)

Server 11 at ledger 521 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Nov-25 18:38:20.000000000 UTC)

### mixed-during-majority: All servers still agree on every ledger while the majority is held

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [10,11] | [10,11] | ok |
| servers that returned ledger 521 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 521, hash `7A8CF17856D8B61B47DCFE597BC8FE29ED3761C2F894C6BEB15AE3E8C6CA516C`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 10, 11. Builds: 3.5.0-rc1+escrowburn.6fc9450 and 3.5.0-rc1 and 3.4.1.

### mixed-old-blocked: Servers without the amendment stop taking part when it is enabled

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled on the network | true | true | ok |
| server 10: reports itself amendment blocked | true | true | ok |
| server 10: warning that it must be updated | true | true | ok |
| server 10: no longer takes part in consensus | false | false | ok |
| server 10: refuses a transaction | "amendmentBlocked" | "amendmentBlocked" | ok |
| server 11: reports itself amendment blocked | true | true | ok |
| server 11: warning that it must be updated | true | true | ok |
| server 11: no longer takes part in consensus | false | false | ok |
| server 11: refuses a transaction | "amendmentBlocked" | "amendmentBlocked" | ok |

Server 10: state `connected`; last validated ledger it reports 1026, and 1036 thirty seconds later (the network was at 1036). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

Server 11: state `connected`; last validated ledger it reports 1026, and 1036 thirty seconds later (the network was at 1036). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

### mixed-network-continues: The network keeps validating with 9 of its 10 validators

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| ledgers validated in one minute: at least ten | true | true | ok |
| validators the first server sees proposing, besides itself | 8 | 8 | ok |
| first server's state | true | true | ok |

20 ledgers validated in one minute, up to ledger 1056. The network has 10 validators; amendment blocked among them: validator 10. Quorum: 8.

### mixed-after-burns: The nine upgraded validators agree on the ledger after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [] | [] | ok |
| servers that returned ledger 1125 | 9 | 9 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1125, hash `933881F931DB3E4BB66CACE50BAF5E8B3D0F110222C95194DD95CE63019D8131`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9. Of these, running the build without the amendment: none. Builds: 3.5.0-rc1+escrowburn.6fc9450.

### mixed-final: All eleven servers agree on the final ledger

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [] | [] | ok |
| servers that returned ledger 1142 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1142, hash `EB2F3623B58F7D70E005DA8FE3BD259655C8D0AF2E9780E8F904C949E4CC41A3`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: none. Builds: 3.5.0-rc1+escrowburn.6fc9450.

## H. After the amendment is enabled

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
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 1058 | `FA13762D41DCA812…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1059 | `AE0BFCB2E9859057…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1060 | `A02AC4F16DCAE9C7…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1058 | 7000000000 drops (7,000 XRP) | 7000000000 drops (7,000 XRP) | ok |
| owner's balance unchanged | 200991999 drops (200.991999 XRP) | 200991999 drops (200.991999 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| finish the same escrow again: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |
| cancel it after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-expired_post: Escrow past its cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1062 | `9B4511CF9337EB08…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1064 | `0852B4DD1D115EF3…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1064 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1066 | `2C2B75FD3765BBE9…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1068 | `BFD14614FB36B6A0…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1068 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1070 | `A5142A0365C5A7AE…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1072 | `2F1476FE1EBF30FA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1072 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1003999994940 drops (1,003,999.99494 XRP) | 1003999994940 drops (1,003,999.99494 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1073 | `FF51CA73E81FB0FA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1073 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1074 | `891CD15CDBD1E21E…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1075 | `3B7DEDB31B380B8B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1075 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 1076 | `8DB5E67F796494A4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1076 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 1077 | `778FD2853D1BB85E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1077 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1078 | `EA76099A34F91715…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 1079 | `EA0D4AA72B2FB918…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1078 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1080 | `BA93BF87E6134D7A…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 1081 | `7A8EAA4FEE8910A9…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1081 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 500000219727555 drops (500,000,219.727555 XRP) | 500000219727555 drops (500,000,219.727555 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1082 | `18A1BA3982FF2F97…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tecNO_PERMISSION | tecNO_PERMISSION | 1083 | `D6FFEB57EFA41B94…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tesSUCCESS | tesSUCCESS | 1095 | `98B035C7E3583B09…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 1095 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1096 | `4BC739285A65D37F…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 1108 | `876FD2007FCC2139…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999749989720 drops (999,749.98972 XRP) | 999749989720 drops (999,749.98972 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 1108 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1109 | `7334203BA079A2C2…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1110 | `C527153147011C53…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31), with fulfilment | tesSUCCESS | tesSUCCESS | 1111 | `87CA4750809EE1D2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 1111 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1112 | `17595CC02CB4A5E1…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tesSUCCESS | tesSUCCESS | 1121 | `95C8BBBF35426EB2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 418050424 drops (418.050424 XRP) | 418050424 drops (418.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 1121 | 0 | 0 | ok |

## I. Burns inside Batch transactions

### batch-two-burns: Two burns in one all-or-nothing Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1122 | `9CE59A5AEAE62E4A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1122 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| first escrow removed | false | false | ok |
| second escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |
| bob, the second escrow's destination, received nothing | 1003999989880 drops (1,003,999.98988 XRP) | 1003999989880 drops (1,003,999.98988 XRP) | ok |

### batch-burn-and-payment: A burn and an ordinary payment in one Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1123 | `E1A2F2315B07491E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1123 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000246999960 drops (1,000,246.99996 XRP) | 1000246999960 drops (1,000,246.99996 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1124 | `00913C793FD09D70…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1124 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1125 | `E6D9A277235514F1…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1125 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## J. Burning every real escrow copy, and the audit

### burnall-all-real: Every remaining copy of a real escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1133 to 1142 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,499,934,999.969029 XRP. Supply after: 68,899,934,999.967969 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1142) | 68899934999967969 drops (68,899,934,999.967969 XRP) | 68899934999967969 drops (68,899,934,999.967969 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 11 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1142, hash `EB2F3623B58F7D70E005DA8FE3BD259655C8D0AF2E9780E8F904C949E4CC41A3`. Supply at start: 100,000,000,000 XRP. Supply now: 68,899,934,999.967969 XRP. Removed in total: 31,100,065,000.032031 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.

## K. Server logs

| Server | Invariant failures | Fatal | Errors | Kinds of error line (count) |
|---|---|---|---|---|
| 1 | 0 | 0 | 0 |  |
| 2 | 0 | 0 | 0 |  |
| 3 | 0 | 0 | 0 |  |
| 4 | 0 | 0 | 0 |  |
| 5 | 0 | 0 | 0 |  |
| 6 | 0 | 0 | 0 |  |
| 7 | 0 | 0 | 0 |  |
| 8 | 0 | 0 | 0 |  |
| 9 | 0 | 0 | 0 |  |
| 10 | 0 | 0 | 93 | `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-25 18:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (10); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `NetworkOPs:ERR JUMP last closed ledger to <id>` (13); `LedgerHistory:ERR MISMATCH: seq=1058 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1062 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1064 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1068 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (2); `LedgerHistory:ERR MISMATCH: seq=1072 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1073 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1075 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1077 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1078 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1081 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1122 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1123 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1125 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 4 built and 4 valid transactions.` (1) |
| 11 | 0 | 0 | 83 | `LedgerMaster:ERR Check for upgrade: A majority of trusted validators are running a newer version.` (1); `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-25 18:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (10); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `NetworkOPs:ERR JUMP last closed ledger to <id>` (2); `LedgerHistory:ERR MISMATCH: seq=1058 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1062 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1064 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1068 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (2); `LedgerHistory:ERR MISMATCH: seq=1072 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1073 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1075 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1077 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1078 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1081 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1122 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1123 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1125 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 4 built and 4 valid transactions.` (1) |

What the servers wrote about unsupported amendments or being blocked (first lines of each kind):

Server 10:

```
2026-Nov-25 18:23:22.865602236 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Nov-25 18:23:22.866477801 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-25 18:38:20.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Nov-25 18:49:19.501389560 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Nov-25 18:49:19.501486460 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```

Server 11:

```
2026-Nov-25 18:23:22.557207463 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Nov-25 18:23:22.603693347 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-25 18:38:20.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Nov-25 18:49:20.101501753 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Nov-25 18:49:20.101621094 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```
