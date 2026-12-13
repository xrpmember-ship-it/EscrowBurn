# EscrowBurn test report, appendix: results of the mixed-version network run

Generated from `private-network/results-mixed-network-commit-e2f4f1b.json` by `private-network/results-to-markdown.js`. Run of 2026-11-20, 04:38 to 05:26 UTC. Ten validators and one server that does not validate; majority period 15 minutes; the starting ledger has the main network's amendments enabled.

Two builds took part: the stock build of commit `e2f4f1ba8` (reports `0.0.0-dev+4d9c957`) and a build of the upstream base commit `4d9c957`, which does not contain the amendment (reports `0.0.0-base+4d9c957`). Servers 9, 10 and 11 started on the build without the amendment. Validator 9 was upgraded before the majority, validator 10 after activation, and server 11 (not a validator) last, with empty databases. Section 6.2 of the test report explains the results.

The 172 error lines are all in the logs of servers 10 and 11 from the time they ran the build without the amendment. They are that build's own messages about an amendment it does not support, and its reports that the ledgers it built differ from the network's in exactly the ledgers that contain burns. This is the expected behaviour of a server that has not been upgraded. The run's own log is `private-network/logs-new-tests/mixed-run.log`.

Cases passed: **46 of 46**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 11 servers: 0 invariant failures, 0 fatal messages, 172 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 203 | 2026-11-20 04:39:02 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 8 of 10 asked | not enabled |
| 267 | 2026-11-20 04:42:30 | vote count at ledger 257 | 8 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 270 | 2026-11-20 04:42:33 | validator 9 upgraded, votes yes | 9 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 514 | 2026-11-20 04:54:51 | vote count at ledger 513 | 9 of 10 asked | not enabled; 9 of 10 validators voting yes, more than 8 needed |
| 1026 | 2026-11-20 05:20:41 | amendment enabled |  | enabled |
| 1127 | 2026-11-20 05:25:51 | burns done with two servers blocked |  | enabled |
| 1132 | 2026-11-20 05:26:02 | all servers upgraded |  | enabled |
| 1144 | 2026-11-20 05:26:41 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-11-20 04:54:50 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-11-20 05:20:40 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

Servers at each event (the numbers are server numbers):

| Ledger | Event | Build without the amendment | Voting yes | Amendment blocked | Not taking part |
|---|---|---|---|---|---|
| 203 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 267 | vote count at ledger 257 | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 270 | validator 9 upgraded, votes yes | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 514 | vote count at ledger 513 | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 1026 | amendment enabled | 10, 11 |  | 10, 11 | 10, 11 |
| 1127 | burns done with two servers blocked | 10, 11 |  | 10, 11 | 10, 11 |
| 1132 | all servers upgraded | none |  | none | none |
| 1144 | end | none |  | none | none |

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

Checked at ledger 267.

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

Checked at ledger 514. Majority recorded since 2026-11-20 04:54:42 UTC.

## C. Before the amendment is enabled

### pre-listed-locked: Listed wallet's locked escrow cannot be finished or cancelled yet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 205 | `6A5D01A1E7A9E149…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 207 | `84E990A13DF93F3D…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 209 | `FB0A0279B84F5DDA…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 205 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 209 | 0 | 0 | ok |

### pre-listed-unlocked: Listed wallet's unlocked escrow is delivered normally

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `r9NpyVfL…`, sequence 9001) | tesSUCCESS | tesSUCCESS | 211 | `AF635334C1F4CA0A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 1208052674 drops (1,208.052674 XRP) | 1208052674 drops (1,208.052674 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 211 | 0 | 0 | ok |

### pre-listed-expired: Listed wallet's expired escrow can be cancelled back to its owner

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish after the cancel time | EscrowFinish (owner `rfWPPQBY…`, sequence 9002) | tecNO_PERMISSION | tecNO_PERMISSION | 212 | `6F2CA2C2459A6765…` |
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9002) | tesSUCCESS | tesSUCCESS | 213 | `5C5599262786CDFC…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish after the cancel time: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got it back | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| cancel: drops destroyed beyond fees in ledger 213 | 0 | 0 | ok |

### pre-listed-condition: Listed wallet's conditional escrow is delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 214 | `DF24F2A9D0B81213…` |
| finish with the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9004), with fulfilment | tesSUCCESS | tesSUCCESS | 215 | `7D8396A2C377BD38…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner (its own destination) received it | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 215 | 0 | 0 | ok |

### pre-listed-pays-bob: Listed wallet's unlocked escrow to another account is delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9006) | tesSUCCESS | tesSUCCESS | 217 | `7D9E3B63BA73671C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received it | 1004000000000 drops (1,004,000 XRP) | 1004000000000 drops (1,004,000 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 217 | 0 | 0 | ok |

### pre-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 219 | `CFE0A764C6704698…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tecNO_PERMISSION | tecNO_PERMISSION | 221 | `6FD0B266259D73A1…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tesSUCCESS | tesSUCCESS | 233 | `D0E81E38A1F21742…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000049999990 drops (1,000,049.99999 XRP) | 1000049999990 drops (1,000,049.99999 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 233 | 0 | 0 | ok |

### pre-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 235 | `2FD22EEF44ECD610…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 249 | `A69056AC760DF1EB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999949994910 drops (999,949.99491 XRP) | 999949994910 drops (999,949.99491 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 249 | 0 | 0 | ok |

### pre-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 251 | `1C744F366184B2B1…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 253 | `54CEB804A084A0C8…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11), with fulfilment | tesSUCCESS | tesSUCCESS | 255 | `1E9AAE0002C073C7…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000119999990 drops (1,000,119.99999 XRP) | 1000119999990 drops (1,000,119.99999 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 255 | 0 | 0 | ok |

### pre-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 257 | `8C235318A45BD0BC…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 266 | `F37D57A01B02662E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 266 | 0 | 0 | ok |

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
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 516 | `83D1F9124F0EEC5A…` |
| cancel it | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 518 | `9ABEEB371071252A…` |
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 519 | `DE2D8B16C873B79A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 516 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 519 | 0 | 0 | ok |

## E. Validators stopped and started again

### restart-upgraded-before: A validator upgraded before the vote rejoins and votes yes

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 270 matches validator 1 | "7FF0BD9968E3DBDB26F88451C27326F1928170FCFF06AE6195A6A14A50DB21C1" | "7FF0BD9968E3DBDB26F88451C27326F1928170FCFF06AE6195A6A14A50DB21C1" | ok |
| total XRP matches validator 1 | "99999999999989380" | "99999999999989380" | ok |
| amendment enabled, as on validator 1 | false | false | ok |

Validator 9 was back on the network's ledger 5 seconds after it was started (checked at ledger 270).

### restart-upgraded-after: A blocked validator upgraded after activation catches up and validates again

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1129 matches validator 1 | "7E67BF1978C82D9742BD7259570B243A8A4A8BC36F9AEF62ECCB98D84B20C676" | "7E67BF1978C82D9742BD7259570B243A8A4A8BC36F9AEF62ECCB98D84B20C676" | ok |
| total XRP matches validator 1 | "99499934999968749" | "99499934999968749" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 10 was back on the network's ledger 5 seconds after it was started (checked at ledger 1129).

### restart-upgraded-after-wiped: A blocked non-validating server upgraded with empty databases catches up

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1131 matches validator 1 | "D557D580226984B3C7DD833C2EEDC6BE179B60A5F8270BF86BBCA58E6F980F29" | "D557D580226984B3C7DD833C2EEDC6BE179B60A5F8270BF86BBCA58E6F980F29" | ok |
| total XRP matches validator 1 | "99499934999968739" | "99499934999968739" | ok |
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

423 attempts, each in a different ledger, from ledger 521 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1025. Burned in ledger 1026.

## G. Servers running a build without the amendment

### mixed-before-vote: Builds with and without the amendment agree on every ledger while it is not enabled

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [9,10,11] | [9,10,11] | ok |
| servers that returned ledger 266 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 266, hash `4360EF39AB8FBF211E27640DF04319F4DBEF04C69064DB5983AF14BCB724D91A`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 9, 10, 11. Builds: 0.0.0-dev+4d9c957 and 0.0.0-base+4d9c957.

### mixed-old-warned: Servers without the amendment warn their operators once it has a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| the ledger records a majority for the amendment | true | true | ok |
| server 10: still running normally | true | true | ok |
| server 10: not amendment blocked | false | false | ok |
| server 10: warns that an unsupported amendment has a majority | true | true | ok |
| server 10: activation time it announces (majority time plus the waiting period) | 848466582 | 848466582 | ok |
| server 11: still running normally | true | true | ok |
| server 11: not amendment blocked | false | false | ok |
| server 11: warns that an unsupported amendment has a majority | true | true | ok |
| server 11: activation time it announces (majority time plus the waiting period) | 848466582 | 848466582 | ok |

Server 10 at ledger 519 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Nov-20 05:09:42.000000000 UTC)

Server 11 at ledger 519 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Nov-20 05:09:42.000000000 UTC)

### mixed-during-majority: All servers still agree on every ledger while the majority is held

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [10,11] | [10,11] | ok |
| servers that returned ledger 519 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 519, hash `B1B3C8FB7EF287B3A55B3B30AD30A4081710AC53E45BDE410011F390F46C281E`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 10, 11. Builds: 0.0.0-dev+4d9c957 and 0.0.0-base+4d9c957.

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

Server 10: state `connected`; last validated ledger it reports 1026, and 1035 thirty seconds later (the network was at 1035). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

Server 11: state `connected`; last validated ledger it reports 1026, and 1035 thirty seconds later (the network was at 1035). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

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
| servers that returned ledger 1126 | 9 | 9 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1126, hash `5F19D5E7637E8B97977A84DADB0BD4CEF0D38B9E240BA9F993FFE1BED8051865`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9. Of these, running the build without the amendment: none. Builds: 0.0.0-dev+4d9c957.

### mixed-final: All eleven servers agree on the final ledger

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [] | [] | ok |
| servers that returned ledger 1143 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1143, hash `2BC8FC55A65E4DB6EB0F9917AF0E0A1CB95E5ACD4B682E6900CA3A28DAE13E09`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: none. Builds: 0.0.0-dev+4d9c957.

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
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 1057 | `FA13762D41DCA812…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1058 | `ACE2E57F6EEBB039…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1059 | `9DBBC3A44202530E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1057 | 7000000000 drops (7,000 XRP) | 7000000000 drops (7,000 XRP) | ok |
| owner's balance unchanged | 200991999 drops (200.991999 XRP) | 200991999 drops (200.991999 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| finish the same escrow again: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |
| cancel it after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-expired_post: Escrow past its cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1060 | `FF8797600912C140…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1061 | `73CCEE1CE3C10254…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1061 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1063 | `373FDB702C515FC7…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1065 | `5A14DEA3D56E0380…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1065 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1067 | `0F175654300B332F…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1069 | `C619931ABE99295B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1069 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1003999994940 drops (1,003,999.99494 XRP) | 1003999994940 drops (1,003,999.99494 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1071 | `F8AA7B5CCF6BC1BC…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1071 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1073 | `110B09E8AD814CF7…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1075 | `43482C88F2FF6832…` |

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
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1079 | `EA76099A34F91715…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 1080 | `D8C4CB5770584CD9…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1079 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1081 | `A6170986F11CA73D…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 1082 | `D667F4B621E0F983…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1082 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 500000219727555 drops (500,000,219.727555 XRP) | 500000219727555 drops (500,000,219.727555 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1083 | `F338736FC0C9FEA6…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tecNO_PERMISSION | tecNO_PERMISSION | 1084 | `457B43A49548FDE7…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1096 | `EBB61304B2893B7F…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1109 | `0286511E1B57F576…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1112 | `4A9121A5EAEC3DF5…` |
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
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1123 | `9CE59A5AEAE62E4A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1123 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| first escrow removed | false | false | ok |
| second escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |
| bob, the second escrow's destination, received nothing | 1003999989880 drops (1,003,999.98988 XRP) | 1003999989880 drops (1,003,999.98988 XRP) | ok |

### batch-burn-and-payment: A burn and an ordinary payment in one Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1124 | `A23A90EDAC824962…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1124 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000246999960 drops (1,000,246.99996 XRP) | 1000246999960 drops (1,000,246.99996 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1125 | `58C046BF18D5B144…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1125 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1126 | `53A71631AFDF7C94…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1126 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## J. Burning every real escrow copy, and the audit

### burnall-all-real: Every remaining copy of a real escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1133 to 1143 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,499,934,999.968729 XRP. Supply after: 68,899,934,999.967679 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1143) | 68899934999967679 drops (68,899,934,999.967679 XRP) | 68899934999967679 drops (68,899,934,999.967679 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 11 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1143, hash `2BC8FC55A65E4DB6EB0F9917AF0E0A1CB95E5ACD4B682E6900CA3A28DAE13E09`. Supply at start: 100,000,000,000 XRP. Supply now: 68,899,934,999.967679 XRP. Removed in total: 31,100,065,000.032321 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.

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
| 10 | 0 | 0 | 84 | `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 05:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (10); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `LedgerHistory:ERR MISMATCH: seq=1057 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1060 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1061 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (2); `LedgerHistory:ERR MISMATCH: seq=1065 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1069 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1071 built:<id> then:<id>` (1); `NetworkOPs:ERR JUMP last closed ledger to <id>` (4); `LedgerHistory:ERR MISMATCH: seq=1075 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1077 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1079 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1082 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1123 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1124 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1126 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 5 built and 5 valid transactions.` (1) |
| 11 | 0 | 0 | 88 | `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 05:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `NetworkOPs:ERR JUMP last closed ledger to <id>` (8); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (10); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `LedgerHistory:ERR MISMATCH: seq=1057 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1060 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1061 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (2); `LedgerHistory:ERR MISMATCH: seq=1065 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1069 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1071 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1075 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1077 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1079 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1082 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1123 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1124 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1126 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 5 built and 5 valid transactions.` (1) |

What the servers wrote about unsupported amendments or being blocked (first lines of each kind):

Server 10:

```
2026-Nov-20 04:54:48.929163797 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Nov-20 04:54:48.931863685 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 05:09:42.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Nov-20 05:20:37.630299780 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Nov-20 05:20:37.630363180 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```

Server 11:

```
2026-Nov-20 04:54:48.743888936 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Nov-20 04:54:48.933453872 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 05:09:42.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Nov-20 05:20:38.181205919 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Nov-20 05:20:38.181256544 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```
