#include <test/app/invariants/InvariantsBase.h>
#include <test/jtx/Account.h>
#include <test/jtx/Env.h>
#include <test/jtx/amount.h>
#include <test/jtx/batch.h>
#include <test/jtx/credentials.h>
#include <test/jtx/delegate.h>
#include <test/jtx/escrow.h>
#include <test/jtx/fee.h>
#include <test/jtx/flags.h>
#include <test/jtx/mpt.h>
#include <test/jtx/pay.h>
#include <test/jtx/sig.h>
#include <test/jtx/ter.h>
#include <test/jtx/ticket.h>

#include <xrpld/app/ledger/LedgerMaster.h>
#include <xrpld/app/ledger/OpenLedger.h>
#include <xrpld/app/main/Application.h>

#include <xrpl/basics/Slice.h>
#include <xrpl/basics/base_uint.h>
#include <xrpl/basics/chrono.h>
#include <xrpl/basics/contract.h>
#include <xrpl/beast/unit_test/suite.h>
#include <xrpl/beast/utility/Journal.h>
#include <xrpl/ledger/ApplyView.h>
#include <xrpl/ledger/Ledger.h>
#include <xrpl/ledger/OpenView.h>
#include <xrpl/ledger/ReadView.h>
#include <xrpl/ledger/Sandbox.h>
#include <xrpl/ledger/helpers/DirectoryHelpers.h>
#include <xrpl/protocol/AccountID.h>
#include <xrpl/protocol/BurnedEscrowAccounts.h>
#include <xrpl/protocol/Feature.h>
#include <xrpl/protocol/Fees.h>
#include <xrpl/protocol/Indexes.h>
#include <xrpl/protocol/Keylet.h>
#include <xrpl/protocol/LedgerFormats.h>
#include <xrpl/protocol/SField.h>
#include <xrpl/protocol/STAmount.h>
#include <xrpl/protocol/STLedgerEntry.h>
#include <xrpl/protocol/STObject.h>
#include <xrpl/protocol/STTx.h>
#include <xrpl/protocol/SeqProxy.h>
#include <xrpl/protocol/TER.h>
#include <xrpl/protocol/TxFlags.h>
#include <xrpl/protocol/TxFormats.h>
#include <xrpl/protocol/XRPAmount.h>
#include <xrpl/protocol/jss.h>
#include <xrpl/tx/ApplyContext.h>
#include <xrpl/tx/apply.h>

#include <array>
#include <chrono>
#include <cstdint>
#include <initializer_list>
#include <memory>
#include <optional>
#include <source_location>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

namespace xrpl::test {

/**
 * Tests of the EscrowBurn amendment.
 *
 * The amendment names real accounts, and no test holds their keys, so an
 * escrow owned by one of them cannot be created with an EscrowCreate signed
 * by its owner. Most cases write the owner's account root and the escrow
 * straight into a ledger instead ("planting"), then finish or cancel it from
 * an ordinary account, which the protocol allows for anyone.
 *
 * Planted state lives in the open ledger only and is lost when it closes, so
 * each case plants and then submits without closing in between. A planted
 * balance is not taken from any other account, so these cases check how a
 * transaction changes the XRP supply and not the supply itself.
 *
 * testLifecycle plants nothing but a regular key: the account is funded by a
 * Payment and its escrow is made by an EscrowCreate, and the case checks that
 * the ledger's XRP still adds up after the burn.
 *
 * The suite derives from InvariantsBase for its invariant-check harness.
 */
class EscrowBurn_test : public InvariantsBase
{
    struct EscrowSpec
    {
        AccountID owner;
        AccountID dest;
        STAmount amount;
        std::optional<NetClock::time_point> finishAfter = std::nullopt;
        std::optional<NetClock::time_point> cancelAfter = std::nullopt;
        std::optional<Slice> condition = std::nullopt;
        std::optional<Slice> bytecode = std::nullopt;
        std::optional<AccountID> sponsor = std::nullopt;
        std::uint32_t seq = 7;

        [[nodiscard]] Keylet
        key() const
        {
            return keylet::escrow(owner, SeqProxy::rawSequence(seq));
        }
    };

    // One of the accounts on the amendment's list.
    static AccountID
    burnOwner()
    {
        auto const id = parseBase58<AccountID>(std::string{"rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK"});
        if (!id)
            Throw<std::logic_error>("burnOwner: the address does not decode");
        return *id;
    }

    static std::optional<std::uint32_t>
    toField(std::optional<NetClock::time_point> const& time)
    {
        if (!time)
            return std::nullopt;
        return time->time_since_epoch().count();
    }

    // Writes the account root of a listed account. A Payment could create the
    // account as well, and testLifecycle does that. Planting keeps the other
    // cases to one open ledger each.
    static void
    plantAccount(ApplyView& view, AccountID const& id)
    {
        if (view.exists(keylet::account(id)))
            return;

        auto const sle = std::make_shared<SLE>(keylet::account(id));
        (*sle)[sfAccount] = id;
        (*sle)[sfSequence] = 1;
        (*sle)[sfBalance] = STAmount{XRPAmount{1'000'000'000}};
        view.insert(sle);
    }

    // Writes the escrow the way EscrowCreate leaves it: linked from the
    // owner's directory, from the destination's if that account exists, and
    // counted against the reserve of the owner or of the escrow's sponsor.
    static void
    plantEscrow(OpenView& base, EscrowSpec const& spec)
    {
        Sandbox view(&base, TapNone);

        plantAccount(view, spec.owner);

        auto const escrowKeylet = spec.key();
        auto const escrow = std::make_shared<SLE>(escrowKeylet);
        (*escrow)[sfAccount] = spec.owner;
        (*escrow)[sfDestination] = spec.dest;
        (*escrow)[sfAmount] = spec.amount;
        (*escrow)[sfSequence] = spec.seq;
        (*escrow)[~sfFinishAfter] = toField(spec.finishAfter);
        (*escrow)[~sfCancelAfter] = toField(spec.cancelAfter);
        (*escrow)[~sfCondition] = spec.condition;
        (*escrow)[~sfBytecode] = spec.bytecode;
        (*escrow)[~sfSponsor] = spec.sponsor;
        view.insert(escrow);

        auto const ownerPage = view.dirInsert(
            keylet::ownerDir(spec.owner), escrowKeylet, describeOwnerDir(spec.owner));
        if (!ownerPage)
            Throw<std::runtime_error>("plantEscrow: the owner directory is full");
        (*escrow)[sfOwnerNode] = *ownerPage;

        if (spec.dest != spec.owner && view.exists(keylet::account(spec.dest)))
        {
            auto const destPage = view.dirInsert(
                keylet::ownerDir(spec.dest), escrowKeylet, describeOwnerDir(spec.dest));
            if (!destPage)
                Throw<std::runtime_error>("plantEscrow: the destination directory is full");
            (*escrow)[sfDestinationNode] = *destPage;
        }

        auto const owner = view.peek(keylet::account(spec.owner));
        (*owner)[sfOwnerCount] = (*owner)[sfOwnerCount] + 1;

        // A sponsored object stays in its owner's count and is also counted
        // as sponsored there, and as sponsoring on the sponsor's account.
        if (spec.sponsor)
        {
            auto const sponsor = view.peek(keylet::account(*spec.sponsor));
            if (!sponsor)
                Throw<std::runtime_error>("plantEscrow: the sponsor account does not exist");
            (*sponsor)[sfSponsoringOwnerCount] = (*sponsor)[sfSponsoringOwnerCount] + 1;
            view.update(sponsor);

            (*owner)[sfSponsoredOwnerCount] = (*owner)[sfSponsoredOwnerCount] + 1;
        }
        view.update(owner);

        view.apply(base);
    }

    static void
    plantEscrow(jtx::Env& env, EscrowSpec const& spec)
    {
        env.app().getOpenLedger().modify([&](OpenView& view, beast::Journal) {
            plantEscrow(view, spec);
            return true;
        });
    }

    // Gives an existing account a regular key that the test holds, so that the
    // test can send transactions signed for a listed account. Nothing else
    // about the account is written by hand.
    static void
    plantRegularKey(OpenView& base, AccountID const& id, AccountID const& key)
    {
        Sandbox view(&base, TapNone);

        auto const root = view.peek(keylet::account(id));
        if (!root)
            Throw<std::runtime_error>("plantRegularKey: the account does not exist");
        (*root)[sfRegularKey] = key;
        view.update(root);

        view.apply(base);
    }

    // Adds up the XRP held by every entry of a ledger, over the entry types
    // the XRPNotCreated invariant counts. The sum equals the total in the
    // ledger's header unless XRP was created, or destroyed without being
    // taken off that total.
    static XRPAmount
    totalXrp(ReadView const& view)
    {
        XRPAmount total{0};
        for (auto const& sle : view.sles)
        {
            switch (sle->getType())
            {
                case ltACCOUNT_ROOT:
                    total += (*sle)[sfBalance].xrp();
                    break;
                case ltESCROW:
                    if (isXRP((*sle)[sfAmount]))
                        total += (*sle)[sfAmount].xrp();
                    break;
                case ltPAYCHAN:
                    total += ((*sle)[sfAmount] - (*sle)[sfBalance]).xrp();
                    break;
                case ltSPONSORSHIP:
                    if (sle->isFieldPresent(sfFeeAmount))
                        total += (*sle)[sfFeeAmount].xrp();
                    break;
                default:
                    break;
            }
        }
        return total;
    }

    // The result with which a ledger holds a transaction, or nothing if it
    // does not hold the transaction at all.
    static std::optional<TER>
    resultIn(ReadView const& view, UInt256 const& id)
    {
        if (!view.txExists(id))
            return std::nullopt;

        auto const meta = view.txRead(id).second;
        if (!meta)
            return std::nullopt;
        return TER::fromInt((*meta)[sfTransactionResult]);
    }

    // Whether an account's owner directory lists the entry.
    static bool
    inOwnerDir(ReadView const& view, AccountID const& account, Keylet const& entry)
    {
        bool found = false;
        forEachItem(view, account, [&](SLE::ConstRef sle) {
            if (sle && sle->key() == entry.key)
                found = true;
        });
        return found;
    }

    // Takes the escrow out of the ledger the way EscrowFinish does, and either
    // delivers its XRP or lets it vanish.
    static bool
    removeEscrow(ApplyView& view, EscrowSpec const& spec, bool deliver)
    {
        auto const escrow = view.peek(spec.key());
        auto const owner = view.peek(keylet::account(spec.owner));
        auto const dest = view.peek(keylet::account(spec.dest));
        if (!escrow || !owner || !dest)
            return false;

        if (!view.dirRemove(
                keylet::ownerDir(spec.owner), (*escrow)[sfOwnerNode], escrow->key(), true))
            return false;

        if (auto const page = (*escrow)[~sfDestinationNode];
            page && !view.dirRemove(keylet::ownerDir(spec.dest), *page, escrow->key(), true))
            return false;

        (*owner)[sfOwnerCount] = (*owner)[sfOwnerCount] - 1;
        view.update(owner);

        if (deliver)
        {
            (*dest)[sfBalance] = (*dest)[sfBalance] + spec.amount;
            view.update(dest);
        }

        view.erase(escrow);
        return true;
    }

    static std::uint32_t
    ownerCount(jtx::Env const& env, AccountID const& id)
    {
        auto const sle = env.le(keylet::account(id));
        return sle ? (*sle)[sfOwnerCount] : 0;
    }

    // Reads one of the sponsorship counters of an account root.
    static std::uint32_t
    sponsorCount(jtx::Env const& env, AccountID const& id, SF_UINT32 const& field)
    {
        auto const sle = env.le(keylet::account(id));
        return sle ? (*sle)[field] : 0;
    }

    static STAmount
    balance(jtx::Env const& env, AccountID const& id)
    {
        auto const sle = env.le(keylet::account(id));
        return sle ? (*sle)[sfBalance] : STAmount{};
    }

    // A time the ledger is certain to have passed, and one it will not reach.
    struct Times
    {
        NetClock::time_point past;
        NetClock::time_point future;
    };

    // Funds the given accounts and closes ledgers until `past` is behind the
    // open ledger's parent close time.
    template <class... Accounts>
    static Times
    setup(jtx::Env& env, Accounts const&... accounts)
    {
        using namespace jtx;
        using namespace std::chrono;

        env.fund(XRP(5000), accounts...);
        env.close();
        auto const past = env.now();
        env.close();
        env.close();
        return {.past = past, .future = env.now() + hours{24 * 365 * 10}};
    }

    void
    testFinishBurns(FeatureBitset features)
    {
        testcase("Finish burns a locked escrow");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);
        auto const baseFee = env.current()->fees().base;

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };
        plantEscrow(env, spec);
        BEAST_EXPECT(env.le(spec.key()));
        BEAST_EXPECT(ownerCount(env, spec.owner) == 1);

        auto const aliceBefore = env.balance(alice);
        auto const bobBefore = env.balance(bob);
        auto const bobOwnersBefore = ownerCount(env, bob.id());
        auto const ownerBefore = balance(env, spec.owner);

        // The finish time is ten years away, and it does not matter.
        env(escrow::finish(alice.id(), spec.owner, spec.seq));

        BEAST_EXPECT(!env.le(spec.key()));
        BEAST_EXPECT(ownerCount(env, spec.owner) == 0);
        BEAST_EXPECT(ownerCount(env, bob.id()) == bobOwnersBefore);

        // Nobody received the escrowed XRP.
        BEAST_EXPECT(env.balance(bob) == bobBefore);
        BEAST_EXPECT(balance(env, spec.owner) == ownerBefore);
        BEAST_EXPECT(env.balance(alice) == aliceBefore - drops(baseFee));

        // The escrow is gone, so it cannot be burned twice.
        env(escrow::finish(alice.id(), spec.owner, spec.seq), Ter(tecNO_TARGET));
    }

    void
    testSupply(FeatureBitset features)
    {
        testcase("Burn reduces the XRP supply");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        // An open ledger never reports destroyed XRP in its header, so apply
        // the transaction to a ledger that is being closed.
        auto const closed = env.app().getLedgerMaster().getClosedLedger();
        auto const next = std::make_shared<Ledger>(*closed, env.app().getTimeKeeper().closeTime());

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };
        auto const jt = env.jt(escrow::finish(alice.id(), spec.owner, spec.seq));
        auto const dropsBefore = next->header().drops;
        {
            OpenView accum(&*next);
            plantEscrow(accum, spec);

            auto const result = xrpl::apply(env.app(), accum, *jt.stx, TapNone, env.journal);
            BEAST_EXPECT(isTesSuccess(result.ter));
            BEAST_EXPECT(result.applied);

            accum.apply(*next);
        }

        BEAST_EXPECT(!next->exists(spec.key()));
        BEAST_EXPECT(next->header().drops == dropsBefore - spec.amount.xrp() - next->fees().base);
    }

    void
    testBatch(FeatureBitset features)
    {
        testcase("Burns inside a Batch reduce the XRP supply");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        auto const closed = env.app().getLedgerMaster().getClosedLedger();
        auto const next = std::make_shared<Ledger>(*closed, env.app().getTimeKeeper().closeTime());

        EscrowSpec const first{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };
        EscrowSpec const second{
            .owner = burnOwner(),
            .dest = burnOwner(),
            .amount = XRP(250),
            .finishAfter = times.future,
            .seq = 8,
        };

        // Each inner transaction runs in its own nested view, so the destroyed
        // XRP has to travel through two views to reach the ledger header.
        auto const seq = env.seq(alice);
        auto const batchFee = batch::calcBatchFee(env, 0, 2);
        auto const jt = env.jt(
            batch::outer(alice, seq, batchFee, tfAllOrNothing),
            batch::Inner(escrow::finish(alice.id(), first.owner, first.seq), seq + 1),
            batch::Inner(escrow::finish(alice.id(), second.owner, second.seq), seq + 2));
        auto const dropsBefore = next->header().drops;
        {
            OpenView accum(&*next);
            plantEscrow(accum, first);
            plantEscrow(accum, second);

            BEAST_EXPECT(
                applyTransaction(env.app(), accum, *jt.stx, true, TapNone, env.journal) ==
                ApplyTransactionResult::Success);

            accum.apply(*next);
        }

        BEAST_EXPECT(!next->exists(first.key()));
        BEAST_EXPECT(!next->exists(second.key()));
        BEAST_EXPECT(
            next->header().drops ==
            dropsBefore - first.amount.xrp() - second.amount.xrp() - batchFee);
    }

    void
    testBatchSigners(FeatureBitset features)
    {
        testcase("Burns in a Batch signed by two accounts");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        auto const closed = env.app().getLedgerMaster().getClosedLedger();
        auto const next = std::make_shared<Ledger>(*closed, env.app().getTimeKeeper().closeTime());

        EscrowSpec const first{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };
        EscrowSpec const second{
            .owner = burnOwner(),
            .dest = burnOwner(),
            .amount = XRP(250),
            .finishAfter = times.future,
            .seq = 8,
        };

        // The inner transactions come from two accounts, so the second one
        // signs the batch as well. Who submits a finish is irrelevant to a
        // burn, and that must hold here too.
        auto const aliceSeq = env.seq(alice);
        auto const bobSeq = env.seq(bob);
        auto const batchFee = batch::calcBatchFee(env, 1, 2);
        auto const jt = env.jt(
            batch::outer(alice, aliceSeq, batchFee, tfAllOrNothing),
            batch::Inner(escrow::finish(alice.id(), first.owner, first.seq), aliceSeq + 1),
            batch::Inner(escrow::finish(bob.id(), second.owner, second.seq), bobSeq),
            batch::Sig(bob));
        auto const dropsBefore = next->header().drops;
        {
            OpenView accum(&*next);
            plantEscrow(accum, first);
            plantEscrow(accum, second);

            BEAST_EXPECT(
                applyTransaction(env.app(), accum, *jt.stx, true, TapNone, env.journal) ==
                ApplyTransactionResult::Success);

            accum.apply(*next);
        }

        BEAST_EXPECT(!next->exists(first.key()));
        BEAST_EXPECT(!next->exists(second.key()));
        BEAST_EXPECT(
            next->header().drops ==
            dropsBefore - first.amount.xrp() - second.amount.xrp() - batchFee);
    }

    void
    testBatchRollback(FeatureBitset features)
    {
        testcase("A Batch that fails takes its burn back");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        auto const closed = env.app().getLedgerMaster().getClosedLedger();
        auto const closeTime = env.app().getTimeKeeper().closeTime();

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };

        // The first inner transaction burns the escrow. The second names an
        // escrow that does not exist and fails.
        auto const seq = env.seq(alice);
        auto const batchFee = batch::calcBatchFee(env, 0, 2);
        auto const makeBatch = [&](std::uint32_t mode) {
            return env.jt(
                batch::outer(alice, seq, batchFee, mode),
                batch::Inner(escrow::finish(alice.id(), spec.owner, spec.seq), seq + 1),
                batch::Inner(escrow::finish(alice.id(), spec.owner, spec.seq + 1), seq + 2));
        };

        // Applied one by one, the two leave their results in the ledger. This
        // shows what each does on its own: the first does burn the escrow.
        {
            auto const next = std::make_shared<Ledger>(*closed, closeTime);
            auto const jt = makeBatch(tfIndependent);
            auto const ids = jt.stx->getBatchTransactionIDs();
            auto const dropsBefore = next->header().drops;
            {
                OpenView accum(&*next);
                plantEscrow(accum, spec);

                BEAST_EXPECT(
                    applyTransaction(env.app(), accum, *jt.stx, true, TapNone, env.journal) ==
                    ApplyTransactionResult::Success);
                if (BEAST_EXPECT(ids.size() == 2))
                {
                    BEAST_EXPECT(resultIn(accum, ids[0]) == TER{tesSUCCESS});
                    BEAST_EXPECT(resultIn(accum, ids[1]) == TER{tecNO_TARGET});
                }

                accum.apply(*next);
            }

            BEAST_EXPECT(!next->exists(spec.key()));
            BEAST_EXPECT(next->header().drops == dropsBefore - spec.amount.xrp() - batchFee);
        }

        // All or nothing, the same two transactions must leave nothing behind:
        // the XRP the first one destroyed has to come back.
        {
            auto const next = std::make_shared<Ledger>(*closed, closeTime);
            auto const jt = makeBatch(tfAllOrNothing);
            auto const ids = jt.stx->getBatchTransactionIDs();
            auto const dropsBefore = next->header().drops;
            {
                OpenView accum(&*next);
                plantEscrow(accum, spec);

                BEAST_EXPECT(
                    applyTransaction(env.app(), accum, *jt.stx, true, TapNone, env.journal) ==
                    ApplyTransactionResult::Success);
                for (auto const& id : ids)
                    BEAST_EXPECT(!accum.txExists(id));

                accum.apply(*next);
            }

            BEAST_EXPECT(next->exists(spec.key()));
            auto const owner = next->read(keylet::account(spec.owner));
            BEAST_EXPECT(owner && (*owner)[sfOwnerCount] == 1);
            BEAST_EXPECT(next->header().drops == dropsBefore - batchFee);
        }
    }

    void
    testBatchExpiredCredential(FeatureBitset features)
    {
        testcase("A Batch with an expired credential on a burn");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        Account const zelda{"zelda"};
        auto const times = setup(env, alice, bob, zelda);

        // Accepted while it is valid, and expired four closes later.
        char const credType[] = "abcde";
        auto create = credentials::create(alice, zelda, credType);
        std::uint32_t const expiration =
            env.current()->header().parentCloseTime.time_since_epoch().count() + 25;
        create[sfExpiration.jsonName] = expiration;
        env(create);
        env(credentials::accept(alice, zelda, credType));
        env.close();
        auto const jv = credentials::ledgerEntry(env, alice, zelda, credType);
        std::string const credIdx = jv[jss::result][jss::index].asString();
        env.close();
        env.close();
        env.close();
        auto const credKey = credentials::keylet(alice, zelda, credType);

        auto const closed = env.app().getLedgerMaster().getClosedLedger();
        auto const closeTime = env.app().getTimeKeeper().closeTime();
        BEAST_EXPECT(closed->exists(credKey));

        EscrowSpec const first{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };
        EscrowSpec const second{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(250),
            .finishAfter = times.future,
            .seq = 8,
        };

        // The first inner transaction burns an escrow. The second would burn
        // another, but names the expired credential.
        auto withCredential = escrow::finish(alice.id(), second.owner, second.seq);
        withCredential[sfCredentialIDs.jsonName].append(credIdx);
        auto const seq = env.seq(alice);
        auto const batchFee = batch::calcBatchFee(env, 0, 2);
        auto const makeBatch = [&](std::uint32_t mode) {
            return env.jt(
                batch::outer(alice, seq, batchFee, mode),
                batch::Inner(escrow::finish(alice.id(), first.owner, first.seq), seq + 1),
                batch::Inner(withCredential, seq + 2));
        };

        // Applied one by one: the first burns, the second is refused, and the
        // refusal removes the expired credential as it does outside a Batch.
        {
            auto const next = std::make_shared<Ledger>(*closed, closeTime);
            auto const jt = makeBatch(tfIndependent);
            auto const ids = jt.stx->getBatchTransactionIDs();
            auto const dropsBefore = next->header().drops;
            {
                OpenView accum(&*next);
                plantEscrow(accum, first);
                plantEscrow(accum, second);

                BEAST_EXPECT(
                    applyTransaction(env.app(), accum, *jt.stx, true, TapNone, env.journal) ==
                    ApplyTransactionResult::Success);
                if (BEAST_EXPECT(ids.size() == 2))
                {
                    BEAST_EXPECT(resultIn(accum, ids[0]) == TER{tesSUCCESS});
                    BEAST_EXPECT(resultIn(accum, ids[1]) == TER{tecEXPIRED});
                }

                accum.apply(*next);
            }

            BEAST_EXPECT(!next->exists(first.key()));
            BEAST_EXPECT(next->exists(second.key()));
            BEAST_EXPECT(!next->exists(credKey));
            BEAST_EXPECT(next->header().drops == dropsBefore - first.amount.xrp() - batchFee);
        }

        // All or nothing: the refusal undoes the whole Batch. Both escrows
        // stay, no XRP beyond the fee is destroyed, and the removal of the
        // credential is undone with the rest.
        {
            auto const next = std::make_shared<Ledger>(*closed, closeTime);
            auto const jt = makeBatch(tfAllOrNothing);
            auto const ids = jt.stx->getBatchTransactionIDs();
            auto const dropsBefore = next->header().drops;
            {
                OpenView accum(&*next);
                plantEscrow(accum, first);
                plantEscrow(accum, second);

                BEAST_EXPECT(
                    applyTransaction(env.app(), accum, *jt.stx, true, TapNone, env.journal) ==
                    ApplyTransactionResult::Success);
                for (auto const& id : ids)
                    BEAST_EXPECT(!accum.txExists(id));

                accum.apply(*next);
            }

            BEAST_EXPECT(next->exists(first.key()));
            BEAST_EXPECT(next->exists(second.key()));
            BEAST_EXPECT(next->exists(credKey));
            auto const owner = next->read(keylet::account(first.owner));
            BEAST_EXPECT(owner && (*owner)[sfOwnerCount] == 2);
            BEAST_EXPECT(next->header().drops == dropsBefore - batchFee);
        }
    }

    void
    testLifecycle(FeatureBitset features)
    {
        testcase("An escrow made by EscrowCreate is burned and the supply adds up");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        // Stands in for the key the owner of a listed account signs with.
        Account const key{"listedKey"};
        auto const times = setup(env, alice, bob);

        AccountID const listed = burnOwner();
        STAmount const funded = XRP(2000);
        STAmount const escrowed = XRP(500);

        // The account comes into being the ordinary way, by a payment to it.
        env(pay(alice.id(), listed, funded));
        env.close();

        auto const closed = env.app().getLedgerMaster().getClosedLedger();
        auto const next = std::make_shared<Ledger>(*closed, env.app().getTimeKeeper().closeTime());
        BEAST_EXPECT(totalXrp(*closed) == closed->header().drops);

        auto const rootBefore = closed->read(keylet::account(listed));
        if (!BEAST_EXPECT(rootBefore))
            return;
        std::uint32_t const escrowSeq = (*rootBefore)[sfSequence];
        auto const escrowKey = keylet::escrow(listed, SeqProxy::rawSequence(escrowSeq));

        auto const baseFee = next->fees().base;
        // The owner pays for its EscrowCreate, and nothing after that.
        auto const ownerLeft = funded.xrp() - escrowed.xrp() - baseFee;
        auto const create = env.jt(
            escrow::create(listed, bob.id(), escrowed),
            escrow::kFinishTime(times.future),
            Sig(key));
        auto const finish = env.jt(escrow::finish(alice.id(), listed, escrowSeq));
        auto const dropsBefore = next->header().drops;
        {
            OpenView accum(&*next);
            plantRegularKey(accum, listed, key.id());

            auto const created = xrpl::apply(env.app(), accum, *create.stx, TapNone, env.journal);
            BEAST_EXPECT(isTesSuccess(created.ter));
            BEAST_EXPECT(created.applied);

            // EscrowCreate took the XRP from the owner, counted the escrow
            // against its reserve and listed it with the destination.
            auto const escrow = accum.read(escrowKey);
            BEAST_EXPECT(escrow && escrow->isFieldPresent(sfDestinationNode));
            auto const root = accum.read(keylet::account(listed));
            BEAST_EXPECT(root && (*root)[sfOwnerCount] == 1);
            BEAST_EXPECT(root && (*root)[sfBalance].xrp() == ownerLeft);

            // Ten years before its finish time, by an account that has nothing
            // to do with it.
            auto const burned = xrpl::apply(env.app(), accum, *finish.stx, TapNone, env.journal);
            BEAST_EXPECT(isTesSuccess(burned.ter));
            BEAST_EXPECT(burned.applied);

            accum.apply(*next);
        }

        BEAST_EXPECT(!next->exists(escrowKey));
        auto const rootAfter = next->read(keylet::account(listed));
        BEAST_EXPECT(rootAfter && (*rootAfter)[sfOwnerCount] == 0);
        BEAST_EXPECT(rootAfter && (*rootAfter)[sfBalance].xrp() == ownerLeft);

        // The escrowed XRP and the two fees left the supply, and what the
        // ledger's entries hold is exactly what its header says exists.
        BEAST_EXPECT(next->header().drops == dropsBefore - escrowed.xrp() - baseFee - baseFee);
        BEAST_EXPECT(totalXrp(*next) == next->header().drops);
    }

    // Plants a token escrow of a listed owner that is still locked, and
    // finishes it. Only the burn path ignores the lock, and it must not take a
    // token escrow, so the ordinary finish has to answer and refuse.
    void
    expectTokenEscrowKept(jtx::Env& env, jtx::Account const& finisher, EscrowSpec const& spec)
    {
        using namespace jtx;

        auto const closed = env.app().getLedgerMaster().getClosedLedger();
        auto const next = std::make_shared<Ledger>(*closed, env.app().getTimeKeeper().closeTime());

        auto const jt = env.jt(escrow::finish(finisher.id(), spec.owner, spec.seq));
        auto const dropsBefore = next->header().drops;
        {
            OpenView accum(&*next);
            plantEscrow(accum, spec);

            // Refused with the fee charged, and nothing else.
            auto const result = xrpl::apply(env.app(), accum, *jt.stx, TapNone, env.journal);
            BEAST_EXPECT(result.ter == tecNO_PERMISSION);
            BEAST_EXPECT(result.applied);

            accum.apply(*next);
        }

        BEAST_EXPECT(next->exists(spec.key()));
        BEAST_EXPECT(next->header().drops == dropsBefore - next->fees().base);
    }

    void
    testTokenEscrow(FeatureBitset features)
    {
        testcase("A listed owner's token escrow is not a burn target");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        Account const gw{"gateway"};
        auto const times = setup(env, alice, bob, gw);

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = gw["USD"](100),
            .finishAfter = times.future,
        };
        expectTokenEscrowKept(env, alice, spec);
    }

    void
    testMPTEscrow(FeatureBitset features)
    {
        testcase("A listed owner's MPT escrow is not a burn target");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        Account const gw{"gateway"};
        auto const times = setup(env, alice, bob, gw);

        // Without an issuance the finish fails before it reaches the point
        // where a burn is decided, whatever that decision would be.
        MPTTester mptGw(env, gw, kMptInitNoFund);
        mptGw.create({.flags = tfMPTCanEscrow | tfMPTCanTransfer});
        env.close();

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = mptGw["MPT"](100),
            .finishAfter = times.future,
        };
        expectTokenEscrowKept(env, alice, spec);
    }

    void
    testDestination(FeatureBitset features)
    {
        using namespace jtx;

        {
            testcase("Deposit Authorization does not block a burn");

            Env env(*this, features);
            Account const alice{"alice"};
            Account const bob{"bob"};
            Account const carol{"carol"};
            auto const times = setup(env, alice, bob, carol);

            // An ordinary, by now unlocked, escrow to the same destination,
            // for contrast.
            auto const carolSeq = env.seq(carol);
            env(escrow::create(carol, bob, XRP(100)),
                escrow::kFinishTime(env.now() + std::chrono::seconds{1}));
            env(fset(bob, asfDepositAuth));
            env.close();
            env.close();

            EscrowSpec const spec{
                .owner = burnOwner(),
                .dest = bob.id(),
                .amount = XRP(1000),
                .finishAfter = times.future,
            };
            plantEscrow(env, spec);

            auto const bobBefore = env.balance(bob);
            env(escrow::finish(alice, carol, carolSeq), Ter(tecNO_PERMISSION));
            env(escrow::finish(alice.id(), spec.owner, spec.seq));
            BEAST_EXPECT(!env.le(spec.key()));
            BEAST_EXPECT(env.balance(bob) == bobBefore);
        }

        {
            testcase("A burn needs no destination account");

            Env env(*this, features);
            Account const alice{"alice"};
            Account const ghost{"ghost"};
            auto const times = setup(env, alice);

            EscrowSpec const spec{
                .owner = burnOwner(),
                .dest = ghost.id(),
                .amount = XRP(1000),
                .finishAfter = times.future,
            };
            plantEscrow(env, spec);

            env(escrow::finish(alice.id(), spec.owner, spec.seq));
            BEAST_EXPECT(!env.le(spec.key()));
            BEAST_EXPECT(!env.le(keylet::account(ghost.id())));
        }
    }

    void
    testCancel(FeatureBitset features)
    {
        testcase("Cancel is refused, finish ignores the cancel time");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        // Past its cancel time: an ordinary escrow could now only be
        // cancelled, which would return the XRP to its owner. The cancel time
        // is later than the finish time, as EscrowCreate requires.
        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.past,
            .cancelAfter = times.past + std::chrono::seconds{1},
        };
        plantEscrow(env, spec);

        auto const ownerBefore = balance(env, spec.owner);
        auto const bobBefore = env.balance(bob);

        env(escrow::cancel(alice.id(), spec.owner, spec.seq), Ter(tecNO_PERMISSION));
        BEAST_EXPECT(env.le(spec.key()));
        BEAST_EXPECT(balance(env, spec.owner) == ownerBefore);

        env(escrow::finish(alice.id(), spec.owner, spec.seq));
        BEAST_EXPECT(!env.le(spec.key()));
        BEAST_EXPECT(balance(env, spec.owner) == ownerBefore);
        BEAST_EXPECT(env.balance(bob) == bobBefore);
    }

    void
    testUnlocked(FeatureBitset features)
    {
        testcase("An unlocked escrow is burned too");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.past,
        };
        plantEscrow(env, spec);

        auto const bobBefore = env.balance(bob);
        env(escrow::finish(alice.id(), spec.owner, spec.seq));
        BEAST_EXPECT(!env.le(spec.key()));
        BEAST_EXPECT(env.balance(bob) == bobBefore);
    }

    void
    testCondition(FeatureBitset features)
    {
        testcase("A crypto-condition still has to be fulfilled");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);
        auto const baseFee = env.current()->fees().base;

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
            .condition = makeSlice(escrow::kCb1),
        };
        plantEscrow(env, spec);

        env(escrow::finish(alice.id(), spec.owner, spec.seq), Ter(tecCRYPTOCONDITION_ERROR));
        BEAST_EXPECT(env.le(spec.key()));

        auto const bobBefore = env.balance(bob);
        env(escrow::finish(alice.id(), spec.owner, spec.seq),
            escrow::kCondition(escrow::kCb1),
            escrow::kFulfillment(escrow::kFb1),
            Fee(baseFee * 150));
        BEAST_EXPECT(!env.le(spec.key()));
        BEAST_EXPECT(env.balance(bob) == bobBefore);
    }

    void
    testCredentials(FeatureBitset features)
    {
        testcase("Credentials on a burn are checked as on any finish");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        Account const zelda{"zelda"};
        auto const times = setup(env, alice, bob, zelda);

        char const credType[] = "abcde";
        env(credentials::create(alice, zelda, credType));
        env.close();
        auto const jv = credentials::ledgerEntry(env, alice, zelda, credType);
        std::string const credIdx = jv[jss::result][jss::index].asString();

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };
        plantEscrow(env, spec);

        // A burn has no use for credentials, but a transaction that lists
        // one the sender has not accepted is refused whatever it does.
        env(escrow::finish(alice.id(), spec.owner, spec.seq),
            credentials::Ids({credIdx}),
            Ter(tecBAD_CREDENTIALS));
        BEAST_EXPECT(env.le(spec.key()));

        env(credentials::accept(alice, zelda, credType));
        auto const bobBefore = env.balance(bob);
        env(escrow::finish(alice.id(), spec.owner, spec.seq), credentials::Ids({credIdx}));
        BEAST_EXPECT(!env.le(spec.key()));
        BEAST_EXPECT(env.balance(bob) == bobBefore);
    }

    void
    testExpiredCredential(FeatureBitset features)
    {
        testcase("An expired credential stops a burn");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        Account const zelda{"zelda"};
        auto const times = setup(env, alice, bob, zelda);
        auto const baseFee = env.current()->fees().base;

        // Accepted while it is valid. Each close moves the clock by ten
        // seconds, so it has expired by the time of the finish.
        char const credType[] = "abcde";
        auto create = credentials::create(alice, zelda, credType);
        std::uint32_t const expiration =
            env.current()->header().parentCloseTime.time_since_epoch().count() + 25;
        create[sfExpiration.jsonName] = expiration;
        env(create);
        env(credentials::accept(alice, zelda, credType));
        env.close();
        auto const jv = credentials::ledgerEntry(env, alice, zelda, credType);
        std::string const credIdx = jv[jss::result][jss::index].asString();
        env.close();
        env.close();
        env.close();

        auto const credKey = credentials::keylet(alice, zelda, credType);
        BEAST_EXPECT(env.le(credKey));

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };

        // First on a ledger that is being closed, where the supply and the
        // directories can be read exactly.
        {
            auto const closed = env.app().getLedgerMaster().getClosedLedger();
            auto const next =
                std::make_shared<Ledger>(*closed, env.app().getTimeKeeper().closeTime());
            auto const jt = env.jt(
                escrow::finish(alice.id(), spec.owner, spec.seq), credentials::Ids({credIdx}));
            auto const dropsBefore = next->header().drops;
            {
                OpenView accum(&*next);
                plantEscrow(accum, spec);

                auto const result = xrpl::apply(env.app(), accum, *jt.stx, TapNone, env.journal);
                BEAST_EXPECT(result.ter == tecEXPIRED);
                BEAST_EXPECT(result.applied);

                accum.apply(*next);
            }

            // The escrow is where it was, in the ledger and in both
            // directories, and only the fee left the supply.
            BEAST_EXPECT(next->exists(spec.key()));
            BEAST_EXPECT(inOwnerDir(*next, spec.owner, spec.key()));
            BEAST_EXPECT(inOwnerDir(*next, spec.dest, spec.key()));
            auto const owner = next->read(keylet::account(spec.owner));
            BEAST_EXPECT(owner && (*owner)[sfOwnerCount] == 1);
            BEAST_EXPECT(!next->exists(credKey));
            BEAST_EXPECT(next->header().drops == dropsBefore - baseFee);
        }

        plantEscrow(env, spec);

        // The crypto-condition is checked before the credential. A finish
        // that fails it is refused for that reason, and the expired
        // credential is not looked at, so it stays in the ledger.
        EscrowSpec const conditional{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(250),
            .finishAfter = times.future,
            .condition = makeSlice(escrow::kCb1),
            .seq = 8,
        };
        plantEscrow(env, conditional);
        env(escrow::finish(alice.id(), conditional.owner, conditional.seq),
            credentials::Ids({credIdx}),
            Ter(tecCRYPTOCONDITION_ERROR));
        BEAST_EXPECT(env.le(conditional.key()));
        BEAST_EXPECT(env.le(credKey));

        // An ordinary finish finds the expired credential while it checks the
        // destination's deposit authorization. A burn skips that check and
        // must refuse all the same: the escrow stays, the fee is charged, and
        // the expired credential is removed as by any other transaction.
        auto const aliceBefore = env.balance(alice);
        auto const ownerBefore = balance(env, spec.owner);
        env(escrow::finish(alice.id(), spec.owner, spec.seq),
            credentials::Ids({credIdx}),
            Ter(tecEXPIRED));
        BEAST_EXPECT(env.le(spec.key()));
        BEAST_EXPECT(ownerCount(env, spec.owner) == 2);
        BEAST_EXPECT(balance(env, spec.owner) == ownerBefore);
        BEAST_EXPECT(env.balance(alice) == aliceBefore - drops(baseFee));
        BEAST_EXPECT(!env.le(credKey));

        // The credential was never needed, so the same finish without it burns
        // the escrow.
        auto const bobBefore = env.balance(bob);
        env(escrow::finish(alice.id(), spec.owner, spec.seq));
        BEAST_EXPECT(!env.le(spec.key()));
        BEAST_EXPECT(env.balance(bob) == bobBefore);
    }

    void
    testTicketAndDelegate(FeatureBitset features)
    {
        testcase("A burn sent with a ticket, and one sent by a delegate");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        Account const carol{"carol"};
        auto const times = setup(env, alice, bob, carol);
        auto const baseFee = env.current()->fees().base;

        std::uint32_t const ticketSeq = env.seq(alice) + 1;
        env(ticket::create(alice, 1));
        env(delegate::set(alice, carol, {"EscrowFinish"}));
        env.close();

        EscrowSpec const first{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
        };
        EscrowSpec const second{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(250),
            .finishAfter = times.future,
            .seq = 8,
        };
        plantEscrow(env, first);
        plantEscrow(env, second);
        auto const bobBefore = env.balance(bob);

        // The ticket is used up like any other. That is the sender's own
        // object count, and has nothing to do with the escrow's owner.
        auto const aliceOwners = ownerCount(env, alice.id());
        env(escrow::finish(alice.id(), first.owner, first.seq), ticket::Use(ticketSeq));
        BEAST_EXPECT(!env.le(first.key()));
        BEAST_EXPECT(ownerCount(env, alice.id()) == aliceOwners - 1);
        BEAST_EXPECT(ownerCount(env, burnOwner()) == 1);

        // Carol sends the finish on alice's behalf. Between them they pay the
        // fee and nothing else, and nobody receives the escrowed XRP.
        auto const paidBefore = env.balance(alice) + env.balance(carol);
        env(escrow::finish(alice.id(), second.owner, second.seq), delegate::As(carol));
        BEAST_EXPECT(!env.le(second.key()));
        BEAST_EXPECT(env.balance(alice) + env.balance(carol) == paidBefore - drops(baseFee));
        BEAST_EXPECT(ownerCount(env, burnOwner()) == 0);
        BEAST_EXPECT(env.balance(bob) == bobBefore);
    }

    void
    testBytecode(FeatureBitset features)
    {
        testcase("A burn does not run a release function");

        using namespace jtx;

        Env env(*this, features);
        // The gas settings reach the ledger with the first fee vote, which
        // happens at a flag ledger.
        for (auto i = env.current()->seq(); i <= 257; ++i)
            env.close();

        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        // Nothing in this build can run a release function, so an ordinary
        // escrow that carries one cannot be finished at all. The content
        // does not matter here. EscrowCreate gives such an escrow a cancel
        // time, so this one has it too.
        static constexpr std::array<std::uint8_t, 64> kCode{0x00, 0x61, 0x73, 0x6D, 0x01};
        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
            .cancelAfter = times.future + std::chrono::seconds{1},
            .bytecode = makeSlice(kCode),
        };
        plantEscrow(env, spec);

        // Naming the gas is required of every finish of such an escrow, and
        // is checked before the burn.
        env(escrow::finish(alice.id(), spec.owner, spec.seq), Ter(tefBYTECODE_NOT_INCLUDED));
        BEAST_EXPECT(env.le(spec.key()));

        std::uint64_t const gas = 100;
        auto const& fees = env.current()->fees();
        auto const fee =
            fees.base + ((gas * fees.gasPrice) + microDropsPerDrop - 1) / microDropsPerDrop;

        // So is the voted limit on the gas, although a burn runs nothing: an
        // allowance above it is refused and the escrow stays.
        if (BEAST_EXPECT(fees.gasLimit > 0 && fees.gasLimit < kMaxGasLimit))
        {
            std::uint64_t const over = std::uint64_t{fees.gasLimit} + 1;
            auto const overFee =
                fees.base + ((over * fees.gasPrice) + microDropsPerDrop - 1) / microDropsPerDrop;
            env(escrow::finish(alice.id(), spec.owner, spec.seq),
                escrow::Gas(static_cast<std::uint32_t>(over)),
                Fee(overFee),
                Ter(tefEXCEEDS_LIMIT));
            BEAST_EXPECT(env.le(spec.key()));
        }

        auto const bobBefore = env.balance(bob);
        auto const countBefore = ownerCount(env, spec.owner);
        env(escrow::finish(alice.id(), spec.owner, spec.seq),
            escrow::Gas(static_cast<std::uint32_t>(gas)),
            Fee(fee));
        BEAST_EXPECT(!env.le(spec.key()));
        BEAST_EXPECT(env.balance(bob) == bobBefore);
        BEAST_EXPECT(ownerCount(env, spec.owner) == countBefore - 1);
    }

    void
    testSponsored(FeatureBitset features)
    {
        testcase("A burn releases the reserve of a sponsored escrow");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        Account const sponsor{"sponsor"};
        auto const times = setup(env, alice, bob, sponsor);
        auto const baseFee = env.current()->fees().base;

        EscrowSpec const spec{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
            .sponsor = sponsor.id(),
        };
        plantEscrow(env, spec);
        auto const planted = env.le(spec.key());
        BEAST_EXPECT(planted && planted->getAccountID(sfSponsor) == sponsor.id());
        BEAST_EXPECT(ownerCount(env, spec.owner) == 1);
        BEAST_EXPECT(sponsorCount(env, spec.owner, sfSponsoredOwnerCount) == 1);
        BEAST_EXPECT(sponsorCount(env, sponsor.id(), sfSponsoringOwnerCount) == 1);

        auto const aliceBefore = env.balance(alice);
        auto const bobBefore = env.balance(bob);
        auto const sponsorBefore = env.balance(sponsor);
        auto const sponsorOwnersBefore = ownerCount(env, sponsor.id());
        auto const ownerBefore = balance(env, spec.owner);

        env(escrow::finish(alice.id(), spec.owner, spec.seq));

        BEAST_EXPECT(!env.le(spec.key()));

        // The reserve is released on both accounts, as in an ordinary finish.
        BEAST_EXPECT(ownerCount(env, spec.owner) == 0);
        BEAST_EXPECT(sponsorCount(env, spec.owner, sfSponsoredOwnerCount) == 0);
        BEAST_EXPECT(sponsorCount(env, sponsor.id(), sfSponsoringOwnerCount) == 0);
        BEAST_EXPECT(ownerCount(env, sponsor.id()) == sponsorOwnersBefore);

        // The sponsor covered the reserve only, and receives none of the XRP.
        BEAST_EXPECT(env.balance(sponsor) == sponsorBefore);
        BEAST_EXPECT(env.balance(bob) == bobBefore);
        BEAST_EXPECT(balance(env, spec.owner) == ownerBefore);
        BEAST_EXPECT(env.balance(alice) == aliceBefore - drops(baseFee));
    }

    void
    testOtherEscrows(FeatureBitset features)
    {
        testcase("Other escrows are untouched");

        using namespace jtx;
        using namespace std::chrono;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        // Ordinary escrows: one still locked, one unlocked, one cancellable.
        auto const lockedSeq = env.seq(alice);
        env(escrow::create(alice, bob, XRP(100)), escrow::kFinishTime(times.future));
        auto const unlockedSeq = env.seq(alice);
        env(escrow::create(alice, bob, XRP(200)), escrow::kFinishTime(env.now() + 1s));
        auto const cancellableSeq = env.seq(alice);
        env(escrow::create(alice, bob, XRP(300)),
            escrow::kFinishTime(env.now() + 1s),
            escrow::kCancelTime(env.now() + 2s));
        env.close();
        env.close();

        auto const bobBefore = env.balance(bob);
        env(escrow::finish(bob, alice, lockedSeq), Ter(tecNO_PERMISSION));
        env(escrow::finish(bob, alice, unlockedSeq));
        BEAST_EXPECT(
            env.balance(bob) == bobBefore + XRP(200) - drops(env.current()->fees().base * 2));

        auto const aliceBefore = env.balance(alice);
        env(escrow::cancel(bob, alice, cancellableSeq));
        BEAST_EXPECT(env.balance(alice) == aliceBefore + XRP(300));

        // Only the owner is matched. An escrow that merely pays a listed
        // account is delivered as before.
        AccountID const listed = burnOwner();
        env.app().getOpenLedger().modify([&](OpenView& base, beast::Journal) {
            Sandbox view(&base, TapNone);
            plantAccount(view, listed);
            view.apply(base);
            return true;
        });
        auto const listedBefore = balance(env, listed);
        auto const toListedSeq = env.seq(alice);
        env(escrow::create(alice.id(), listed, XRP(400)),
            escrow::kCondition(escrow::kCb1),
            escrow::kCancelTime(times.future));
        env(escrow::finish(bob.id(), alice.id(), toListedSeq),
            escrow::kCondition(escrow::kCb1),
            escrow::kFulfillment(escrow::kFb1),
            Fee(env.current()->fees().base * 150));
        BEAST_EXPECT(balance(env, listed) == listedBefore + XRP(400));
    }

    void
    testDisabled(FeatureBitset features)
    {
        testcase("Without the amendment a listed owner's escrow is ordinary");

        using namespace jtx;

        Env env(*this, features);
        Account const alice{"alice"};
        Account const bob{"bob"};
        auto const times = setup(env, alice, bob);

        EscrowSpec const locked{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(1000),
            .finishAfter = times.future,
            .seq = 7,
        };
        EscrowSpec const unlocked{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(2000),
            .finishAfter = times.past,
            .seq = 8,
        };
        EscrowSpec const cancellable{
            .owner = burnOwner(),
            .dest = bob.id(),
            .amount = XRP(3000),
            .finishAfter = times.past,
            .cancelAfter = times.past + std::chrono::seconds{1},
            .seq = 9,
        };
        plantEscrow(env, locked);
        plantEscrow(env, unlocked);
        plantEscrow(env, cancellable);
        BEAST_EXPECT(ownerCount(env, burnOwner()) == 3);

        env(escrow::finish(alice.id(), locked.owner, locked.seq), Ter(tecNO_PERMISSION));
        BEAST_EXPECT(env.le(locked.key()));

        auto const bobBefore = env.balance(bob);
        env(escrow::finish(alice.id(), unlocked.owner, unlocked.seq));
        BEAST_EXPECT(!env.le(unlocked.key()));
        BEAST_EXPECT(env.balance(bob) == bobBefore + XRP(2000));

        auto const ownerBefore = balance(env, burnOwner());
        env(escrow::finish(alice.id(), cancellable.owner, cancellable.seq), Ter(tecNO_PERMISSION));
        env(escrow::cancel(alice.id(), cancellable.owner, cancellable.seq));
        BEAST_EXPECT(!env.le(cancellable.key()));
        BEAST_EXPECT(balance(env, burnOwner()) == ownerBefore + XRP(3000));
        BEAST_EXPECT(ownerCount(env, burnOwner()) == 1);
    }

    void
    testInvariant()
    {
        testcase("XRPNotCreated allows the burn and nothing else");

        using namespace jtx;

        FeatureBitset const all{testableAmendments()};

        struct Case
        {
            FeatureBitset features;
            TxType type;
            bool listedOwner;
            // Whether the simulated transaction pays the destination or lets
            // the escrowed XRP vanish.
            bool deliver;
            // Empty when the invariants are expected to pass.
            std::string log;
            // The result the simulated transaction ends with.
            TER result = tesSUCCESS;
        };

        std::string const destroyed = "XRP net change of -1000000000 doesn't match fee 0";
        std::string const notDestroyed =
            "XRP net change of 0 doesn't match fee 0 plus burned escrow XRP 1000000000";
        std::string const wrongType =
            "burn-target escrow holding 1000000000 drops was removed by "
            "a transaction other than a successful EscrowFinish";

        std::vector<Case> const cases = {
            // The one destruction the amendment permits.
            {
                .features = all,
                .type = ttESCROW_FINISH,
                .listedOwner = true,
                .deliver = false,
                .log = "",
            },
            // A burn target must not be delivered.
            {
                .features = all,
                .type = ttESCROW_FINISH,
                .listedOwner = true,
                .deliver = true,
                .log = notDestroyed,
            },
            // No other transaction may remove a burn target, whether it
            // destroys the XRP or hands it to someone.
            {
                .features = all,
                .type = ttESCROW_CANCEL,
                .listedOwner = true,
                .deliver = false,
                .log = wrongType,
            },
            {
                .features = all,
                .type = ttESCROW_CANCEL,
                .listedOwner = true,
                .deliver = true,
                .log = wrongType,
            },
            // Nor may an EscrowFinish that failed, whatever became of the
            // XRP. A failed transaction's changes are discarded before the
            // check runs, so this guards against a later defect.
            {
                .features = all,
                .type = ttESCROW_FINISH,
                .listedOwner = true,
                .deliver = false,
                .log = wrongType,
                .result = tecNO_PERMISSION,
            },
            {
                .features = all,
                .type = ttESCROW_FINISH,
                .listedOwner = true,
                .deliver = true,
                .log = wrongType,
                .result = tecNO_PERMISSION,
            },
            // The result matters for burn targets only, and only with the
            // amendment.
            {
                .features = all,
                .type = ttESCROW_FINISH,
                .listedOwner = false,
                .deliver = true,
                .log = "",
                .result = tecNO_PERMISSION,
            },
            {
                .features = all - featureEscrowBurn,
                .type = ttESCROW_FINISH,
                .listedOwner = true,
                .deliver = true,
                .log = "",
                .result = tecNO_PERMISSION,
            },
            // Other transactions may still remove an ordinary escrow.
            {
                .features = all,
                .type = ttESCROW_CANCEL,
                .listedOwner = false,
                .deliver = true,
                .log = "",
            },
            // An EscrowFinish may not destroy an ordinary escrow's XRP.
            {
                .features = all,
                .type = ttESCROW_FINISH,
                .listedOwner = false,
                .deliver = false,
                .log = destroyed,
            },
            // Without the amendment only the fee may be destroyed, and the
            // transaction type does not matter.
            {
                .features = all - featureEscrowBurn,
                .type = ttESCROW_FINISH,
                .listedOwner = true,
                .deliver = false,
                .log = destroyed,
            },
            {
                .features = all - featureEscrowBurn,
                .type = ttESCROW_FINISH,
                .listedOwner = true,
                .deliver = true,
                .log = "",
            },
            {
                .features = all - featureEscrowBurn,
                .type = ttESCROW_CANCEL,
                .listedOwner = true,
                .deliver = true,
                .log = "",
            },
        };

        std::initializer_list<TER> const failTers = {tecINVARIANT_FAILED, tefINVARIANT_FAILED};

        for (auto const& c : cases)
        {
            Env env = makeEnv(c.features);
            Account const a1{"A1"};
            Account const a2{"A2"};
            env.fund(XRP(1000), a1, a2);
            env.close();

            EscrowSpec const spec{
                .owner = c.listedOwner ? burnOwner() : a1.id(),
                .dest = a2.id(),
                .amount = XRP(1000),
            };
            plantEscrow(env, spec);

            bool const pass = c.log.empty();
            // A check that passes hands back the result it was given.
            std::initializer_list<TER> const passTers = {c.result, c.result};
            doInvariantCheck(
                std::move(env),
                a1,
                a2,
                pass ? std::vector<std::string>{} : std::vector<std::string>{c.log},
                [&](Account const&, Account const&, ApplyContext& ac) {
                    return removeEscrow(ac.view(), spec, c.deliver);
                },
                XRPAmount{},
                STTx{c.type, [](STObject&) {}},
                pass ? passTers : failTers,
                std::source_location::current(),
                c.result);
        }
    }

    void
    testWithFeats(FeatureBitset features)
    {
        testFinishBurns(features);
        testSupply(features);
        testBatch(features);
        testBatchSigners(features);
        testBatchRollback(features);
        testBatchExpiredCredential(features);
        testLifecycle(features);
        testTokenEscrow(features);
        testMPTEscrow(features);
        testDestination(features);
        testCancel(features);
        testUnlocked(features);
        testCondition(features);
        testCredentials(features);
        testExpiredCredential(features);
        testTicketAndDelegate(features);
        if (features[featureSmartEscrow])
            testBytecode(features);
        // An object can only name a sponsor once the Sponsor amendment is on.
        if (features[featureSponsor])
            testSponsored(features);
        testOtherEscrows(features);
    }

public:
    void
    run() override
    {
        using namespace test::jtx;
        FeatureBitset const all{testableAmendments()};

        // Every case below depends on this account being on the list.
        BEAST_EXPECT(isBurnTargetEscrowOwner(burnOwner()));

        // SmartEscrow moves the destination checks, and the two reserve
        // amendments move the owner-count release, so cover both sides.
        testWithFeats(all);
        testWithFeats(all - featureSmartEscrow);
        testWithFeats(all - featureSponsor - fixCleanup3_4_0);

        testDisabled(all - featureEscrowBurn);
        testOtherEscrows(all - featureEscrowBurn);

        testInvariant();
    }
};

BEAST_DEFINE_TESTSUITE(EscrowBurn, app, xrpl);

}  // namespace xrpl::test
