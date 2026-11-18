#include <xrpl/protocol/BurnedEscrowAccounts.h>

#include <xrpl/protocol/AccountID.h>
#include <xrpl/protocol/Indexes.h>
#include <xrpl/protocol/Issue.h>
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
    "rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK",
    "rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5",
    "rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op",
    "rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o",
    "rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn",
    "r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp",
    "rJ9Ey7HbscSECamgDRzvw5wrVbFUgaUDt7",
    "rPyCQm8E5j78PDbrfKF24fRC7qUAk1kDMZ",
    "rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T",
    "rNASJdZjY9dToHnNURi3HAUku3duPwbtD1",
    "rMQ98K56yXJbDGv49ZSmW51sLn94Xe1mu1",
    "rKveEyR1SrkWbJX214xcfH43ZsoGMb3PEv",
    "rPz2qA93PeRCyHyFCqyNggnyycJR1N4iNf",
    "r9NpyVfLfUG8hatuCCHKzosyDtKnBdsEN3",
    "rMhkqz3DeU7GUUJKGZofusbrTwZe6bDyb1",
    "rGKHDyj4L6pc7DzRB6LWCR4YfZfzXj2Bdh",
    "rsjFB8mPWqiZgPUaVh8XYqdfa59PE2d5LG",
    "rHGfmgv54kpc3QCZGRXEQKUhLPndbasbQr",
    "rDqGA2GfveHypDguQ1KXrJzYymFZmKxEsF",
    "rp6aTJmW3nq1aKt3Jmuz4DPRxksT5PBjpH",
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

    EXPECT_TRUE(isBurnTargetEscrow(makeEscrow(listed, xrp)));

    // A token escrow is delivered as usual, whoever owns it.
    EXPECT_FALSE(isBurnTargetEscrow(makeEscrow(listed, usd)));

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
