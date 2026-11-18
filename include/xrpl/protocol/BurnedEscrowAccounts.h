#pragma once

#include <xrpl/protocol/AccountID.h>
#include <xrpl/protocol/STLedgerEntry.h>

#include <cstddef>

namespace xrpl {

/**
 * @brief Whether an account is one of the escrow owners named by the
 * BurnTheEscrow amendment.
 *
 * The set of accounts is fixed at compile time and is part of the protocol:
 * every server must agree on it, so it can only change under a new amendment.
 *
 * @param owner the account to look up.
 * @return true if `owner` is in the set.
 */
[[nodiscard]] bool
isBurnTargetEscrowOwner(AccountID const& owner);

/**
 * @brief The number of accounts in the BurnTheEscrow set.
 *
 * Lets tests detect an entry that was dropped or added by mistake.
 */
[[nodiscard]] std::size_t
burnTargetEscrowOwnerCount();

/**
 * @brief Whether this escrow entry is destroyed, rather than delivered, once
 * featureBurnTheEscrow is enabled.
 *
 * True for an XRP escrow owned by a burn-target account. The amendment itself
 * is not consulted here; callers check it.
 *
 * @param escrow a ledger entry; anything other than an Escrow is never a burn
 *  target.
 * @return true if the entry is an XRP escrow whose owner is in the set.
 */
[[nodiscard]] bool
isBurnTargetEscrow(SLE const& escrow);

}  // namespace xrpl
