//! Berlin gas rules (EIP-2929 cold/warm access).

const primitives = @import("primitives");
const g = @import("../gas_costs.zig");
const eip2200 = @import("eip2200.zig");
const spurious_dragon = @import("spurious_dragon.zig");

const U256 = primitives.U256;

pub const cold_account_access: u64 = g.COLD_ACCOUNT_ACCESS;
pub const cold_storage_access: u64 = g.COLD_SLOAD;

/// EIP-2929: the cold surcharge is charged separately, so the reset drops by COLD_SLOAD.
pub const sstore_params: eip2200.Params = .{
    .cold_slot = g.COLD_SLOAD,
    .warm_read = g.WARM_SLOAD,
    .reset = g.SSTORE_RESET - g.COLD_SLOAD,
    .clears_refund = g.SSTORE_CLEARS_SCHEDULE,
};

pub fn sstoreCost(original: U256, current: U256, new: U256, is_cold: bool, block_gas_limit: u64) g.SstoreGas {
    _ = block_gas_limit;
    return eip2200.sstoreCost(sstore_params, original, current, new, is_cold);
}

/// EIP-2929: cold/warm account access replaces the flat 700.
pub fn callGasCost(is_cold: bool, transfers_value: bool, account_exists: bool) u64 {
    const access: u64 = if (is_cold) cold_account_access else g.WARM_ACCOUNT_ACCESS;
    return access + spurious_dragon.valueAndNewAccount(transfers_value, account_exists);
}
