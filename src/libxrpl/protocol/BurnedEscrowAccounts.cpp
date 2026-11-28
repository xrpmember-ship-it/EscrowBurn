#include <xrpl/protocol/BurnedEscrowAccounts.h>

#include <xrpl/basics/contract.h>
#include <xrpl/protocol/AccountID.h>
#include <xrpl/protocol/LedgerFormats.h>
#include <xrpl/protocol/SField.h>
#include <xrpl/protocol/STAccount.h>  // IWYU pragma: keep
#include <xrpl/protocol/STAmount.h>
#include <xrpl/protocol/STLedgerEntry.h>

#include <array>
#include <cstddef>
#include <set>
#include <string>

namespace xrpl {

namespace {

// These are the accounts that Ripple declares as "Ripple Escrow Wallet #01"
// to "#20" in https://ripple.com/.well-known/xrp-ledger.toml, in that order,
// as that file read on 2026-11-18.
//
// The list is consensus-critical: two servers that disagree on it disagree on
// transaction results. Never edit it in place; a different list needs a new
// amendment.
constexpr std::array<char const*, 20> kBurnTargetEscrowOwners = {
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

// Built on first use, so it cannot run before the base58 tables it depends on.
std::set<AccountID> const&
burnTargetEscrowOwners()
{
    static std::set<AccountID> const kOwners = [] {
        std::set<AccountID> owners;
        for (char const* const address : kBurnTargetEscrowOwners)
        {
            auto const id = parseBase58<AccountID>(std::string{address});

            // A silently skipped entry would shrink the set on this server
            // only, so a bad list must stop the server instead.
            if (!id)
            {
                // LCOV_EXCL_START
                logicError(std::string{"EscrowBurn: invalid account "} + address);
                // LCOV_EXCL_STOP
            }

            if (!owners.insert(*id).second)
            {
                // LCOV_EXCL_START
                logicError(std::string{"EscrowBurn: duplicate account "} + address);
                // LCOV_EXCL_STOP
            }
        }
        return owners;
    }();
    return kOwners;
}

}  // namespace

bool
isBurnTargetEscrowOwner(AccountID const& owner)
{
    return burnTargetEscrowOwners().contains(owner);
}

std::size_t
burnTargetEscrowOwnerCount()
{
    return burnTargetEscrowOwners().size();
}

bool
isBurnTargetEscrow(SLE const& escrow)
{
    return escrow.getType() == ltESCROW && isXRP(escrow[sfAmount]) &&
        isBurnTargetEscrowOwner(escrow[sfAccount]);
}

}  // namespace xrpl
