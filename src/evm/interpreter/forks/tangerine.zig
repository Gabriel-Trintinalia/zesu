//! Tangerine Whistle gas rules (EIP-150).

const g = @import("../gas_costs.zig");
const frontier = @import("frontier.zig");

/// EIP-150: CALL base 40 → 700.
pub fn callGasCost(is_cold: bool, transfers_value: bool, account_exists: bool) u64 {
    _ = is_cold;
    return g.G_CALL + frontier.valueAndNewAccount(transfers_value, account_exists);
}
