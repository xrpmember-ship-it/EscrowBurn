# EscrowBurn test report, appendix: mixed-version network, patched and unpatched 3.5.0

Generated from `private-network/results-mixed-same-release-350-1cb8ea4.json` by `private-network/results-to-markdown.js`. Run of 2026-12-13, 06:35 to 07:24 UTC. Ten validators and one server that does not validate; majority period 15 minutes; the starting ledger has the main network's amendments enabled.

This is the mixed-network test with the builds without the amendment exchanged, so that the servers that vote for the amendment and the validators that do not know it run **the same upstream release**. Validators 1 to 8 ran the stock build of the release, upstream `3.5.0` plus the amendment, commit `1cb8ea4` of branch `feat/escrow-burn-3.5.0` (reports `3.5.0+escrowburn.1cb8ea4`). Validators 9 and 10 started on upstream `3.5.0` without the amendment and server 11 on release 3.4.1.

The 176 error lines are all in the logs of servers 10 and 11 (95 and 81), from the time they ran a build without the amendment; the kinds are those of the run with 3.4.1. Servers 1 to 9 have no error line. The counts by kind are at the end of `private-network/logs-new-tests/mixed-same-release-run-350-1cb8ea4.log`.

Cases passed: **46 of 46**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 11 servers: 0 invariant failures, 0 fatal messages, 176 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 202 | 2026-12-13 06:36:31 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 8 of 10 asked | not enabled |
| 258 | 2026-12-13 06:39:30 | vote count at ledger 257 | 8 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 260 | 2026-12-13 06:39:32 | validator 9 upgraded, votes yes | 9 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 514 | 2026-12-13 06:52:20 | vote count at ledger 513 | 9 of 10 asked | not enabled; 9 of 10 validators voting yes, more than 8 needed |
| 1027 | 2026-12-13 07:18:11 | amendment enabled |  | enabled |
| 1129 | 2026-12-13 07:23:13 | burns done with two servers blocked |  | enabled |
| 1133 | 2026-12-13 07:23:30 | all servers upgraded |  | enabled |
| 1144 | 2026-12-13 07:24:01 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-12-13 06:52:12 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-12-13 07:18:02 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

Servers at each event (the numbers are server numbers):

| Ledger | Event | Build without the amendment | Voting yes | Amendment blocked | Not taking part |
|---|---|---|---|---|---|
| 202 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 258 | vote count at ledger 257 | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 260 | validator 9 upgraded, votes yes | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 514 | vote count at ledger 513 | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 1027 | amendment enabled | 10, 11 |  | 10, 11 | 10, 11 |
| 1129 | burns done with two servers blocked | 10, 11 |  | 10, 11 | 10, 11 |
| 1133 | all servers upgraded | none |  | none | none |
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

Checked at ledger 258.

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

Checked at ledger 514. Majority recorded since 2026-12-13 06:52:11 UTC.

## C. Before the amendment is enabled

### pre-listed-locked: Listed wallet's locked escrow cannot be finished or cancelled yet

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish a locked test escrow | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_PERMISSION | tecNO_PERMISSION | 204 | `6A5D01A1E7A9E149…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 213 | `645039755B8C5724…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 227 | `18B1BDDC30093B69…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 240 | `B641A28551DD0E07…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999949994910 drops (999,949.99491 XRP) | 999949994910 drops (999,949.99491 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 240 | 0 | 0 | ok |

### pre-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 242 | `53962EB15E7688D2…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 244 | `F174BEE192147E99…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 248 | `C81B93874EACBBC8…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 257 | `9BBE5465490AB6C2…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 257 | 0 | 0 | ok |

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
| finish a real main-network escrow | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 520 | `DE2D8B16C873B79A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish a locked test escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| cancel it: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish a real main-network escrow: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| test escrow still in the ledger | true | true | ok |
| real escrow still in the ledger | true | true | ok |
| failed finish: drops destroyed beyond fees in ledger 516 | 0 | 0 | ok |
| failed finish of real escrow: drops destroyed beyond fees in ledger 520 | 0 | 0 | ok |

## E. Validators stopped and started again

### restart-upgraded-before: A validator upgraded before the vote rejoins and votes yes

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 260 matches validator 1 | "031A89738CFECD8200FD2CBE5F0831E6B427526EC5A2CF2D461B3673EA1F1F61" | "031A89738CFECD8200FD2CBE5F0831E6B427526EC5A2CF2D461B3673EA1F1F61" | ok |
| total XRP matches validator 1 | "99999999999989450" | "99999999999989450" | ok |
| amendment enabled, as on validator 1 | false | false | ok |

Validator 9 was back on the network's ledger 5 seconds after it was started (checked at ledger 260).

### restart-upgraded-after: A blocked validator upgraded after activation catches up and validates again

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1131 matches validator 1 | "229F89A008FC27591D0C86BA1958BE8E0800359CCC7D9D1BD190B01C16B570D3" | "229F89A008FC27591D0C86BA1958BE8E0800359CCC7D9D1BD190B01C16B570D3" | ok |
| total XRP matches validator 1 | "99499934999968679" | "99499934999968679" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 10 was back on the network's ledger 5 seconds after it was started (checked at ledger 1131).

### restart-upgraded-after-wiped: A blocked non-validating server upgraded with empty databases catches up

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1133 matches validator 1 | "2AF471EEA8BDF7FBEDC0371E23D7F363DA012C5753196D80201421DF0F977251" | "2AF471EEA8BDF7FBEDC0371E23D7F363DA012C5753196D80201421DF0F977251" | ok |
| total XRP matches validator 1 | "99499934999968669" | "99499934999968669" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 11 was back on the network's ledger 5 seconds after it was started (checked at ledger 1133).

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

430 attempts, each in a different ledger, from ledger 522 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1025. Burned in ledger 1026.

## G. Servers running a build without the amendment

### mixed-before-vote: Builds with and without the amendment agree on every ledger while it is not enabled

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [9,10,11] | [9,10,11] | ok |
| servers that returned ledger 257 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 257, hash `FA6FD5B37EA80C334CA42FA11472A5F678308BCD0E744FC5D28FCAD4E1EA5CCD`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 9, 10, 11. Builds: 3.5.0+escrowburn.1cb8ea4 and 3.5.0 and 3.4.1.

### mixed-old-warned: Servers without the amendment warn their operators once it has a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| the ledger records a majority for the amendment | true | true | ok |
| server 10: still running normally | true | true | ok |
| server 10: not amendment blocked | false | false | ok |
| server 10: warns that an unsupported amendment has a majority | true | true | ok |
| server 10: activation time it announces (majority time plus the waiting period) | 850460831 | 850460831 | ok |
| server 11: still running normally | true | true | ok |
| server 11: not amendment blocked | false | false | ok |
| server 11: warns that an unsupported amendment has a majority | true | true | ok |
| server 11: activation time it announces (majority time plus the waiting period) | 850460831 | 850460831 | ok |

Server 10 at ledger 520 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Dec-13 07:07:11.000000000 UTC)

Server 11 at ledger 520 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Dec-13 07:07:11.000000000 UTC)

### mixed-during-majority: All servers still agree on every ledger while the majority is held

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [10,11] | [10,11] | ok |
| servers that returned ledger 520 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 520, hash `75604D1945D058CAC412F93437BE547BBABDA4CDDA482FBEB8ACB25205C177F1`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 10, 11. Builds: 3.5.0+escrowburn.1cb8ea4 and 3.5.0 and 3.4.1.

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

Server 10: state `connected`; last validated ledger it reports 1027, and 1037 thirty seconds later (the network was at 1037). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

Server 11: state `connected`; last validated ledger it reports 1027, and 1037 thirty seconds later (the network was at 1037). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

### mixed-network-continues: The network keeps validating with 9 of its 10 validators

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| ledgers validated in one minute: at least ten | true | true | ok |
| validators the first server sees proposing, besides itself | 8 | 8 | ok |
| first server's state | true | true | ok |

20 ledgers validated in one minute, up to ledger 1057. The network has 10 validators; amendment blocked among them: validator 10. Quorum: 8.

### mixed-after-burns: The nine upgraded validators agree on the ledger after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [] | [] | ok |
| servers that returned ledger 1128 | 9 | 9 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1128, hash `23B88E69F3B9E552E83033D50FFE48C093664F111BC423168CE608D2109F5D2F`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9. Of these, running the build without the amendment: none. Builds: 3.5.0+escrowburn.1cb8ea4.

### mixed-final: All eleven servers agree on the final ledger

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [] | [] | ok |
| servers that returned ledger 1143 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1143, hash `DD5E1B3F8B71D37C66F7BEB7AF2857A1B5C87729A950C2B86D997624C3EC4D91`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: none. Builds: 3.5.0+escrowburn.1cb8ea4.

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
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 1059 | `CAE20EE6A7CA5600…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1061 | `31E4A384F937B992…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1063 | `FBC1AC085E185848…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1059 | 7000000000 drops (7,000 XRP) | 7000000000 drops (7,000 XRP) | ok |
| owner's balance unchanged | 200991999 drops (200.991999 XRP) | 200991999 drops (200.991999 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| finish the same escrow again: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |
| cancel it after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-expired_post: Escrow past its cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1065 | `62562598E14C6AC0…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1067 | `B9656D6031FB6F11…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1067 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1069 | `037C78FA2082F9CB…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1071 | `2AAF1211EA9530E5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1071 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| owner's balance unchanged | 3199866800 drops (3,199.8668 XRP) | 3199866800 drops (3,199.8668 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-to_bob_post: Escrow paying another account that requires deposit authorization: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1072 | `FF402B323C735F92…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1073 | `83AA2C2F7FDDB7C6…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1073 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1003999994940 drops (1,003,999.99494 XRP) | 1003999994940 drops (1,003,999.99494 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1074 | `920829296F958861…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1074 | 5000000000 drops (5,000 XRP) | 5000000000 drops (5,000 XRP) | ok |
| owner's balance unchanged | 199809000 drops (199.809 XRP) | 199809000 drops (199.809 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | null | null | ok |
| destination account still does not exist | null | null | ok |

### post-cancellable_later_post: Escrow with a future cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1075 | `871B1A21D3A68D5E…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1076 | `0C4C14E039348A7C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1076 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 1077 | `7384CFEF47DBE7F4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1077 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 1078 | `BD05A5B916B8FFCB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1078 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1079 | `7F20A870AD7B6994…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1083 | `1256F7FBAE66F875…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tecNO_PERMISSION | tecNO_PERMISSION | 1084 | `457B43A49548FDE7…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tesSUCCESS | tesSUCCESS | 1096 | `5D8BC0E3C2190FFD…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 1096 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1097 | `02B83DF92BF615EA…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 1111 | `C77C49578EB4EB5A…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999749989720 drops (999,749.98972 XRP) | 999749989720 drops (999,749.98972 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 1111 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1112 | `22496D5771672161…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1113 | `F592FF41161AA9E1…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31), with fulfilment | tesSUCCESS | tesSUCCESS | 1114 | `D022CC054D63D5FB…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 1114 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1115 | `1852656712DD2A22…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tesSUCCESS | tesSUCCESS | 1124 | `6C7D719F5EB9670C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 418050424 drops (418.050424 XRP) | 418050424 drops (418.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 1124 | 0 | 0 | ok |

## I. Burns inside Batch transactions

### batch-two-burns: Two burns in one all-or-nothing Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1125 | `8440CBFABA689CF4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1125 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| first escrow removed | false | false | ok |
| second escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |
| bob, the second escrow's destination, received nothing | 1003999989880 drops (1,003,999.98988 XRP) | 1003999989880 drops (1,003,999.98988 XRP) | ok |

### batch-burn-and-payment: A burn and an ordinary payment in one Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1126 | `375197635B38635F…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1126 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000246999960 drops (1,000,246.99996 XRP) | 1000246999960 drops (1,000,246.99996 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1127 | `9C5E8557CA5220E5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1127 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1128 | `C2EB4BC8CBC3341D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1128 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## J. Burning every real escrow copy, and the audit

### burnall-all-real: Every remaining copy of a real escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1135 to 1143 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,499,934,999.968659 XRP. Supply after: 68,899,934,999.967619 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1143) | 68899934999967619 drops (68,899,934,999.967619 XRP) | 68899934999967619 drops (68,899,934,999.967619 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 11 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1143, hash `DD5E1B3F8B71D37C66F7BEB7AF2857A1B5C87729A950C2B86D997624C3EC4D91`. Supply at start: 100,000,000,000 XRP. Supply now: 68,899,934,999.967619 XRP. Removed in total: 31,100,065,000.032381 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.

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
| 10 | 0 | 0 | 95 | `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Dec-13 07:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (11); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `NetworkOPs:ERR JUMP last closed ledger to <id>` (15); `LedgerHistory:ERR MISMATCH: seq=1059 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1065 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1067 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1071 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1073 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1074 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1077 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1078 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1079 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1082 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1125 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1126 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1128 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 5 built and 5 valid transactions.` (1) |
| 11 | 0 | 0 | 81 | `LedgerMaster:ERR Check for upgrade: A majority of trusted validators are running a newer version.` (1); `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Dec-13 07:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (11); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `LedgerHistory:ERR MISMATCH: seq=1059 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1065 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1067 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1071 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1073 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1074 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1077 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1078 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1079 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1082 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1125 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1126 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1128 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 5 built and 5 valid transactions.` (1) |

What the servers wrote about unsupported amendments or being blocked (first lines of each kind):

Server 10:

```
2026-Dec-13 06:52:15.871725361 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Dec-13 06:52:15.876744879 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Dec-13 07:07:11.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Dec-13 07:18:04.604088979 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Dec-13 07:18:04.604116379 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```

Server 11:

```
2026-Dec-13 06:52:15.889704006 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Dec-13 06:52:15.890923990 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Dec-13 07:07:11.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Dec-13 07:18:04.481993195 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Dec-13 07:18:04.482071271 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```

