# Amendment XLS: EscrowBurn (Burn Ripple's Escrowed XRP)

<pre>
  title: Burn Ripple's Escrowed XRP
  description: Destroys, rather than releases, the XRP in escrows owned by the 20 accounts Ripple declares as its escrow wallets.
  implementation: https://github.com/xrpmember-ship-it/EscrowBurn/tree/feat/escrow-burn-3.5.0
  author: XRP-Member (@xrpmember-ship-it)
  category: Amendment
  status: Proposal
  created: 2026-11-19
</pre>

> All ledger figures in this document were read from the main network at validated ledger **108702369** (2026-12-01 22:10:21 UTC), after the escrow release of that day, unless a different ledger is named. They change on the first of every month, when the next escrows unlock. The private-network tests of section 9 started from a copy made before that release, at ledger 108414176 (2026-11-18), when the listed accounts owned 99 escrows holding 31,100,000,000 XRP.

## Index

1. [Abstract](#1-abstract)
2. [Motivation](#2-motivation)
3. [Introduction](#3-introduction)
4. [Specification](#4-specification)
5. [Rationale](#5-rationale)
6. [Backwards Compatibility](#6-backwards-compatibility)
7. [Test Plan](#7-test-plan)
8. [Reference Implementation](#8-reference-implementation)
9. [Security Considerations](#9-security-considerations)
10. [Open Questions](#10-open-questions)
- [Appendix A: FAQ](#appendix-a-faq)
- [Appendix B: The affected escrows](#appendix-b-the-affected-escrows)
- [Appendix C: Evidence for the account list](#appendix-c-evidence-for-the-account-list)

## 1. Abstract

This proposal adds one amendment, `EscrowBurn`. Once validators enable it, an XRP escrow owned by any of 20 fixed accounts is a _burn target_. The 20 accounts are the ones Ripple publishes as "Ripple Escrow Wallet #01" to "#20".

An `EscrowFinish` on a burn target destroys the escrowed XRP instead of delivering it, and the ledger's total XRP falls by that amount. The escrow's time locks and the state of its destination are ignored, so anyone can finish a burn target as soon as the amendment is enabled. An `EscrowCancel` on a burn target is refused. Every other escrow, and every escrow before the amendment is enabled, behaves exactly as it does today.

The amendment adds no transaction types, ledger entry types, fields, flags or result codes. Today it would apply to 97 escrows holding 30,800,000,000 XRP, which is 30.8% of all XRP in existence.

## 2. Motivation

In December 2017 Ripple placed 55 billion XRP into escrows that unlock at one billion XRP per month, and said that XRP it does not use in a month would go into new escrows at the end of the queue ([Ripple, 2017-12-08](https://ripple.com/insights/ripple-escrows-55-billion-xrp-for-supply-predictability/)). Nine years later, 30.8 billion XRP is still held this way. The current schedule runs to July 2029, and it lengthens every time unlocked XRP is locked again.

The protocol treats these escrows like any others. When one unlocks, the XRP returns to its owner, who alone decides whether to sell it, spend it or lock it again. This is the largest block of XRP outside circulation, and the network has no say in whether or when it enters circulation.

Supporters of a burn make three points:

- **Finality.** While the XRP exists, its release remains possible. Destroying it settles the question for good, and anyone can verify the result from the ledger's total XRP figure.
- **Only the network can do it.** These escrows have no cancel time. Their owner cannot destroy the XRP inside them before each one unlocks; only a rule change can.
- **The question has never been put in a form validators can vote on.** The possibility has been discussed for years. In December 2020 David Schwartz, then Ripple's CTO, said publicly that validators could adopt such an amendment and that Ripple could not prevent it ([Cointelegraph, 2020-12-04](https://cointelegraph.com/news/ripple-cto-says-community-could-force-the-company-to-burn-48-billion-xrp)). He was describing what the governance rules allow, not endorsing it. A search of this repository's discussions on 2026-11-19 found no earlier amendment specification for it.

This document supplies that specification, with a working implementation and test results, so the idea can be accepted or rejected on what it would actually do.

This proposal makes no claim about the effect on the price of XRP.

Whether the network *should* destroy assets held by a named party is a governance question, not an engineering one. It is the main objection to this proposal, and section 5.9 addresses it directly.

## 3. Introduction

### 3.1. Terminology

- **Listed account**: one of the 20 accounts in section 4.1.
- **Burn target**: an `Escrow` ledger entry whose `Amount` is XRP and whose `Account` (its owner) is a listed account.
- **Burn**: an `EscrowFinish` that removes a burn target while the amendment is enabled. The escrowed XRP is destroyed in the same way a transaction fee is destroyed.

### 3.2. Summary

- **Serialized types**: none added.
- **Ledger entries**: none added. The existing `Escrow` entry gains one rule about how it may be deleted.
- **Transactions**: none added. `EscrowFinish` and `EscrowCancel` change behaviour for burn targets only.
- **Invariants**: the XRP supply check (`XRPNotCreated`) is extended to allow, and to require, the destruction.
- **API**: no changes.

## 4. Specification

All rules in this section apply only while the `EscrowBurn` amendment is enabled. While it is not enabled, nothing in the protocol changes.

### 4.1. Burn targets

An `Escrow` ledger entry is a burn target if both are true:

1. its `Amount` is XRP, and
2. its `Account` field is one of the following 20 accounts.

| # | Account |
|---|---|
| 01 | `r9NpyVfLfUG8hatuCCHKzosyDtKnBdsEN3` |
| 02 | `r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp` |
| 03 | `rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn` |
| 04 | `rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK` |
| 05 | `rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op` |
| 06 | `rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5` |
| 07 | `rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o` |
| 08 | `rNASJdZjY9dToHnNURi3HAUku3duPwbtD1` |
| 09 | `rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T` |
| 10 | `rfWPPQBYqYmoFMdVnjzXCagJbz5uajSBXL` |
| 11 | `rh2EsAe2xVE71ZBjx7oEL2zpD4zmSs3sY9` |
| 12 | `rhEwsCWDCVxDiKxGJAKM6VuXC8EFtJP5gQ` |
| 13 | `rncKvRcdDq9hVJpdLdTcKoxsS3NSkXsvfM` |
| 14 | `rp6aTJmW3nq1aKt3Jmuz4DPRxksT5PBjpH` |
| 15 | `rsjFB8mPWqiZgPUaVh8XYqdfa59PE2d5LG` |
| 16 | `rw2hzLZgiQ9q62KCuaTWuFHWfiX7JWg3wY` |
| 17 | `rDqGA2GfveHypDguQ1KXrJzYymFZmKxEsF` |
| 18 | `rGKHDyj4L6pc7DzRB6LWCR4YfZfzXj2Bdh` |
| 19 | `rHGfmgv54kpc3QCZGRXEQKUhLPndbasbQr` |
| 20 | `rMhkqz3DeU7GUUJKGZofusbrTwZe6bDyb1` |

The numbering follows Ripple's own file (Appendix C). Further rules:

- The list is part of the amendment. It cannot be changed without a new amendment.
- Only the owner is tested. An escrow that *pays* a listed account, but is owned by another account, is not a burn target.
- A token escrow (an `Amount` that is not XRP) is never a burn target, whoever owns it.
- An implementation MUST stop, and MUST NOT decide whether any escrow is a burn target, if any of the 20 addresses fails to decode or appears twice. A server that silently dropped an entry would disagree with the network on transaction results. The reference implementation makes this check when the list is first used (section 9).

### 4.2. Ledger Entry: `Escrow`

The entry's identifier, flags, ownership and reserve are unchanged.

#### 4.2.1. Fields

No field is added, removed or changed. Whether an entry is a burn target is decided from two fields it already has, `Account` and `Amount` (section 4.1), each time a transaction touches it. Nothing is written to the entry to mark it.

#### 4.2.2. Deletion

A burn target can be deleted only by `EscrowFinish`. `EscrowCancel` cannot delete it (section 4.4).

#### 4.2.3. Invariants

- A burn target MUST NOT be deleted by any transaction other than an `EscrowFinish` that succeeds (`tesSUCCESS`).
- When an `EscrowFinish` deletes a burn target, the ledger's total XRP MUST fall by the escrow's `Amount` in addition to the transaction fee (section 4.5).

#### 4.2.4. Example JSON

The entry that the transaction in section 4.3.5 names, as it stood on the main network at ledger 108414176 and still stands at ledger 108702369. It is a burn target because its `Amount` is XRP and its `Account` is listed wallet #04:

```json
{
  "LedgerEntryType": "Escrow",
  "Account": "rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK",
  "Destination": "rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK",
  "Amount": "100000000000000",
  "FinishAfter": 870393600,
  "Flags": 0,
  "OwnerNode": "0",
  "PreviousTxnID": "C5250FE7E700D8F03A781688E81F24A6A20711EF94BDB7B87A5651054EBD8232",
  "PreviousTxnLgrSeq": 86323581,
  "index": "819A80E4E3A7CCEBEBF91936F4056AF13637AB219E829C1974C24502A9976C99"
}
```

### 4.3. Transaction: `EscrowFinish`

#### 4.3.1. Fields

No change. Any account may submit the transaction, as today. `Owner` and `OfferSequence` identify the escrow.

#### 4.3.2. Failure Conditions

For a burn target, four existing failure conditions no longer apply:

1. The escrow's `FinishAfter` time has not passed (`tecNO_PERMISSION`).
2. The escrow's `CancelAfter` time has passed (`tecNO_PERMISSION`).
3. The destination account does not exist (`tecNO_DST`).
4. The destination requires Deposit Authorization and the sender is not authorized (`tecNO_PERMISSION`).

All other failure conditions are unchanged. In particular:

- If the escrow has a `Condition`, the transaction must still supply the matching `Condition` and a valid `Fulfillment` (`tecCRYPTOCONDITION_ERROR` otherwise), and pays the usual higher fee for a fulfilment.
- The escrow must exist (`tecNO_TARGET`).
- All checks that apply to the sending account (signature, sequence, fee, credentials named in the transaction) are unchanged. In particular, a transaction that names a credential the sender does not hold is refused (`tecBAD_CREDENTIALS`) as for any other finish, although a burn has no use for credentials. One that names a credential which has expired is refused too (`tecEXPIRED`), and the expired credential is removed from the ledger, as by any other transaction that names one.
- When a transaction has both a crypto-condition error and an expired credential, the crypto-condition error is returned and the credential stays in the ledger. This is the order in which the ordinary finish makes the two checks on every network today.

One further rule concerns a feature that is not active on any network. If the `SmartEscrow` amendment is ever enabled, an escrow can carry a release function. A burn does not run it, for the same reason it ignores the time locks: nothing is released to anyone. The checks on the transaction's `Gas` field are made before the server looks at whether the escrow is a burn target, so they apply to a burn as to every finish of such an escrow: the transaction must name its `Gas` (`tefBYTECODE_NOT_INCLUDED`), it is refused while validators have the release-function runtime switched off by fee voting (`tefTEMP_DISABLED`), and it is refused when its `Gas` is above the voted limit (`tefEXCEEDS_LIMIT`). A burn of such an escrow can therefore be held up for as long as the runtime stays switched off (section 10, item 6). The bounds of the field itself (not zero, and not above the protocol's ceiling) are checked earlier still, as for every transaction that carries it.

#### 4.3.3. State Changes

On success (`tesSUCCESS`) for a burn target:

- The `Escrow` entry is deleted.
- It is removed from the owner's directory, and from the destination's directory if it was listed there.
- The reserve the escrow occupied is released: the owner's `OwnerCount` falls by the amount the escrow counted for, which is one for every escrow that can exist today. If a sponsor paid the reserve, the sponsorship counters of both accounts fall as in an ordinary finish.
- The escrow's `Amount` is destroyed: it is subtracted from the ledger's total XRP, in the same way as the transaction fee.
- No account receives any of the escrow's `Amount`: not the destination, not the owner, not the sender.

These are the effects of the burn itself. The ordinary effects of any transaction still occur. The selection of the fee payer, including sponsorship and delegation, is unchanged, and the fee is charged to that payer. The transaction consumes the sequence number or ticket that applies to it. The server may record the transaction in the bookkeeping fields (`PreviousTxnID`, `PreviousTxnLgrSeq`) of the accounts the escrow names. So when the owner is also the destination, as for all 99 existing escrows, that account's `OwnerCount` changes; and a listed account that pays the fee of a transaction pays it like any other account.

#### 4.3.4. Metadata

No fields are added. A burn appears as a successful `EscrowFinish` whose metadata deletes an `Escrow` entry owned by a listed account, with no matching credit to any account. See section 10 for whether an explicit marker should be added.

#### 4.3.5. Example JSON

The escrow this transaction names (section 4.2.4) is owned by wallet #04, holds 100,000,000 XRP and unlocks on 2027-08-01. After the amendment is enabled, this transaction from any funded account destroys that XRP:

```json
{
  "TransactionType": "EscrowFinish",
  "Account": "rf1BiGeXwwQoi8Z2ueFYTEXSwuJYfV2Jpn",
  "Owner": "rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK",
  "OfferSequence": 35,
  "Fee": "10"
}
```

### 4.4. Transaction: `EscrowCancel`

Cancelling an escrow returns its XRP to the owner, so it must not be possible for a burn target.

#### 4.4.1. Fields

No change.

#### 4.4.2. Failure Conditions

One failure condition is added, and it is checked before the existing `CancelAfter` checks:

1. The escrow is a burn target (`tecNO_PERMISSION`).

None of the 97 escrows that exist today has a `CancelAfter`, so they cannot be cancelled now either. The rule matters only for escrows a listed account creates later.

#### 4.4.3. State Changes

No change. A cancel refused for this reason changes only what every `tec` result changes: the fee is charged, and the sender's sequence number or ticket is consumed. The escrow stays in the ledger and can still be finished.

#### 4.4.4. Example JSON

This transaction names the escrow of section 4.2.4. With the amendment enabled it returns `tecNO_PERMISSION`, whoever sends it:

```json
{
  "TransactionType": "EscrowCancel",
  "Account": "rf1BiGeXwwQoi8Z2ueFYTEXSwuJYfV2Jpn",
  "Owner": "rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK",
  "OfferSequence": 35,
  "Fee": "10"
}
```

### 4.5. Invariant: XRP supply

Today every transaction must satisfy: the net change in XRP across all modified accounts, escrows and payment channels equals minus the fee. XRP can never be created, and only the fee can be destroyed.

Let `F` be the fee, `D` the net change in XRP across the modified entries, and `B` the total `Amount` of the burn targets the transaction deleted.

| Case | Required |
|---|---|
| Amendment not enabled | `-D = F` (unchanged) |
| Enabled, transaction is an `EscrowFinish` that succeeded | `-D = F + B` |
| Enabled, any other transaction, and an `EscrowFinish` that failed | `B = 0` and `-D = F` |

The check is an equality, so it works in both directions. An `EscrowFinish` that deleted a burn target and delivered its XRP to someone fails. So does any transaction that destroys XRP from an escrow that is not a burn target. So does an `EscrowFinish` that fails and has still removed a burn target: the server discards the changes of a failed transaction before the check runs, so this can only follow from a defect, and the check is there to catch one. The existing rule that `D` can never be positive is unchanged.

### 4.6. The amendment

| | |
|---|---|
| Name | `EscrowBurn` |
| ID | `9D9C14A970E6755255C22856C527738F03177EC637D80DDC144C04B65C00BF90` |
| Default vote | No |
| Activation date | None. The rules apply from the ledger after the one that enables the amendment. |

The amendment process is unchanged. Let N be the ledger that contains the `EnableAmendment` pseudo-transaction. Every transaction in ledger N is still processed under the old rules: a listed account's escrow that has reached its finish time can be finished and delivered in N, one that has passed its cancel time can be cancelled in N, and a finish of a time-locked one is refused. The rules of this section apply to every transaction from ledger N+1 on. Ledger N is therefore the last in which a burn target can be released.

### 4.7. What does not change

- `EscrowCreate` is unchanged. A listed account can still create escrows; an XRP escrow it creates after activation is a burn target from the moment it exists.
- The amendment takes nothing from the liquid XRP balances of the listed accounts. They pay transaction fees like any account.
- Payment channels, checks and every other ledger entry owned by a listed account are untouched.
- Escrows owned by any account not in the list are untouched, including escrows that pay a listed account.

## 5. Rationale

### 5.1. Why a fixed list in the code

The alternatives are worse:

- **A list stored on the ledger and changed by vote** would turn a one-time decision into a standing mechanism for destroying any account's escrows. A list fixed in the amendment can only be changed by another amendment, with the same threshold and the same public scrutiny.
- **A rule based on the accounts' shared signer list** would cover accounts Ripple has not declared as escrow wallets, and its reach could change whenever a signer list changed.
- **A rule based on the account's domain** is not available: none of these accounts sets a `Domain`.

### 5.2. Why these 20 accounts

Every entry rests on two independent sources: Ripple's own published list, and on-ledger evidence that the accounts are under one common control (Appendix C). The full transaction history agrees with Ripple's list: these 20 are the only accounts under that control that have ever created an escrow.

Twelve further accounts share the same creator and the identical signer list. Two of them hold about 2.1 billion liquid XRP. Ripple does not declare any of the twelve as escrow wallets, and none has ever created an escrow. They are left out, so that no entry rests on inference alone.

Twelve of the 20 own no escrows today. They are included so that the rule cannot be sidestepped by moving the escrow programme to another declared wallet.

### 5.3. Why only the owner is tested

Testing the destination as well would destroy any third party's escrow that pays a listed account, with no way for that party to cancel. Nothing is lost by testing the owner alone: every one of the 97 escrows names its own owner as the destination.

### 5.4. Why the burn happens through `EscrowFinish`

It is the smallest change that does the job. No new transaction type, no new pseudo-transaction, and no code in the ledger-closing path. Each burn is an ordinary transaction with a hash, a result and metadata that anyone can audit.

The alternative, sweeping all burn targets automatically in the ledger where the amendment activates, would need new consensus-critical code that runs once, on the main network, with no chance of a second attempt.

### 5.5. Why the time locks are ignored

If the locks were kept, each escrow could be burned only when it unlocked, the process would run until July 2029, and the outcome would depend on someone submitting a transaction every month for years. Ignoring the locks makes the outcome final within minutes of activation.

The cost of that choice should be stated plainly: there is no period after activation in which the decision could be reconsidered. All reconsideration has to happen during the vote.

### 5.6. Why the destination is not checked

Nothing is delivered, so the destination's state is irrelevant. If the checks were kept, the destination accounts (which are the listed accounts themselves) could block every burn simply by enabling Deposit Authorization during the voting period.

### 5.7. Why crypto-conditions still apply

None of the 97 escrows has a condition, so this affects nothing today. For a future escrow with a condition, the fulfilment is still required. If the owner never reveals it, the XRP can be neither released nor returned. It can then never be spent, but it is not destroyed either: it stays in the ledger's total XRP until someone does finish the escrow. Section 10 lists the alternative.

### 5.8. Why there is no activation date

A date in the code would add a second condition to get wrong and would have to be chosen before anyone knows when, or whether, validators will reach a majority. The amendment process already provides a public, two-week notice period.

### 5.9. Objections

**"This destroys a specific party's assets by majority vote. That is a precedent no holder should want."**
This is the strongest objection and the design does not remove it. What the design does is keep the precedent as narrow as it can be: a single fixed list that the holder published itself, XRP that the holder locked voluntarily, and no mechanism that can be pointed at another account without a new amendment passing the same threshold. Validators who believe the network should never do this, on principle, should vote no. This proposal exists so that the decision is made deliberately and in public.

**"Ripple can avoid it."**
Partly. The 97 existing escrows cannot be moved: they have no cancel time, and before activation their XRP can leave only through an ordinary `EscrowFinish` after each unlock date. So only the escrows that unlock before activation can be withdrawn, at one billion XRP per month. Ripple can also hold XRP in accounts outside the list in future. The amendment covers the escrows of the listed accounts and nothing else.

**"It needs every server to run new software."**
Yes, as with every amendment. See sections 6 and 8.

**"There may be legal consequences for validators who vote for it."**
This document offers no view on that. Operators should consider their own position.

## 6. Backwards Compatibility

- **Servers.** Like every amendment, this one requires all servers to run software that knows it. A server without the code becomes amendment blocked when the amendment is enabled, and stops processing transactions until it is upgraded.
- **Reversal.** An enabled amendment cannot be switched off. More importantly, destroyed XRP cannot be restored: the protocol has no way to create XRP.
- **`EscrowFinish`.** Software that assumes an escrow cannot be finished before its `FinishAfter` time, or that a successful finish always credits the destination, will be wrong for burn targets.
- **`EscrowCancel`.** One new way to fail with an existing result code.
- **Supply figures.** Tools that compute circulating or escrowed supply from the listed wallets should read the ledger's total XRP figure after activation.
- **Everything else.** No change for any account that is not in the list.

## 7. Test Plan

The reference implementation has been tested as follows. Full results, including every transaction hash from the network runs, are in the test report published with the source.

The tests were first run on the commit before the final one. One function was then restructured, without changing behaviour on any network (section 8), and the tests were run again on the final commit (`dd183c5`) together with several new ones. The figures below are from that commit unless stated. Five further commits followed. Two added unit tests and coverage marks and left the compiled server code identical. The third was made in answer to a second independent review: it added one check to the burn, for an expired credential (section 4.3.2), and more unit tests. The fourth answered that reviewer's follow-up with stronger unit tests and left the compiled server code as the third made it. The fifth was made in answer to a third independent review: it added one condition to the supply invariant, so that only an `EscrowFinish` that succeeded may destroy a burn target's XRP (section 4.5), and more unit tests. The third and the fifth are the only changes to the compiled server code since the final commit. Every unit test was repeated on each of the five. The network tests and the randomized tests were then repeated on the last of them, which is the published code: every one passed again, with the results given at the end of this section. The sanitizer and CI-rehearsal tests were not repeated.

**Unit tests**

- A new suite of 62 cases and 2,383 checks (as of the last follow-up commit) covers: a burn of a locked escrow; the exact fall in total XRP; two burns inside one `Batch`, a `Batch` signed by two accounts, a `Batch` that fails and takes its burn back, and one that fails because a burn in it names an expired credential; an escrow that a listed account creates with a real `EscrowCreate`, after which the XRP of every ledger entry is added up and compared with the ledger's total; a listed wallet's token escrows, one holding a trust-line token and one an MPT (not burned); a destination with Deposit Authorization; a destination that does not exist; cancel refused before and after the cancel time; an already-unlocked escrow; an escrow with a condition; credentials on a burn, including one that has expired; a burn sent with a ticket and one sent by a delegate; an escrow with a release function, including the limit on its gas; an escrow whose reserve is paid by a sponsor; ordinary escrows unchanged; all behaviour unchanged while the amendment is disabled; and thirteen invariant cases, four of them for a finish that failed.
- A separate test states the 20 accounts a second time, so that an edit to the list fails until the test is edited too.
- All 258 existing `xrpld` test suites (1.3 million checks) pass with the amendment enabled. Of the 1,226 separate `xrpl_tests` cases, 1,225 pass and one upstream test unrelated to escrows is skipped.
- On the commit before the final one, every unit test was run on two builds: the source as published, and a build with the server's internal assertions enabled. On the final commit, and on each of the five follow-up commits after it, they were run on the same two builds. Every run reports zero failures.
- The escrow, `Batch` and invariant suites were also run with AddressSanitizer and UndefinedBehaviorSanitizer applied to the escrow, transaction-engine and invariant code. There was no report. One upstream token-escrow test raises an alarm that the tool itself announces as false in such a build; the test report explains it.
- Three of the eight whole-server sanitizer builds of the project's CI were rehearsed on GitHub's machines to the end, in the CI's own container image, and passed: UndefinedBehaviorSanitizer with Clang Debug and with GCC Debug, and AddressSanitizer with Clang Release. Every unit test ran, and there was no memory-error or undefined-behaviour report. The AddressSanitizer build had to run each of the 258 suites in a process of its own, because as one process it needs more than the 8 GB of memory of GitHub's machine. Five other jobs were stopped by that machine for lack of memory or lost, one of them a control run on the unmodified upstream source; the test report lists each with its cause.
- Coverage: the amendment adds 82 executable lines to production files, and the unit tests execute 67 of them, including every line of its own logic. The other 15 are listed in the test report: upstream lines moved unchanged, checks for a corrupted ledger or an invalid list, and a helper used by a separate test program.

**Private network**

A network of 35 validators, the size of the main network's default validator list. Each is a separate `xrpld` server with its own key, reaching consensus with the others over the peer protocol; the network is private only in that it is not connected to the main network. It started from a ledger containing the 20 listed accounts and an exact copy of all 99 escrows the listed accounts owned on the main network on 2026-11-18 (same owners, amounts, unlock dates and ledger indexes), plus 13 extra escrows for edge cases. The majority period was set to 4 hours. The run was made three times: twice on the commit before the final one, and once on the final commit. A fourth run, on the last follow-up commit, is described at the end of this section.

- **Voting.** With 28 of 35 validators voting yes (exactly 80%) the amendment did not get a majority. With 29 it did. When the 29th withdrew, the majority was lost and the wait was abandoned. With 33 it was regained, held for a little over 4 hours, and the amendment was enabled. Two validators voted no throughout and stayed in consensus.
- **Outages.** A validator that went offline kept its last vote in the count, as the server keeps votes for 24 hours. Validators restarted with and without their databases, before activation and after all the burns, rejoined within seconds on the same ledger.
- 38 cases were run across all stages, and all 38 gave the specified result, in each of the three runs.
- Before activation, and also while the majority was pending, the listed wallets' escrows behaved like any others.
- After activation, every edge case was burned or refused as specified, and all 99 escrow copies were burned, destroying exactly 31,100,000,000 XRP.
- At the end, the ledger's total XRP equalled the sum of every account balance and every remaining escrow, to the drop. All 35 validators agreed on the ledger hash. No server log contained an invariant failure or a fatal message, and no assertion fired.
- The logs of the first run contain 23 error lines. None was caused by the amendment's code: all fall within one minute, more than two hours before activation, while the test machine was overloaded by another program and short of memory and disk space. One validator briefly disagreed with the network about a ledger's close-time flag (the transactions and the resulting state were identical) and corrected itself within a second; the rest report one stalled dispute over a background transaction. The test report gives the evidence.
- Two earlier attempts at this run were stopped, one for a fault in the test setup (all servers sharing one IP address) and one for a wrong expectation in the test script. Neither was a fault in the amendment's code. Both are described in the test report.
- The second run was made with nothing else running on the machine: the same votes and the same amounts burned, and no error line in any of the 35 logs.
- The third run, on the final commit: the same votes, the same amounts burned, and all 38 cases passed. Its logs contain 6 error lines, all written at one moment 65 minutes before activation, when the test machine's disk stalled for about ten seconds. Three validators closed one ledger with a different close time from the rest (same transactions, same resulting state) and took the network's ledger within two seconds. The test report gives the evidence.

**Further network tests**

These networks started with the same 98 amendments that were enabled on the main network on 2026-11-19, including `TokenEscrow` and `Batch`.

- **Servers without the amendment.** Ten validators and one other server. Two of the validators ran the released server 3.4.1, built from its tagged source, and the other server ran a build of the unmodified upstream source. A validator without the amendment counted as a no vote. Until activation those servers stayed in full agreement with the rest. Once the amendment had a majority they warned their operators and gave the earliest activation time. At activation they reported themselves amendment blocked, stopped validating and refused transactions, while the other nine validators carried on. Upgraded afterwards, with or without their databases, they were back on the network's ledger within seconds. All 46 cases passed. An earlier run, with the unmodified upstream source on all three old servers, gave the same results.
- **The moment of activation.** A finish of a time-locked listed escrow was attempted ledger after ledger from the majority on, in four runs. It was refused every time up to and including the ledger in which the amendment was enabled, and burned the escrow in the first ledger after it in which an attempt was made.
- **Transactions signed by a listed wallet.** In the test ledger the listed wallets were given a test key. Before activation their new escrows behaved like anyone's. After activation, every escrow a listed wallet created was burned by another account, in one case in the very next ledger; the wallet could not cancel any of them, before or after the cancel time; and its payments and account settings were unaffected.
- **A signer list.** On the main network the listed wallets are controlled by a 4-of-8 signer list. A listed wallet given such a list of test keys behaved the same way: a transaction with three signatures was refused, an escrow created with four was burned by another account, the four signers' cancel was refused, and an escrow they finished themselves was burned and not returned.
- **Token escrows.** A listed wallet's token escrows (a trust-line token and an MPT) kept their time locks and were delivered or cancelled normally. With a transfer fee, with the line frozen by the issuer, and with a token that needs the issuer's authorization, a listed wallet's token escrow got exactly the result an ordinary account's got, and no XRP was destroyed.
- **`Batch`.** Burns inside `Batch` transactions were tried in all four `Batch` modes. They were applied, or discarded with the rest of an all-or-nothing batch, or skipped where the mode stops early, and the XRP destroyed matched to the drop.
- **Credentials.** A burn naming a credential the sender had not accepted was refused and destroyed nothing; after acceptance it burned the escrow.
- This run had 58 cases, all passed, with assertions enabled and no error line in the logs.

**Randomized tests**

100 random ledgers, each with 260 escrows, received 600,355 random escrow transactions and payments in 400 runs, signed by ordinary accounts and by listed wallets. A model written from this specification predicted every result, every balance and the total supply. Nothing differed. With the amendment not enabled, the build with the amendment, the unmodified upstream build and the released server 3.4.1 gave identical results and identical ledgers for the same 150,088 transactions.

The same test was then run on networks, so that random transactions also went through consensus. With the amendment enabled, five validators processed 27,232 random transactions in two hours. With it not enabled, six validators on three different builds (the amendment's, the unmodified upstream source and release 3.4.1) processed 9,334 in 45 minutes. Nothing differed from the model, and in both runs every validator ended on the same ledger.

Some runs of these tests were stopped or repeated. A first attempt at the standalone test had two failed runs and six that did not start, and the first network run was stopped after 28 minutes. All causes were in the test harness or the test's starting ledger, not in the server, and are described in the test report. One error line in the two-hour network run reports a request that took ten seconds while the test machine's disk stalled.

**The network and randomized tests again, on the published code**

After the fifth follow-up commit, the 35-validator run, the three further network tests and the randomized tests were run once more, with the same scripts and settings, on the servers that had passed that commit's unit tests. None was stopped or repeated.

- **35 validators:** all 38 cases passed, with the same votes, the same amount burned and the same final supply to the drop. No error line in any of the 35 logs.
- **Servers without the amendment:** all 46 cases passed, with release 3.4.1 on two validators. The only error lines are the expected messages of the two servers that had not been upgraded.
- **Listed wallets, signer list, tokens, `Batch`, credentials:** all 58 cases passed, with assertions enabled and no error line. The finish attempted ledger after ledger was refused in the activation ledger and burned the escrow in the next one.
- **Randomized, standalone:** 600,329 random transactions in 400 runs, nothing different from the model. With the amendment not enabled, the three builds gave identical results and identical ledgers for the same 150,078 transactions.
- **Randomized, through consensus:** 26,106 transactions with the amendment enabled and 9,196 on three builds with it not enabled. Nothing differed from the model, and no server logged an error line.

**Not yet tested**

- One platform, Linux, and two compilers, GCC 15 and Clang 23. The network and randomized tests used GCC Release builds only. Five of the CI's eight whole-server sanitizer builds were not completed or not started, and the AddressSanitizer build that passed ran each test suite in a process of its own. ThreadSanitizer was not run; the project's CI has no such build. No coverage-guided fuzzing of the server's parsing or networking code.
- The 35-validator runs and the listed-wallet runs used a test build that differs from the published source in two ways: assertions enabled, and smaller fixed memory blocks so that 35 servers fit on one desktop machine. The unmodified build ran the unit tests, the mixed network and the randomized tests, on the final commit and on the last follow-up commit.
- The mixed network had one released version, 3.4.1, built from its tagged source. Other releases, and the packaged binaries operators install, were not tried.
- No load test, and no test against a full main-network ledger.
- The majority period in the tests was 4 hours or 15 minutes, not two weeks.
- The listed wallets signed with test keys, including a test signer list. The real signers' keys are not available.
- The two changes made to the server in answer to the reviews are the check for an expired credential on a burn, and the condition that only an `EscrowFinish` that succeeded may destroy a burn target's XRP. That each refuses what it should is shown by unit tests only; the network and randomized tests on the published code show that neither disturbs anything else. The sanitizer and CI-rehearsal tests ran on the server code before both.
- That change was read again by the same reviewer, who found no new defect in the production code. The test changes made after that follow-up were read by the same reviewer in a final round, which closed every item. The reviewer read the source and the test logs and did not build or run the server.

## 8. Reference Implementation

A patch against `XRPLF/rippled`: 12 files, 2,198 lines added and 59 removed against `develop`, of which about 1,867 added lines are tests. The same change is also kept on the final upstream release, tag `3.5.0`, and on its release candidate, tag `3.5.0-rc1` (2,196 lines added and 59 removed on each): its logic is identical, the amendment's line in `features.macro` and the changelog entry sit where that base has them, and one include line was added so that it compiles there. All unit tests, the network tests and the randomized tests were repeated on servers built from each of the two and passed, among them a network in which the validators without the amendment ran the same release unpatched. The CI rehearsals and the sanitizer runs were repeated on the release candidate, not on the final release. Much of the rest is existing code moved, not changed: the crypto-condition check in `EscrowFinish` became a function so that the burn and the ordinary finish share it.

| File | Change |
|---|---|
| `include/xrpl/protocol/detail/features.macro` | Registers `EscrowBurn` |
| `include/xrpl/protocol/BurnedEscrowAccounts.h`, `src/libxrpl/protocol/BurnedEscrowAccounts.cpp` | The account list and the single function that decides whether an escrow is a burn target |
| `src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp` | One added branch: a burn target is handed to a separate function that checks the crypto-condition, refuses an expired credential, removes the escrow and destroys the XRP. The ordinary finish is otherwise the upstream code |
| `src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp` | Refuses a burn target |
| `src/libxrpl/tx/invariants/InvariantCheck.cpp`, `include/xrpl/tx/invariants/InvariantCheck.h` | The supply rule in section 4.5 |
| `src/test/app/EscrowBurn_test.cpp`, `src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp`, `src/test/jtx/` | Tests |
| `API-CHANGELOG.md` | The entry describing the new behaviour of `EscrowFinish` and `EscrowCancel` |

`EscrowFinish`, `EscrowCancel` and the invariant all call the same function to decide what a burn target is, so they cannot disagree.

Two things a reviewer should know before relying on it:

- **It has not been reviewed by a protocol engineer.** The implementation and its tests were written with the help of an AI coding assistant, and the only independent reviews so far were by three other AI reviewers. The first, before the final restructuring, found no consensus-breaking defect. The second read the code after it and reported six findings, none critical or high: one difference between the code and this specification (an expired credential on a burn, now fixed in the code), two weaknesses in the unit tests (now strengthened) and three inaccuracies in this document (now corrected). In a follow-up it read the answer, called four findings resolved and two partly resolved, and asked for three further corrections to a test and to this document's wording, which were made. In a final round it read those changes, closed every item and requested no further change. The third read the code after that and reported no critical, high or medium defect and three low findings: the supply check did not look at the result of the `EscrowFinish` (now it does: only one that succeeded may destroy a burn target's XRP), this document named only one of the three checks on `Gas` that precede a burn (section 4.3.2 now lists them), and one point that was a misreading. The second reviewer then read the change made in answer to it. It found no transaction whose result the new condition changes and no new defect in the code, and it pointed out one paragraph of this document that had not been brought up to date, which is now corrected. None of the reviewers built or ran the server. All reports and the responses are published with the source. Review by people who maintain `xrpld` is requested before this runs on any network that matters.
- **It has passed the project's formatter and linter and a rehearsal of five CI jobs, but not the CI itself.** `clang-format`, `clang-tidy` (with the project's configuration, warnings as errors), the project's style scripts, its spelling check and its module-dependency check were run locally with the versions the project pins, and all pass. So do the CI's naming check and its generated-code check, run locally on the final commit. The project's CI builds on several compilers and platforms and with sanitizers; it runs only for a pull request against `XRPLF/rippled`, and none has been opened. The two Linux build-and-test jobs it starts by default (GCC Debug with coverage, Clang Release, warnings treated as errors) were rehearsed on GitHub's machines in the CI's own container image, and both passed. So did three of its eight whole-server sanitizer builds (section 7). Its macOS, Windows, ARM and packaging jobs have not been run in any form, and its other five sanitizer builds were not completed or not started.

The source, the test report and the scripts that build the private network and replay every scenario will be published together, so that all of the results above can be reproduced.

**How it would reach the network.** For the amendment to be enabled, more than 80% of trusted validators must run software that includes it and vote yes for two weeks. The intended path is review and inclusion in an `xrpld` release. A separately built server is offered so that operators can inspect and test the change now. Section 9 explains why enabling it from a separate build alone would be unsafe.

## 9. Security Considerations

**An error in the list destroys the wrong party's XRP, permanently.** This is the largest risk in the proposal, and it is not hypothetical: an early, unpublished draft of the list contained three addresses that turned out to be labelled as exchange accounts and omitted five of Ripple's declared wallets. The error was found by checking every address against Ripple's published file and against the ledger, and it was corrected before any testing reported here. Reviewers should verify all 20 addresses themselves and not rely on this document. Appendix C gives the sources.

**The source of the list can change.** The list was taken from Ripple's file as it read on 2026-11-18. Ripple controls that file and can edit or remove it. A copy and its hash are published with the evidence. The file is a statement by the domain owner, not cryptographic proof of who holds the keys; the accounts do not set a `Domain` that points back at it.

**No third party's funds are affected.** Only the owner is tested, only XRP escrows qualify, and every one of the 97 existing escrows pays its own owner. An escrow from another account to a listed account is delivered normally.

**The burn is irreversible and fast.** Any account can submit `EscrowFinish` for any burn target once the amendment is enabled. In the private network test the last 98 escrows, holding 30.6 billion XRP, were burned across 9 ledgers in under a minute. Nothing can be undone afterwards.

**Supply integrity.** The destruction uses the same mechanism as fee destruction, and the supply invariant is extended as an exact equality (section 4.5). A defect that delivered a burn target's XRP, or destroyed any other XRP, would fail the invariant and the transaction would not apply. The invariant also rejects any other transaction type that removes a burn target.

**Determinism.** Every server must hold the identical list. The list is compiled in and never read from configuration, and a unit test pins it, so a build with a changed list fails its tests. The implementation also stops the server on an address that fails to decode or a duplicate. The list is validated on its first lookup, not when the server starts. That lookup can happen while an `EscrowFinish` or `EscrowCancel` of an XRP escrow is classified, once the amendment is enabled, including a finish or cancel that is then refused; or in the invariant check of a transaction that removes an XRP escrow, also while the amendment is disabled. In each case the check comes before the list is used for a decision. A server built with a bad list would therefore start and then stop at that point.

**Amendment blocking and network safety.** If the amendment were enabled while a large share of servers ran software without it, those servers, including exchanges, wallets and other infrastructure, would stop until upgraded. A separate build also has to track every upstream release for as long as it is in use. For both reasons, enabling this from a separate build alone would put the network at risk, and inclusion in an upstream release is the safe path. Operators who do run a separate build should build it from source and read the patch; it is small.

**Future escrows of listed accounts.** After activation, any XRP a listed account places in escrow can be destroyed by anyone at once, and cannot be cancelled. The owners of those accounts need to know this.

**Interaction with other features.** `Batch`, permission delegation, tickets and `simulate` were examined and show no interaction. Burns inside a `Batch` were tested on a network in all four `Batch` modes, and in unit tests in the all-or-nothing mode. Two choices are recorded in section 10: escrows carrying a release function, and credentials on a burn.

**The precedent is itself a risk.** Holders and institutions may judge the ledger differently once the network has destroyed a named party's assets by vote. That cost falls on everyone, not only on the listed accounts, and validators should weigh it.

## 10. Open Questions

Each of these is a choice, and the reference implementation takes the first option.

1. **Escrows with a condition.** Still need their fulfilment. Alternative: ignore conditions for burn targets too.
2. **New escrows from listed accounts.** Allowed, and burnable at once. Alternative: refuse `EscrowCreate` from listed accounts, which is kinder to the owner but adds a third changed transaction.
3. **Escrows already unlocked but unfinished at activation.** Burned like any other. Alternative: exempt escrows whose `FinishAfter` has passed.
4. **The twelve undeclared accounts under the same signers** (section 5.2). Left out. Alternative: a list of 32, which would also cover escrows those accounts might create in future.
5. **A metadata marker.** None. Alternative: add a field so that explorers can label a burn without knowing the list.
6. **Smart escrows.** The `SmartEscrow` amendment is not supported yet and cannot be enabled. If it ships, a burn does not run an escrow's release function. Alternative: run it, which would let a listed owner make an escrow that can be neither burned nor cancelled. The upstream feature is unfinished, so this should be looked at again when it is completed. One more point belongs to that review: with `SmartEscrow` the ordinary finish checks credentials before the crypto-condition, and a burn checks the crypto-condition first (section 4.3.2). And a second: the checks on `Gas` come before the burn, so a burn of an escrow with a release function is refused while the runtime is switched off by fee voting. Whether a burn should be exempt from them is to be settled then.
7. **Credentials.** A burn that names a missing, unaccepted or expired credential is refused, like every other transaction that names one, although credentials are irrelevant when nothing is delivered. It affects only the submitter, who can resend without them, and it cannot be used to block a burn. Alternative: ignore credentials on a burn, at the cost of a special case.

## Appendix A: FAQ

### A.1. Does this take XRP from anyone's spendable balance?

No. It affects only XRP held in escrows owned by the 20 listed accounts. Their liquid balances, about 1 billion XRP in total, are untouched.

### A.2. How much XRP would be destroyed?

Whatever the listed accounts hold in XRP escrows when the amendment is enabled. Today that is 30.8 billion XRP. Each month that passes before activation, one billion XRP unlocks and may be withdrawn normally by its owner. On 2026-12-01, for example, one billion XRP unlocked; 700 million was locked again in new escrows of two listed accounts and 300 million was paid to an account outside the list, so the amount fell from 31.1 to 30.8 billion.

### A.3. Could the same mechanism be used against another account?

Not without a new amendment that names it, published, built into the software and supported by more than 80% of trusted validators for two weeks. This amendment contains no way to extend its own list.

### A.4. Who triggers the burn?

Anyone. `EscrowFinish` can be sent by any funded account, at the ordinary transaction cost.

### A.5. Why not ask Ripple to do it?

Nothing stops Ripple from choosing to. But Ripple cannot destroy XRP that is still locked in escrow, and no outside party can require it to act. An amendment is the only way the network itself can decide.

### A.6. Does it change escrow for other users?

No. The unit tests and the private network run both confirm that ordinary escrows behave identically before and after activation.

## Appendix B: The affected escrows

Main network, validated ledger 108702369 (2026-12-01 22:10:21 UTC). Total XRP in existence at that ledger: 99,985,529,572.

| Wallet | Account | XRP escrows | XRP in escrow |
|---|---|---|---|
| #02 | `r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp` | 10 | 3,500,000,000 |
| #03 | `rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn` | 10 | 3,500,000,000 |
| #04 | `rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK` | 17 | 5,000,000,000 |
| #05 | `rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op` | 16 | 5,000,000,000 |
| #06 | `rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5` | 16 | 5,000,000,000 |
| #07 | `rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o` | 16 | 5,000,000,000 |
| #08 | `rNASJdZjY9dToHnNURi3HAUku3duPwbtD1` | 6 | 1,800,000,000 |
| #09 | `rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T` | 6 | 2,000,000,000 |
| | **Total** | **97** | **30,800,000,000** |

The other 12 listed accounts own no escrows.

- Every one of the 97 escrows names its own owner as the destination.
- None has a `CancelAfter`. None has a `Condition`.
- They unlock at 00:00 UTC on the first of each month, from 2027-01-01 to 2029-07-01: one billion XRP in each of 30 months, then 800 million XRP in the last.
- The next release, on 2027-01-01, is 3 escrows holding 1,000,000,000 XRP.
- The last release, on 2026-12-01, was 4 escrows holding 1,000,000,000 XRP, owned by wallets #02 and #03. All four were finished at 00:00:10 UTC by an account outside the list; any account may finish an escrow. Later that day 700,000,000 XRP was locked again in two new escrows, 300,000,000 XRP owned by wallet #08 and 400,000,000 XRP by wallet #09, both unlocking on 2029-07-01, and 300,000,000 XRP was paid to `rBg2FuZT91C52Nny68houguJ4vt5x1o91m`, an account outside the list. Before that release the listed accounts owned 99 escrows holding 31,100,000,000 XRP.

## Appendix C: Evidence for the account list

1. **Ripple's published list.** `https://ripple.com/.well-known/xrp-ledger.toml` contains 20 account entries described as "Ripple Escrow Wallet #01" to "#20". The list in section 4.1 is those 20, in that order. SHA-256 of the file as downloaded on 2026-11-18, and unchanged on 2026-11-19 and 2026-12-01: `0b86130a149e204ab917cb02a585c91418372cc265bef1c145fb5d88e6c5594a`.
2. **Common creation.** All 20 accounts were created on 2017-12-01 by a 100 XRP payment from the same account, `rGSxFjoqmWz54PycrgQBQ5dB6e7TUpMxzq`.
3. **Common control.** All 20 have the master key disabled and carry an identical signer list: a quorum of 4 out of the same 8 equal-weight signers.
4. **Timing.** The first one-billion-XRP escrows were created from these accounts on 2017-12-08, the date of Ripple's announcement.
5. **Full history.** The creator account made 40 accounts in all. Replaying every transaction of all 40 from 2017 to ledger 108702369 finds 449 escrows, every one created by one of these 20 wallets and paying its own owner. Created (449) less finished (332) and cancelled (20 test escrows of 3 XRP) leaves the 97 escrows and 30,800,000,000 XRP in the ledger today, exactly.
6. **Whole-ledger scan.** At ledger 108702369 (2026-12-01) the ledger held 14,646 XRP escrows containing 30,945,128,200 XRP. The 20 wallets owned 99.5% of that, in 97 escrows. Of 186,881 signer lists, 32 are identical to the escrow wallets' list, all of them in the creator's tree, and only the 8 listed wallets among them own escrows. No other account under these signers holds escrowed XRP, and no escrow of another owner pays one of the 20 wallets. A first scan, at ledger 108424176 (2026-11-19, before the release of 2026-12-01), gave the same result: 14,687 XRP escrows containing 31,245,253,006 XRP, 99.5% of it in 99 escrows of the 20 wallets, and the same 32 accounts among 186,794 signer lists.

What this does and does not show: the accounts are the ones Ripple publicly declares as its escrow wallets, they are demonstrably under one common control on the ledger, and they are the only accounts under that control that have ever held escrowed XRP. It is not cryptographic proof of who holds the signing keys.

The saved copy of Ripple's file, the raw ledger query results and the script that produced them are published with the source.
