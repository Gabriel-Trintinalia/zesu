//! Spurious Dragon gas rules (EIP-161).

const g = @import("../gas_costs.zig");

pub fn callGasCost(is_cold: bool, transfers_value: bool, account_exists: bool) u64 {
    _ = is_cold;
    return g.G_CALL + valueAndNewAccount(transfers_value, account_exists);
}

/// EIP-161: G_NEWACCOUNT only when the call transfers value to a non-existent account.
pub fn valueAndNewAccount(transfers_value: bool, account_exists: bool) u64 {
    if (!transfers_value) return 0;
    return g.G_CALLVALUE + (if (account_exists) 0 else g.G_NEWACCOUNT);
}
