//! Istanbul gas rules (EIP-2200 SSTORE net metering, EIP-1884 SLOAD at 800).

const primitives = @import("primitives");
const g = @import("../gas_costs.zig");
const eip2200 = @import("eip2200.zig");

const U256 = primitives.U256;

pub const sstore_params: eip2200.Params = .{
    .cold_slot = 0,
    .warm_read = g.G_SLOAD_ISTANBUL,
    .reset = g.SSTORE_RESET,
    .clears_refund = g.SSTORE_CLEARS_SCHEDULE,
};

pub fn sstoreCost(original: U256, current: U256, new: U256, is_cold: bool, block_gas_limit: u64) g.SstoreGas {
    _ = block_gas_limit;
    return eip2200.sstoreCost(sstore_params, original, current, new, is_cold);
}
