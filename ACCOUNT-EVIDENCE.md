# EscrowBurn: who controls the listed accounts

Checked on 2026-11-18 against validated ledger **108412921** (close time 2026-11-18 14:59:40 UTC), with a second pass at ledger 108412950 for the five accounts in section 3. The escrow figures in sections 1 to 7 are those of November 2026; section 8 gives them after the release of 2026-12-01: 97 escrows holding 30,800,000,000 XRP.

## 1. Result

> **Decision, 2026-11-18.** The owner chose option 1 in section 4: the list in `BurnedEscrowAccounts.cpp` is now Ripple's 20 declared escrow wallets, #01 to #20. The findings below describe the original list that this check examined; the "In list" column in section 3 refers to that original list.

The 20 addresses in the original `BurnedEscrowAccounts.cpp` were **not** all Ripple escrow accounts.

| Group | Count | Finding |
|---|---|---|
| Declared by Ripple as "Ripple Escrow Wallet" | 15 | Supported by a primary source and by on-ledger evidence. |
| Linked to Ripple on the ledger, not declared by Ripple | 2 | Same creator and same signer list as the 15, but absent from Ripple's published list. They hold large liquid balances and no escrows. |
| Labelled as exchange accounts | 3 | No link to Ripple found. Explorer labels say Robinhood, Bithumb and Binance. **These should not be in the list.** |

In addition, **5 accounts that Ripple itself declares as escrow wallets are missing** from the list.

All XRP currently escrowed by these accounts (99 escrows, 31,100,000,000 XRP) sits in 8 wallets, all of which are among the 15 declared ones. So the amount the amendment would burn today is unaffected by correcting the list; what changes is which accounts are exposed to it in future.

## 2. Evidence used

**A. Ripple's own published account list (primary source).** Ripple serves an `xrp-ledger.toml` file at `https://ripple.com/.well-known/xrp-ledger.toml`. It contains 20 `[[ACCOUNTS]]` entries described as "Ripple Escrow Wallet #01" to "#20". A copy as downloaded on 2026-11-18 is in `evidence/ripple-xrp-ledger.toml` (SHA-256 `0b86130a149e204ab917cb02a585c91418372cc265bef1c145fb5d88e6c5594a`).

- This is a statement by the domain owner, not a cryptographic proof. None of the accounts sets a `Domain` field on the ledger pointing back at ripple.com, so the link is one-directional.
- The file's `[METADATA]` block says `modified = 2022-05-19`, while a July 2026 news report says Ripple recently updated it. The metadata date may be stale; treat the download date as the reference.

**B. On-ledger facts (primary source, reproducible).** Queried from a public server with `evidence/collect-ledger-facts.js`; raw results are in `evidence/ledger-facts-listed-20.json` and `evidence/ledger-facts-missing-5.json`.

- 22 accounts (the 20 declared wallets plus the 2 undeclared ones) were all created on **2017-12-01** by a 100 XRP payment from the same account, `rGSxFjoqmWz54PycrgQBQ5dB6e7TUpMxzq`.
- All 22 have the master key disabled and carry an **identical signer list**: quorum 4 of 8 equal-weight signers (`r3vw3FnkXn2L7St45tzpySZsXVgG75seNk`, `r4N8Xujz5XBCri9PP8pztkCtwusQLySy57`, `rBGX6A1Toy2zKaH1sknT24RFuptDsRbHeZ`, `rEHBvynZRPxiAHs1ghZmvNrJYHxDAzL7jc`, `rJ4wmkgK8n93UjtaqQTaj1vxBwQWdLrBjP`, `rLW75SfEdnGVsa3fTFkSaDTzXuFapwNYtf`, `rMJRs8fZGgYxk9XZUHujcCninzBgEpMnir`, `re3LGjhrCvthtWWwrfKbVJjXN9PYDeQDJ`). An identical signer list shows common control of those 22 accounts. It does not by itself say who the controller is.
- The first billion-XRP escrows were created from these accounts on 2017-12-08, which matches Ripple's announcement in source C.
- Every one of the 99 current escrows names its own owner as the destination, has no `CancelAfter` and no `Condition`.

**C. Ripple's public statements about the escrow (primary source, no addresses).**

- "Ripple Escrows 55 Billion XRP for Supply Predictability", ripple.com, 2017-12-08: 55 escrows of 1 billion XRP, one releasing each month; unused XRP goes into a new escrow. <https://ripple.com/insights/ripple-escrows-55-billion-xrp-for-supply-predictability/>
- "An Explanation of Ripple's XRP Escrow", David Schwartz, ripple.com, 2017-12-16: describes the same structure and says the receiving accounts are secured with multi-signing. <https://ripple.com/insights/explanation-ripples-xrp-escrow/>
- Neither article lists an address. They corroborate the timing and structure seen on the ledger; the addresses come only from source A.

**D. Explorer labels (third party, weakest).** XRPScan's account API (`https://api.xrpscan.com/api/v1/account/<address>`) labels the 22 accounts "Ripple" and the other three "Robinhood", "Bithumb" and "Binance". Explorer labels are assigned by the explorer's operators and are not proof.

- The Robinhood label is disputed: a September 2026 article describes `rJ9Ey7Hb…` as unlabelled on another explorer. Either way, nothing ties it to Ripple. <https://thecryptobasic.com/2026/09/25/unknown-wallet-holds-1801172630-xrp-ranks-among-top-10-accounts/>
- News coverage from 2019 to 2021 also refers to `rDdXiA3M…` as a Ripple escrow wallet; this is secondary and adds nothing beyond source A.

## 3. Account by account

"In list" means the address was in the original `BurnedEscrowAccounts.cpp`. "Ripple's label" is the wallet number in source A. XRP figures are whole XRP at ledger 108412921.

| Address | In list | Ripple's label | Explorer label | Created | Signer list | Escrows | XRP in escrow | Liquid XRP |
|---|---|---|---|---|---|---|---|---|
| `r9NpyVfLfUG8hatuCCHKzosyDtKnBdsEN3` | yes | #01 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 208 |
| `r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp` | yes | #02 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 12 | 4,000,000,000 | 500,000,219 |
| `rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn` | yes | #03 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 12 | 4,000,000,000 | 500,000,235 |
| `rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK` | yes | #04 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 17 | 5,000,000,000 | 215 |
| `rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op` | yes | #05 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 16 | 5,000,000,000 | 201 |
| `rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5` | yes | #06 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 16 | 5,000,000,000 | 202 |
| `rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o` | yes | #07 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 16 | 5,000,000,000 | 197 |
| `rNASJdZjY9dToHnNURi3HAUku3duPwbtD1` | yes | #08 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 5 | 1,500,000,000 | 199 |
| `rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T` | yes | #09 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 5 | 1,600,000,000 | 199 |
| `rfWPPQBYqYmoFMdVnjzXCagJbz5uajSBXL` | **no** | #10 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 199 |
| `rh2EsAe2xVE71ZBjx7oEL2zpD4zmSs3sY9` | **no** | #11 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 199 |
| `rhEwsCWDCVxDiKxGJAKM6VuXC8EFtJP5gQ` | **no** | #12 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 201 |
| `rncKvRcdDq9hVJpdLdTcKoxsS3NSkXsvfM` | **no** | #13 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 199 |
| `rp6aTJmW3nq1aKt3Jmuz4DPRxksT5PBjpH` | yes | #14 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 199 |
| `rsjFB8mPWqiZgPUaVh8XYqdfa59PE2d5LG` | yes | #15 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 200 |
| `rw2hzLZgiQ9q62KCuaTWuFHWfiX7JWg3wY` | **no** | #16 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 258 |
| `rDqGA2GfveHypDguQ1KXrJzYymFZmKxEsF` | yes | #17 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 199 |
| `rGKHDyj4L6pc7DzRB6LWCR4YfZfzXj2Bdh` | yes | #18 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 203 |
| `rHGfmgv54kpc3QCZGRXEQKUhLPndbasbQr` | yes | #19 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 200 |
| `rMhkqz3DeU7GUUJKGZofusbrTwZe6bDyb1` | yes | #20 | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 207 |
| `rMQ98K56yXJbDGv49ZSmW51sLn94Xe1mu1` | yes | not listed | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 1,330,027,111 |
| `rKveEyR1SrkWbJX214xcfH43ZsoGMb3PEv` | yes | not listed | Ripple | 2017-12-01 by `rGSxFjoq…` | shared 4-of-8 | 0 | 0 | 797,925,773 |
| `rJ9Ey7HbscSECamgDRzvw5wrVbFUgaUDt7` | yes | not listed | Robinhood (disputed) | 2024-12-01 by `rLD5k36b…` | none | 0 | 0 | 1,801,172,630 |
| `rPyCQm8E5j78PDbrfKF24fRC7qUAk1kDMZ` | yes | not listed | Bithumb | 2024-11-04 by `rwW6jcaX…` | none | 0 | 0 | 1,773,612,953 |
| `rPz2qA93PeRCyHyFCqyNggnyycJR1N4iNf` | yes | not listed | Binance | 2023-12-21 by `rPJ5GFpy…` | none | 0 | 0 | 598,412,278 |

## 4. What this means for the amendment

- **The three exchange-labelled accounts.** The amendment only burns XRP escrows a listed account owns, and these three own none, so nothing of theirs would be destroyed on activation. But any XRP escrow they created afterwards would be burned. There is no evidence they belong to Ripple, and listing them would rightly sink the proposal. They appear to have entered the original list because they are among the largest XRP balances, not because of any tie to the escrow.
- **The five missing declared wallets.** They hold no escrows today. Leaving them out would let future escrows created from Ripple's own declared escrow wallets escape the rule.
- **The two undeclared accounts.** `rMQ98K56…` and `rKveEyR1…` are under the same control as the escrow wallets (same creator, same signers) and hold about 2.1 billion liquid XRP between them, which this amendment does not touch. Including them rests on on-ledger evidence alone, not on Ripple's own statement.

### Options for the list

1. **Ripple's 20 declared escrow wallets, #01 to #20 (recommended).** Every entry is backed by Ripple's own published file and by matching on-ledger evidence. Still 20 accounts, so the code's size checks do not change.
2. **Those 20 plus the two undeclared accounts (22).** Wider coverage, at the cost of two entries a critic can call unproven.

## 5. Full history trace (added 2026-11-19)

The check above looked at each account's current state. This section follows every transaction since the accounts were created. Scripts and raw results: `evidence/trace-accounts.js` and `evidence/escrow-history.json` (every transaction of 41 accounts), `evidence/profile-family.js` and `evidence/family-profiles.json`.

### 5.1. The account tree

The creator account, `rGSxFjoqmWz54PycrgQBQ5dB6e7TUpMxzq`, has 74 transactions in total, from 2017-11-30 to 2023-05-01. It was funded with 4,000 XRP by `rBg2FuZT91C52Nny68houguJ4vt5x1o91m`, an account explorers label "Ripple".

It created exactly **40 accounts**, 39 of them on 2017-12-01. All 40 carry the explorer label "Ripple".

| Group | Count | Signer list | Ever created an escrow |
|---|---|---|---|
| Ripple's declared escrow wallets #01 to #20 | 20 | identical 4-of-8 | **yes, all 20** |
| The two undeclared accounts (`rMQ98K56…`, `rKveEyR1…`) | 2 | identical 4-of-8 | no |
| Ten further multi-signed accounts | 10 | identical 4-of-8 | no |
| Eight single-key or test accounts, two of which are themselves among the eight signers | 8 | none, or a different one | no |

So 32 accounts share the identical signer list, and only the 20 that Ripple declares have ever been used for escrow. The ten further multi-signed accounts hold little: the largest balances are about 26.6 million and 1 million XRP, and the rest hold under 150 XRP each.

### 5.2. Every escrow since 2017

The 40 accounts created **447 escrows** between them, all in XRP. **Every one was created by one of the 20 declared wallets, and every one names its own owner as the destination.** None has ever had a condition.

| Date | Escrows | XRP | What it was |
|---|---|---|---|
| 2017-12-05 | 20 | 60 | Test escrows of 3 XRP each. All cancelled. |
| 2017-12-07 and 12-08 | 84 | 54,500,000,000 | A first set, with cancel times. Finished and replaced within days. |
| 2017-12-16 | 85 | 55,000,000,000 | The set Ripple announced: no cancel time, one billion XRP unlocking per month. |
| 2018 to 2026 | 258 | 83,100,000,000 | Re-locks of XRP that was released and not used. |

The books balance exactly:

| | Escrows | XRP |
|---|---|---|
| Created | 447 | 192,600,000,060 |
| Finished | 328 | 161,500,000,000 |
| Cancelled | 20 | 60 |
| **Still open** | **99** | **31,100,000,000** |

The 99 open escrows found by replaying history are the same 99 the ledger holds today, in the same eight wallets. Since January 2018, 107 billion XRP has been released (one billion a month for 107 months) and 83.1 billion was locked again, so 23.9 billion has left the escrow programme in net terms: 55 − 23.9 = 31.1.

No escrow created after 2017-12-08 has a cancel time.

### 5.3. Where the XRP came from and went

- Funding in 2017 came from about fifteen accounts that today hold 20 XRP each, in amounts up to 11.1 billion XRP.
- Released XRP that was not re-locked went mainly to `rBg2FuZT91C52Nny68houguJ4vt5x1o91m` (25.4 billion XRP received), the same account that funded the creator. Its signer list shares two of the eight signers.
- 61 outside accounts moved one million XRP or more to or from the 40 accounts. **None of them owns an XRP escrow today.** Three of them share signers with the escrow wallets (two of the eight in each case); all three are labelled "Ripple".
- Outside accounts created seven *token* escrows in August 2026 that pay accounts in the tree. They are not XRP and the amendment does not touch them.

### 5.4. Answers to the questions this was meant to settle

- **Are the 20 listed accounts the right ones?** Yes. They are the only accounts in the creator's tree that have ever created an escrow, they created all 447, and every release and re-lock since 2017 happened inside them.
- **What about the two undeclared accounts?** They come from the same creator on the same day and have the identical signer list, so they are under the same control. But they have never created an escrow in nine years. They are treasury accounts, not escrow accounts. Ten more accounts are in exactly the same position.
- **Is there any other account that holds this escrowed XRP?** Not in this tree. Section 6 answers the question for the whole ledger.

## 6. Whole-ledger scan (added 2026-11-19)

Every escrow entry and every signer list in validated ledger **108424176** (2026-11-19 03:33:41 UTC) was read, in about 20,000 requests to public servers. Script and results: `evidence/scan-ledger.js`, `evidence/ledger-scan.json`. The scan was repeated on 2026-12-01, after that month's release, with the same findings (section 8.3).

### 6.1. Who owns XRP escrows

| | Escrows | XRP |
|---|---|---|
| All XRP escrows in the ledger | 14,687 (owned by 1,722 accounts) | 31,245,253,006 |
| Owned by the 20 listed wallets | 99 | 31,100,000,000 (99.5%) |
| Owned by everyone else | 14,588 | 145,253,006 |

- Only one other account has more than 200,000 XRP in escrow: `rfkXSaCZKTg1EZzec2rLDyrWHxRVJdtVXj`, with 14 escrows of 10 million XRP each. Explorers label it "Flare Core Vault". It was created in 2025 by an unrelated account, has a different signer list, and its escrows are conditional with cancel times one day apart. Nothing ties it to Ripple.
- No escrow owned by another account pays one of the 20 listed wallets.
- The ledger also holds 1,145 token escrows, which the amendment does not touch.

### 6.2. Which accounts the eight signers control

The ledger holds 186,794 signer lists. 68 of them name at least one of the eight signers.

| Signer list | Accounts | Own XRP escrows |
|---|---|---|
| Identical to the escrow wallets' list (all eight signers, quorum 4) | 32 | 8, all of them listed wallets |
| Shares two of the eight signers (`rLW75SfE…` and `re3LGjhr…`) | 36 | none |

- The 32 accounts with the identical list are exactly the 32 found in the creator's tree in section 5.1. There is no account with this signer list anywhere else in the ledger.
- The 36 accounts that share two signers use different lists with other quorums. They include the Ripple-labelled operating accounts seen in section 5.3. None of them owns an XRP escrow.

### 6.3. Conclusion

The 99 escrows in the 8 listed wallets are the only XRP escrows in the ledger owned by any account these signers control. No other account, inside or outside the creator's tree, holds escrowed XRP under the same control.

## 7. Limits of this check

- Source A can change or be withdrawn by Ripple at any time; the saved copy and its hash record what it said on 2026-11-18.
- Nothing here proves that Ripple, the company, holds the signing keys. The claim that can be defended is: "accounts that Ripple publicly declares as its escrow wallets, and that are demonstrably under one common control on the ledger."
- Ripple could create XRP escrows from other accounts in future. As of ledger 108702369 (2026-12-01) it has none: the whole ledger was searched for escrows under the same signers, on 2026-11-19 (section 6) and again on 2026-12-01 (section 8.3). An account controlled by entirely different keys could not be linked this way.
- The history trace covers the creator's tree and one step outward (accounts that moved a million XRP or more). It does not follow funds further.
- Balances and escrow counts change monthly. Re-run the scripts in `evidence/` before publishing anything. Section 8 is the re-run after the release of 2026-12-01, with the whole-ledger scan repeated in section 8.3.

## 8. After the escrow release of 2026-12-01 (added 2026-12-01)

Sections 1 to 7 describe the ledger as it was on 2026-11-18 and 2026-11-19. On the first of each month the next escrows unlock, so the wallets were read again after the December release, at validated ledger **108702369** (close time 2026-12-01 22:10:21 UTC), with the same script as before (`private-network/fetch-mainnet-escrows.js`).

**The 20 listed wallets now own 97 XRP escrows holding 30,800,000,000 XRP**, which is 30.8% of the 99,985,529,572 XRP in existence at that ledger.

| Wallet | Escrows on 2026-11-18 | XRP | Escrows on 2026-12-01 | XRP | Unlock dates |
|---|---|---|---|---|---|
| #02 | 12 | 4,000,000,000 | 10 | 3,500,000,000 | 2027-01-01 to 2027-07-01 |
| #03 | 12 | 4,000,000,000 | 10 | 3,500,000,000 | 2027-01-01 to 2027-07-01 |
| #04 | 17 | 5,000,000,000 | 17 | 5,000,000,000 | 2027-08-01 to 2028-05-01 |
| #05 | 16 | 5,000,000,000 | 16 | 5,000,000,000 | 2027-08-01 to 2028-05-01 |
| #06 | 16 | 5,000,000,000 | 16 | 5,000,000,000 | 2028-06-01 to 2029-03-01 |
| #07 | 16 | 5,000,000,000 | 16 | 5,000,000,000 | 2028-06-01 to 2029-03-01 |
| #08 | 5 | 1,500,000,000 | 6 | 1,800,000,000 | 2029-04-01 to 2029-07-01 |
| #09 | 5 | 1,600,000,000 | 6 | 2,000,000,000 | 2029-04-01 to 2029-07-01 |
| **Total** | **99** | **31,100,000,000** | **97** | **30,800,000,000** | |

The other 12 listed wallets own no escrow, as before. Every one of the 97 escrows names its own owner as the destination, and none has a `CancelAfter` or a `Condition`. One billion XRP unlocks on the first of each month from 2027-01-01 to 2029-06-01, and 800 million on 2029-07-01. The next release, 2027-01-01, is three escrows (one of wallet #02, two of wallet #03).

### 8.1. What happened on 2026-12-01

Every transaction of the 20 listed wallets between the two ledgers was read (`evidence/listed-wallet-transactions-108414177-108702369.json`). There were none before 2026-12-01.

| Time (UTC) | Transaction | What it did |
|---|---|---|
| 00:00:10 | Four `EscrowFinish`, sent by `rPw6JAdM9BGwH4y4LxJQBDybaGNhFLCspU` | Finished the four escrows that unlocked at 00:00: 300 and 200 million XRP of wallet #02, 100 and 400 million XRP of wallet #03. The sender is not a listed account; any account may finish an escrow. The XRP went to the owners |
| 18:37 | `Payment` by wallet #02, 4 signers | 300,000,000 XRP to `rBg2FuZT91C52Nny68houguJ4vt5x1o91m`, the account of section 5.3 |
| 18:39 | `Payment` by wallet #02, 4 signers | 200,000,000 XRP to wallet #08 |
| 18:43 | `Payment` by wallet #03, 4 signers | 100,000,000 XRP to wallet #08 |
| 18:45 | `Payment` by wallet #03, 4 signers | 400,000,000 XRP to wallet #09 |
| 18:52 | `EscrowCreate` by wallet #09, 4 signers | 400,000,000 XRP, to itself, unlocking 2029-07-01 |
| 18:55 | `EscrowCreate` by wallet #08, 4 signers | 300,000,000 XRP, to itself, unlocking 2029-07-01 |

So of the 1,000,000,000 XRP released, 700,000,000 was locked again and 300,000,000 left the listed accounts. The same hours also show ten incoming payments of 10 drops each from two unrelated accounts, which change nothing.

The other 20 accounts made by the same creator had no transaction at all between ledger 108424177 and ledger 108702369 (`evidence/other-family-transactions-108424177-108702369.json`).

The books of section 5.2, brought forward:

| | Escrows | XRP |
|---|---|---|
| Created | 449 | 193,300,000,060 |
| Finished | 332 | 162,500,000,000 |
| Cancelled | 20 | 60 |
| **Still open** | **97** | **30,800,000,000** |

Since January 2018, 108 billion XRP has been released and 83.8 billion locked again, so 24.2 billion has left the escrow programme in net terms: 55 - 24.2 = 30.8.

### 8.2. What was and was not checked again

- Ripple's file, `https://ripple.com/.well-known/xrp-ledger.toml`, was downloaded again on 2026-12-01. It is identical to the copy of 2026-11-18 (same SHA-256).
- The escrows, balances and transactions of the 20 listed wallets, and the transactions of the other 20 accounts of the same creator: checked, as above.
- The whole-ledger scan of section 6: repeated at the same ledger. Section 8.3 has the result.
- **Not repeated:** the reading of the explorer labels.
- The private-network tests used the copy of 2026-11-18 (`private-network/mainnet-escrows.json`, 99 escrows). That file is kept as it was; the December snapshot is `evidence/mainnet-escrows-ledger-108702369.json`.

The output of the comparison is in `evidence/escrow-update-2026-12-01.log`; the scripts are `evidence/compare-escrow-snapshots.js` and `evidence/list-wallet-transactions.js`.

### 8.3. The whole-ledger scan, repeated

Every escrow entry and every signer list was read again on 2026-12-01, from 22:17 to 23:37 UTC, in validated ledger **108702369**, the same ledger as the figures above. It took 20,245 requests to public servers, with the script of section 6. Results: `evidence/ledger-scan-108702369.json`. The two scans are compared by `evidence/compare-ledger-scans.js`; its output is in `evidence/ledger-scan-comparison-2026-12-01.log`.

| | 2026-11-19, ledger 108424176 | 2026-12-01, ledger 108702369 |
|---|---|---|
| XRP escrows in the ledger | 14,687, owned by 1,722 accounts | 14,646, owned by 1,716 accounts |
| XRP in them | 31,245,253,006 | 30,945,128,200 |
| Owned by the 20 listed wallets | 99 escrows, 31,100,000,000 XRP (99.5%) | 97 escrows, 30,800,000,000 XRP (99.5%) |
| Owned by everyone else | 14,588 escrows, 145,253,006 XRP | 14,549 escrows, 145,128,200 XRP |
| Escrows of other owners that pay a listed wallet | 0 | 0 |
| Token escrows | 1,145 | 1,145 |
| Signer lists in the ledger | 186,794 | 186,881 |
| Lists that name at least one of the eight signers | 68 | 68, the same accounts |
| Identical to the escrow wallets' list | 32 | 32 |
| Of those 32, accounts that own an XRP escrow | 8, all listed wallets | 8, all listed wallets |
| Lists that share two of the eight signers | 36 | 36 |
| Of those 36, accounts that own an XRP escrow | none | none |

- **The findings of section 6 hold at the December ledger.** The 97 escrows in the 8 listed wallets are the only XRP escrows owned by any account these signers control, and no escrow of another owner pays a listed wallet.
- The 97 escrows that the scan found in the listed wallets are the same 97 entries as in the wallet snapshot above, which was read separately.
- None of the 68 related signer lists changed between the two scans, in signers or in quorum. No account gained or lost such a list.
- Between the two scans 154 XRP escrows left the ledger and 113 appeared. For the listed wallets these are the four finished and the two created on 2026-12-01 (section 8.1). No escrow present in both scans differs in owner, destination, amount or time.
- The only other owner with more than 200,000 XRP in escrow is still `rfkXSaCZKTg1EZzec2rLDyrWHxRVJdtVXj`, with 14 conditional escrows of 10 million XRP each. Thirteen of the 14 are new since the first scan. The account is not among the 68 that name any of the eight signers. The next largest owner has 190,000 XRP in escrow.
- The limit of section 7 stands: an account controlled by entirely different keys could not be linked this way.
