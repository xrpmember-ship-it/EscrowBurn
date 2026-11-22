#include <xrpl/protocol/BurnedEscrowAccounts.h>

#include <xrpl/protocol/AccountID.h>
#include <xrpl/protocol/Indexes.h>
#include <xrpl/protocol/Issue.h>
#include <xrpl/protocol/MPTIssue.h>
#include <xrpl/protocol/SField.h>
#include <xrpl/protocol/STAmount.h>
#include <xrpl/protocol/STLedgerEntry.h>
#include <xrpl/protocol/SeqProxy.h>
#include <xrpl/protocol/UintTypes.h>
#include <xrpl/protocol/XRPAmount.h>

#include <gtest/gtest.h>

#include <array>
#include <optional>
#include <string>

using namespace xrpl;

namespace {

// Stated a second time on purpose. The list is part of the protocol, so an
// edit to the production copy has to be made here as well before it passes.
constexpr std::array<char const*, 20> kExpectedOwners = {
    "r9NpyVfLfUG8hatuCCHKzosyDtKnBdsEN3", "r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp",
    "rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn", "rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK",
    "rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op", "rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5",
    "rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o", "rNASJdZjY9dToHnNURi3HAUku3duPwbtD1",
    "rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T", "rfWPPQBYqYmoFMdVnjzXCagJbz5uajSBXL",
    "rh2EsAe2xVE71ZBjx7oEL2zpD4zmSs3sY9", "rhEwsCWDCVxDiKxGJAKM6VuXC8EFtJP5gQ",
    "rncKvRcdDq9hVJpdLdTcKoxsS3NSkXsvfM", "rp6aTJmW3nq1aKt3Jmuz4DPRxksT5PBjpH",
    "rsjFB8mPWqiZgPUaVh8XYqdfa59PE2d5LG", "rw2hzLZgiQ9q62KCuaTWuFHWfiX7JWg3wY",
    "rDqGA2GfveHypDguQ1KXrJzYymFZmKxEsF", "rGKHDyj4L6pc7DzRB6LWCR4YfZfzXj2Bdh",
    "rHGfmgv54kpc3QCZGRXEQKUhLPndbasbQr", "rMhkqz3DeU7GUUJKGZofusbrTwZe6bDyb1",
};

// The genesis account: a real, well-known address that is not on the list.
constexpr char const* kUnlistedAddress = "rHb9CJAWyB4rj91VRWn96DkukG4bwdtyTh";

AccountID
account(char const* address)
{
    auto const id = parseBase58<AccountID>(std::string{address});
    EXPECT_TRUE(id) << address;
    return id.value_or(AccountID{});
}

SLE
makeEscrow(AccountID const& owner, STAmount const& amount)
{
    SLE escrow{keylet::escrow(owner, SeqProxy::rawSequence(1))};
    escrow[sfAccount] = owner;
    escrow[sfDestination] = owner;
    escrow[sfAmount] = amount;
    return escrow;
}

}  // namespace

TEST(BurnedEscrowAccounts, list_matches_expected_accounts)
{
    EXPECT_EQ(burnTargetEscrowOwnerCount(), kExpectedOwners.size());

    for (char const* const address : kExpectedOwners)
        EXPECT_TRUE(isBurnTargetEscrowOwner(account(address))) << address;
}

TEST(BurnedEscrowAccounts, other_accounts_are_not_listed)
{
    EXPECT_FALSE(isBurnTargetEscrowOwner(account(kUnlistedAddress)));
    EXPECT_FALSE(isBurnTargetEscrowOwner(xrpAccount()));
    EXPECT_FALSE(isBurnTargetEscrowOwner(noAccount()));
}

TEST(BurnedEscrowAccounts, burn_target_is_xrp_escrow_of_listed_owner)
{
    AccountID const listed = account(kExpectedOwners.front());
    AccountID const unlisted = account(kUnlistedAddress);
    STAmount const xrp{XRPAmount{1'000'000}};
    STAmount const usd{Issue{toCurrency("USD"), unlisted}, 100};
    STAmount const mpt{MPTIssue{makeMptID(1, unlisted)}, 100};

    EXPECT_TRUE(isBurnTargetEscrow(makeEscrow(listed, xrp)));

    // A token escrow is delivered as usual, whoever owns it. That holds for
    // both kinds of token.
    EXPECT_FALSE(isBurnTargetEscrow(makeEscrow(listed, usd)));
    EXPECT_FALSE(isBurnTargetEscrow(makeEscrow(listed, mpt)));

    EXPECT_FALSE(isBurnTargetEscrow(makeEscrow(unlisted, xrp)));

    // Only the owner is matched: a listed destination changes nothing.
    SLE toListed = makeEscrow(unlisted, xrp);
    toListed[sfDestination] = listed;
    EXPECT_FALSE(isBurnTargetEscrow(toListed));

    // Any other entry type is never a burn target, not even a listed
    // account's own account root.
    SLE root{keylet::account(listed)};
    root[sfAccount] = listed;
    EXPECT_FALSE(isBurnTargetEscrow(root));
}
