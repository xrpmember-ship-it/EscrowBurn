# EscrowBurn test report, appendix: mixed-version network with the released server 3.4.1

Generated from `private-network/results-mixed-release-commit-dd183c5.json` by `private-network/results-to-markdown.js`. Run of 2026-11-20, 08:39 to 09:28 UTC, at commit `dd183c5`. Ten validators and one server that does not validate; majority period 15 minutes; the starting ledger has the main network's amendments enabled.

Three builds took part. Validators 1 to 8 ran the stock build of commit `dd183c5` (reports `0.0.0-dev+dd183c5`). Validators 9 and 10 started on the **released server 3.4.1**, built from its tagged source (reports `3.4.1`). Server 11, which does not validate, started on the build of the upstream base commit `4d9c957` (reports `0.0.0-base+4d9c957`). Validator 9 was upgraded before the majority, validator 10 after activation with its databases, and server 11 last, with empty databases. Section 7.4 of the test report explains the results.

The 175 error lines are all in the logs of servers 10 and 11 from the time they ran a build without the amendment: that build's messages about an amendment it does not support, and its reports that the ledgers it built differ from the network's in exactly the ledgers where the amendment changes a result. The run's own log is `private-network/logs-new-tests/mixed-release-run.log`.

Cases passed: **46 of 46**.

Amendments enabled when the network started: 98, the same as on main-network ledger 108440052.

Server logs of all 11 servers: 0 invariant failures, 0 fatal messages, 175 errors.

## A. Timeline of the run

| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |
|---|---|---|---|---|
| 203 | 2026-11-20 08:40:32 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 8 of 10 asked | not enabled |
| 259 | 2026-11-20 08:43:30 | vote count at ledger 257 | 8 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 261 | 2026-11-20 08:43:32 | validator 9 upgraded, votes yes | 9 of 10 asked | not enabled; 8 of 10 validators voting yes, more than 8 needed |
| 514 | 2026-11-20 08:56:13 | vote count at ledger 513 | 9 of 10 asked | not enabled; 9 of 10 validators voting yes, more than 8 needed |
| 1027 | 2026-11-20 09:22:03 | amendment enabled |  | enabled |
| 1124 | 2026-11-20 09:27:00 | burns done with two servers blocked |  | enabled |
| 1133 | 2026-11-20 09:27:23 | all servers upgraded |  | enabled |
| 1145 | 2026-11-20 09:28:02 | end |  | enabled |

Amendment pseudo-transactions recorded in the ledger:

| Ledger | Time (UTC) | What | Transaction |
|---|---|---|---|
| 513 | 2026-11-20 08:56:12 | got majority | `5EBBF14308E84A390E669C62C645B806390A45FA9D67B77627DDA89631672343` |
| 1025 | 2026-11-20 09:22:01 | enabled | `7BD475EDAC9ABAA0CD01927C10601E1447D22BA8631FBA0EBE5A044E92370E42` |

Servers at each event (the numbers are server numbers):

| Ledger | Event | Build without the amendment | Voting yes | Amendment blocked | Not taking part |
|---|---|---|---|---|---|
| 203 | validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 259 | vote count at ledger 257 | 9, 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8 | none | none |
| 261 | validator 9 upgraded, votes yes | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 514 | vote count at ledger 513 | 10, 11 | 1, 2, 3, 4, 5, 6, 7, 8, 9 | none | none |
| 1027 | amendment enabled | 10, 11 |  | 10, 11 | 10, 11 |
| 1124 | burns done with two servers blocked | 10, 11 |  | 10, 11 | 10, 11 |
| 1133 | all servers upgraded | none |  | none | none |
| 1145 | end | none |  | none | none |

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

Checked at ledger 259.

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

Checked at ledger 514. Majority recorded since 2026-11-20 08:56:11 UTC.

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
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9006) | tesSUCCESS | tesSUCCESS | 213 | `2454A50061C9EA10…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| bob received it | 1004000000000 drops (1,004,000 XRP) | 1004000000000 drops (1,004,000 XRP) | ok |
| finish: drops destroyed beyond fees in ledger 213 | 0 | 0 | ok |

### pre-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 214 | `2344BDB66E6A0726…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 9) | tecNO_PERMISSION | tecNO_PERMISSION | 215 | `542280A37B0F6D41…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 227 | `15DE030D02D46478…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 10) | tesSUCCESS | tesSUCCESS | 240 | `136996540D93CA95…` |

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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 241 | `F73F068D4FDF0114…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 11) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 242 | `7F947E5489104145…` |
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
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 244 | `55E0A7230782AC22…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 12) | tesSUCCESS | tesSUCCESS | 253 | `E640262511D8AAC5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 338050424 drops (338.050424 XRP) | 338050424 drops (338.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 253 | 0 | 0 | ok |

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
| hash of ledger 261 matches validator 1 | "34AF87EAA791FF0DB7EC12E7D1BE125A9864F490F977749F8267BAEE3D199432" | "34AF87EAA791FF0DB7EC12E7D1BE125A9864F490F977749F8267BAEE3D199432" | ok |
| total XRP matches validator 1 | "99999999999989440" | "99999999999989440" | ok |
| amendment enabled, as on validator 1 | false | false | ok |

Validator 9 was back on the network's ledger 5 seconds after it was started (checked at ledger 261).

### restart-upgraded-after: A blocked validator upgraded after activation catches up and validates again

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1129 matches validator 1 | "7E6B8F0D7362D4435A8CB30FA60ECBD967BC4E2C0E560DB00B045C1A643A5295" | "7E6B8F0D7362D4435A8CB30FA60ECBD967BC4E2C0E560DB00B045C1A643A5295" | ok |
| total XRP matches validator 1 | "99499934999968239" | "99499934999968239" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 10 was back on the network's ledger 10 seconds after it was started (checked at ledger 1129).

### restart-upgraded-after-wiped: A blocked non-validating server upgraded with empty databases catches up

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| server state is full, validating or proposing | true | true | ok |
| hash of ledger 1133 matches validator 1 | "28D701E74A49BB96A3F818C3ADFE9CC6C81FE7581EF57C1A5B667F2F9FC472ED" | "28D701E74A49BB96A3F818C3ADFE9CC6C81FE7581EF57C1A5B667F2F9FC472ED" | ok |
| total XRP matches validator 1 | "99499934999968209" | "99499934999968209" | ok |
| amendment enabled, as on validator 1 | true | true | ok |

Validator 11 was back on the network's ledger 10 seconds after it was started (checked at ledger 1133).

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

476 attempts, each in a different ledger, from ledger 523 on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger 1025. Last refused attempt: ledger 1024. Burned in ledger 1026.

## G. Servers running a build without the amendment

### mixed-before-vote: Builds with and without the amendment agree on every ledger while it is not enabled

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [9,10,11] | [9,10,11] | ok |
| servers that returned ledger 253 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 253, hash `02E054B27FDF5C1CFF0CAFC39C6C80F1CBF45F41316AD57E9E3A3A063F15064F`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 9, 10, 11. Builds: 0.0.0-dev+dd183c5 and 3.4.1 and 0.0.0-base+4d9c957.

### mixed-old-warned: Servers without the amendment warn their operators once it has a majority

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| the ledger records a majority for the amendment | true | true | ok |
| server 10: still running normally | true | true | ok |
| server 10: not amendment blocked | false | false | ok |
| server 10: warns that an unsupported amendment has a majority | true | true | ok |
| server 10: activation time it announces (majority time plus the waiting period) | 848481071 | 848481071 | ok |
| server 11: still running normally | true | true | ok |
| server 11: not amendment blocked | false | false | ok |
| server 11: warns that an unsupported amendment has a majority | true | true | ok |
| server 11: activation time it announces (majority time plus the waiting period) | 848481071 | 848481071 | ok |

Server 10 at ledger 520 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Nov-20 09:11:11.000000000 UTC)

Server 11 at ledger 520 warned: 1001: One or more unsupported amendments have reached majority. Upgrade to the latest version before they are activated to avoid being amendment blocked. (expected 2026-Nov-20 09:11:11.000000000 UTC)

### mixed-during-majority: All servers still agree on every ledger while the majority is held

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [10,11] | [10,11] | ok |
| servers that returned ledger 520 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 520, hash `B957BA25C4A25AFC328227DA18C3BCC1C56874E81B85ACD92CB96A462769D0A2`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: 10, 11. Builds: 0.0.0-dev+dd183c5 and 3.4.1 and 0.0.0-base+4d9c957.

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

Server 10: state `connected`; last validated ledger it reports 1028, and 1038 thirty seconds later (the network was at 1038). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

Server 11: state `connected`; last validated ledger it reports 1028, and 1038 thirty seconds later (the network was at 1038). Warnings: 1002: This server is amendment blocked, and must be updated to be able to stay in sync with the network.

### mixed-network-continues: The network keeps validating with 9 of its 10 validators

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| ledgers validated in one minute: at least ten | true | true | ok |
| validators the first server sees proposing, besides itself | 8 | 8 | ok |
| first server's state | true | true | ok |

20 ledgers validated in one minute, up to ledger 1058. The network has 10 validators; amendment blocked among them: validator 10. Quorum: 8.

### mixed-after-burns: The nine upgraded validators agree on the ledger after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [] | [] | ok |
| servers that returned ledger 1124 | 9 | 9 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1124, hash `84B661C3E995FFEA995DC6F8007E5B2A6D79DA1E3C6108FE1E5D2838636D3EDE`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9. Of these, running the build without the amendment: none. Builds: 0.0.0-dev+dd183c5.

### mixed-final: All eleven servers agree on the final ledger

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| servers asked that run the build without the amendment | [] | [] | ok |
| servers that returned ledger 1145 | 11 | 11 | ok |
| different ledger hashes among them | 1 | 1 | ok |
| different state hashes among them | 1 | 1 | ok |
| different XRP totals among them | 1 | 1 | ok |

Ledger 1145, hash `E644DB6E2351012E399598F757881BC198B9AA0E2D1A90F8B0477125F714309E`. Servers asked: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11. Of these, running the build without the amendment: none. Builds: 0.0.0-dev+dd183c5.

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
| finish | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tesSUCCESS | tesSUCCESS | 1060 | `B8D0C252C8C4638B…` |
| finish the same escrow again | EscrowFinish (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1062 | `A225A0B5218F26F9…` |
| cancel it after the burn | EscrowCancel (owner `rsjFB8mP…`, sequence 9010) | tecNO_TARGET | tecNO_TARGET | 1064 | `2AB877EB76D010A5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1060 | 7000000000 drops (7,000 XRP) | 7000000000 drops (7,000 XRP) | ok |
| owner's balance unchanged | 200991999 drops (200.991999 XRP) | 200991999 drops (200.991999 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| finish the same escrow again: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |
| cancel it after the burn: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-expired_post: Escrow past its cancel time: cancel is refused, finish burns it

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `rfWPPQBY…`, sequence 9003) | tecNO_PERMISSION | tecNO_PERMISSION | 1065 | `FFB8B6056D509B8B…` |
| finish | EscrowFinish (owner `rfWPPQBY…`, sequence 9003) | tesSUCCESS | tesSUCCESS | 1066 | `B9656D6031FB6F11…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1066 | 2000000000 drops (2,000 XRP) | 2000000000 drops (2,000 XRP) | ok |
| owner's balance unchanged | 2199859256 drops (2,199.859256 XRP) | 2199859256 drops (2,199.859256 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-condition_post: Conditional escrow: still needs its fulfilment, then burns

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish without the fulfilment | EscrowFinish (owner `rh2EsAe2…`, sequence 9005) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1067 | `CB4744CF178854A3…` |
| finish | EscrowFinish (owner `rh2EsAe2…`, sequence 9005), with fulfilment | tesSUCCESS | tesSUCCESS | 1068 | `7CF9C55EF9AA37BC…` |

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
| bob turns on Deposit Authorization | AccountSet | tesSUCCESS | tesSUCCESS | 1069 | `A5142A0365C5A7AE…` |
| finish | EscrowFinish (owner `rhEwsCWD…`, sequence 9007) | tesSUCCESS | tesSUCCESS | 1070 | `0EA417C36405745D…` |

| Check | Expected | Actual | |
|---|---|---|---|
| bob turns on Deposit Authorization: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1070 | 4000000000 drops (4,000 XRP) | 4000000000 drops (4,000 XRP) | ok |
| owner's balance unchanged | 201856502 drops (201.856502 XRP) | 201856502 drops (201.856502 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| destination's balance unchanged | 1003999994940 drops (1,003,999.99494 XRP) | 1003999994940 drops (1,003,999.99494 XRP) | ok |
| escrow no longer listed under the destination | false | false | ok |

### post-to_nobody_post: Escrow paying an account that does not exist: burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rncKvRcd…`, sequence 9008) | tesSUCCESS | tesSUCCESS | 1071 | `0E76DE83AB7C6DCA…` |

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
| cancel | EscrowCancel (owner `rp6aTJmW…`, sequence 9009) | tecNO_PERMISSION | tecNO_PERMISSION | 1072 | `110B09E8AD814CF7…` |
| finish | EscrowFinish (owner `rp6aTJmW…`, sequence 9009) | tesSUCCESS | tesSUCCESS | 1073 | `BA7367BF34828CBE…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1073 | 6000000000 drops (6,000 XRP) | 6000000000 drops (6,000 XRP) | ok |
| owner's balance unchanged | 199954894 drops (199.954894 XRP) | 199954894 drops (199.954894 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-one_drop_post: Smallest possible escrow (one drop) is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rDqGA2Gf…`, sequence 9011) | tesSUCCESS | tesSUCCESS | 1074 | `9F7FF25A6C59B9B0…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1074 | 1 | 1 | ok |
| owner's balance unchanged | 199987439 drops (199.987439 XRP) | 199987439 drops (199.987439 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-unlocked_post: Escrow that had already unlocked before the amendment is burned too

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rGKHDyj4…`, sequence 9012) | tesSUCCESS | tesSUCCESS | 1075 | `97D6CFBFE29535FE…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1075 | 8000000000 drops (8,000 XRP) | 8000000000 drops (8,000 XRP) | ok |
| owner's balance unchanged | 203080304 drops (203.080304 XRP) | 203080304 drops (203.080304 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |

### post-double_finish_post: An escrow can only be burned once

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tesSUCCESS | tesSUCCESS | 1076 | `5E9681562AE44ED7…` |
| second finish | EscrowFinish (owner `rHGfmgv5…`, sequence 9013) | tecNO_TARGET | tecNO_TARGET | 1077 | `C3B999ED62DDA887…` |

| Check | Expected | Actual | |
|---|---|---|---|
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1076 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| owner's balance unchanged | 200874844 drops (200.874844 XRP) | 200874844 drops (200.874844 XRP) | ok |
| owner's object count fell by one | 0 | 0 | ok |
| escrow removed from the ledger | false | false | ok |
| second finish: result | "tecNO_TARGET" | "tecNO_TARGET" | ok |

### post-real-first: A copy of a real main-network escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| cancel | EscrowCancel (owner `r9UUEXn3…`, sequence 38) | tecNO_PERMISSION | tecNO_PERMISSION | 1078 | `82B5961D8A798982…` |
| finish | EscrowFinish (owner `r9UUEXn3…`, sequence 38) | tesSUCCESS | tesSUCCESS | 1079 | `3BABDF6874147B61…` |

| Check | Expected | Actual | |
|---|---|---|---|
| cancel: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: drops destroyed beyond fees in ledger 1079 | 500000000000000 drops (500,000,000 XRP) | 500000000000000 drops (500,000,000 XRP) | ok |
| owner's balance unchanged | 500000219727555 drops (500,000,219.727555 XRP) | 500000219727555 drops (500,000,219.727555 XRP) | ok |

### post-ordinary-finish: Ordinary escrow: locked until its time, then delivered

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1080 | `F4FA65C9E608345F…` |
| finish while locked | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tecNO_PERMISSION | tecNO_PERMISSION | 1081 | `CBB3B1184D7B46D6…` |
| finish after its time | EscrowFinish (owner `rDtjeuUa…`, sequence 29) | tesSUCCESS | tesSUCCESS | 1092 | `27505EBECC54A9A1…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish while locked: result | "tecNO_PERMISSION" | "tecNO_PERMISSION" | ok |
| finish after its time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000169999960 drops (1,000,169.99996 XRP) | 1000169999960 drops (1,000,169.99996 XRP) | ok |
| ordinary finish: drops destroyed beyond fees in ledger 1092 | 0 | 0 | ok |

### post-ordinary-cancel: Ordinary escrow: returned to its owner on cancel

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1093 | `7E127FDCA755AA8C…` |
| cancel after its cancel time | EscrowCancel (owner `rDtjeuUa…`, sequence 30) | tesSUCCESS | tesSUCCESS | 1105 | `39DE46D7299852A4…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| cancel after its cancel time: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| owner got the escrow back | 999749989720 drops (999,749.98972 XRP) | 999749989720 drops (999,749.98972 XRP) | ok |
| ordinary cancel: drops destroyed beyond fees in ledger 1105 | 0 | 0 | ok |

### post-ordinary-condition: Ordinary conditional escrow: delivered with the fulfilment

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1106 | `4F7C5ABBA0CDD9E9…` |
| finish without the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31) | tecCRYPTOCONDITION_ERROR | tecCRYPTOCONDITION_ERROR | 1107 | `AC2CC3A9384394EE…` |
| finish with the fulfilment | EscrowFinish (owner `rDtjeuUa…`, sequence 31), with fulfilment | tesSUCCESS | tesSUCCESS | 1108 | `417F71F2EA972D8E…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish without the fulfilment: result | "tecCRYPTOCONDITION_ERROR" | "tecCRYPTOCONDITION_ERROR" | ok |
| finish with the fulfilment: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| destination received the escrow | 1000239999960 drops (1,000,239.99996 XRP) | 1000239999960 drops (1,000,239.99996 XRP) | ok |
| conditional finish: drops destroyed beyond fees in ledger 1108 | 0 | 0 | ok |

### post-pays-listed: Ordinary escrow that pays a listed wallet: delivered, not burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| create | EscrowCreate | tesSUCCESS | tesSUCCESS | 1109 | `93537DAEBEB75358…` |
| finish | EscrowFinish (owner `rDtjeuUa…`, sequence 32) | tesSUCCESS | tesSUCCESS | 1118 | `C0B4D6F9A979263B…` |

| Check | Expected | Actual | |
|---|---|---|---|
| create: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| finish: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| listed wallet received the escrow | 418050424 drops (418.050424 XRP) | 418050424 drops (418.050424 XRP) | ok |
| finish to a listed wallet: drops destroyed beyond fees in ledger 1118 | 0 | 0 | ok |

## I. Burns inside Batch transactions

### batch-two-burns: Two burns in one all-or-nothing Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9101; EscrowFinish of sequence 9102) | tesSUCCESS | tesSUCCESS | 1120 | `F3C7B4AF4D8966D5…` |

| Check | Expected | Actual | |
|---|---|---|---|
| amendment is enabled | true | true | ok |
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1120 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| first escrow removed | false | false | ok |
| second escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |
| bob, the second escrow's destination, received nothing | 1003999989880 drops (1,003,999.98988 XRP) | 1003999989880 drops (1,003,999.98988 XRP) | ok |

### batch-burn-and-payment: A burn and an ordinary payment in one Batch

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9103; Payment) | tesSUCCESS | tesSUCCESS | 1122 | `B1940FFFEE87809C…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["Payment","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1122 | 3000000000 drops (3,000 XRP) | 3000000000 drops (3,000 XRP) | ok |
| carol received the payment | 1000246999960 drops (1,000,246.99996 XRP) | 1000246999960 drops (1,000,246.99996 XRP) | ok |
| escrow removed | false | false | ok |

### batch-all-or-nothing-fails: An all-or-nothing Batch with one failing part burns nothing

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (all or nothing: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999) | tesSUCCESS | tesSUCCESS | 1123 | `84579794B28FE440…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [] | [] | ok |
| batch: drops destroyed beyond fees in ledger 1123 | 0 | 0 | ok |
| escrow still in the ledger | true | true | ok |

### batch-independent: An independent Batch burns what it can

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| batch | Batch (independent: EscrowFinish of sequence 9104; EscrowFinish of sequence 9999; EscrowFinish of sequence 9105) | tesSUCCESS | tesSUCCESS | 1124 | `98594395854C6EA6…` |

| Check | Expected | Actual | |
|---|---|---|---|
| batch: result | "tesSUCCESS" | "tesSUCCESS" | ok |
| batch: inner transactions recorded in the ledger | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | [["EscrowFinish","tesSUCCESS"],["EscrowFinish","tecNO_TARGET"],["EscrowFinish","tesSUCCESS"]] | ok |
| batch: drops destroyed beyond fees in ledger 1124 | 9000000000 drops (9,000 XRP) | 9000000000 drops (9,000 XRP) | ok |
| first escrow removed | false | false | ok |
| third escrow removed | false | false | ok |
| owner's balance unchanged | 207224319 drops (207.224319 XRP) | 207224319 drops (207.224319 XRP) | ok |

## J. Burning every real escrow copy, and the audit

### burnall-all-real: Every remaining copy of a real escrow is burned

Result: **pass**

| Step | Transaction | Expected | Actual | Ledger | Hash |
|---|---|---|---|---|---|
| finish 98 escrows | EscrowFinish | all tesSUCCESS | {"tesSUCCESS":98} | 1135 to 1145 | (many) |

| Check | Expected | Actual | |
|---|---|---|---|
| escrows finished | {"tesSUCCESS":98} | {"tesSUCCESS":98} | ok |
| drops destroyed beyond fees | 30600000000000000 drops (30,600,000,000 XRP) | 30600000000000000 drops (30,600,000,000 XRP) | ok |
| real escrows left | 0 | 0 | ok |

Supply before: 99,499,934,999.968209 XRP. Supply after: 68,899,934,999.967149 XRP.

### burnall-audit: Whole-ledger audit after the burns

Result: **pass**

| Check | Expected | Actual | |
|---|---|---|---|
| supply equals every balance plus every escrow (ledger 1145) | 68899934999967149 drops (68,899,934,999.967149 XRP) | 68899934999967149 drops (68,899,934,999.967149 XRP) | ok |
| escrows still owned by listed wallets | 0 | 0 | ok |
| all 11 validators agree on that ledger | 1 | 1 | ok |

Audit ledger 1145, hash `E644DB6E2351012E399598F757881BC198B9AA0E2D1A90F8B0477125F714309E`. Supply at start: 100,000,000,000 XRP. Supply now: 68,899,934,999.967149 XRP. Removed in total: 31,100,065,000.032851 XRP (burned escrows plus all transaction fees). Escrows left in the ledger: 0.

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
| 10 | 0 | 0 | 81 | `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 09:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `NetworkOPs:ERR JUMP last closed ledger to <id>` (1); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (8); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `LedgerHistory:ERR MISMATCH: seq=1060 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1065 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (4); `LedgerHistory:ERR MISMATCH: seq=1066 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1068 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1070 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1071 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1073 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1074 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1075 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1079 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1120 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1122 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1124 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 5 built and 5 valid transactions.` (1) |
| 11 | 0 | 0 | 94 | `LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 09:` (3); `Amendments:ERR Unsupported amendment <id> activated.` (1); `LedgerConsensus:ERR 7BD475ED... Unsupported amendment <id> activated: server blocked.` (1); `LedgerHistory:ERR MISMATCH: seq=1026 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with same consensus transaction set: <id>` (15); `LedgerHistory:ERR MISMATCH with 2 built and 2 valid transactions.` (8); `LedgerHistory:ERR built` (15); `LedgerHistory:ERR valid` (15); `NetworkOPs:ERR JUMP last closed ledger to <id>` (14); `LedgerHistory:ERR MISMATCH: seq=1060 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1065 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 1 valid transactions.` (4); `LedgerHistory:ERR MISMATCH: seq=1066 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1068 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1070 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1071 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1073 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1074 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1075 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1076 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1079 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH: seq=1120 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 2 built and 4 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1122 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 1 built and 3 valid transactions.` (1); `LedgerHistory:ERR MISMATCH: seq=1124 built:<id> then:<id>` (1); `LedgerHistory:ERR MISMATCH with 5 built and 5 valid transactions.` (1) |

What the servers wrote about unsupported amendments or being blocked (first lines of each kind):

Server 10:

```
2026-Nov-20 08:56:14.425347631 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Nov-20 08:56:14.426206420 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 09:11:11.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Nov-20 09:22:01.078167588 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Nov-20 09:22:01.078186856 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```

Server 11:

```
2026-Nov-20 08:56:13.922653314 UTC LedgerConsensus:WRN 5EBBF143... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 received a majority.
2026-Nov-20 08:56:14.205571715 UTC LedgerMaster:ERR One or more unsupported amendments reached majority. Upgrade before 2026-Nov-20 09:11:11.000000000 UTC to prevent your server from becoming amendment blocked.
2026-Nov-20 09:22:00.483107200 UTC Amendments:ERR Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated.
2026-Nov-20 09:22:00.483211865 UTC LedgerConsensus:ERR 7BD475ED... Unsupported amendment 9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90 activated: server blocked.
```
