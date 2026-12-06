//! Frontier gas rules: the base every later fork's file overrides.

const primitives = @import("primitives");
const g = @import("../gas_costs.zig");

const U256 = primitives.U256;

/// Each SSTORE is priced on the current and new value alone (no EIP-2200 metering).
pub fn sstoreCost(original: U256, current: U256, new: U256, is_cold: bool, block_gas_limit: u64) g.SstoreGas {
    _ = original;
    _ = is_cold;
    _ = block_gas_limit;
    if (current == 0 and new != 0) return .{ .gas_cost = g.SSTORE_SET, .gas_refund = 0 };
    return .{ .gas_cost = g.SSTORE_RESET, .gas_refund = if (current != 0 and new == 0) g.SSTORE_CLEARS_SCHEDULE else 0 };
}

pub fn callGasCost(is_cold: bool, transfers_value: bool, account_exists: bool) u64 {
    _ = is_cold;
    return g.G_CALL_FRONTIER + valueAndNewAccount(transfers_value, account_exists);
}

/// G_CALLVALUE for a value transfer, and G_NEWACCOUNT for a call to a non-existent
/// account, with or without value (until EIP-161).
pub fn valueAndNewAccount(transfers_value: bool, account_exists: bool) u64 {
    var cost: u64 = 0;
    if (transfers_value) cost += g.G_CALLVALUE;
    if (!account_exists) cost += g.G_NEWACCOUNT;
    return cost;
}
