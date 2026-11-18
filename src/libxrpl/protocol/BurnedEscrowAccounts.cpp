#include <xrpl/protocol/BurnedEscrowAccounts.h>

#include <xrpl/basics/contract.h>
#include <xrpl/protocol/AccountID.h>
#include <xrpl/protocol/LedgerFormats.h>
#include <xrpl/protocol/SField.h>
#include <xrpl/protocol/STAmount.h>
#include <xrpl/protocol/STLedgerEntry.h>

#include <array>
#include <cstddef>
#include <set>
#include <string>

namespace xrpl {

namespace {

// The list is consensus-critical: two servers that disagree on it disagree on
// transaction results. Never edit it in place; a different list needs a new
// amendment.
constexpr std::array<char const*, 20> kBurnTargetEscrowOwners = {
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
                logicError(std::string{"BurnTheEscrow: invalid account "} + address);

            if (!owners.insert(*id).second)
                logicError(std::string{"BurnTheEscrow: duplicate account "} + address);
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
