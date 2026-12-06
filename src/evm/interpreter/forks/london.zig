//! London gas rules (EIP-3529: R_sclear 15000 → 4800).

const primitives = @import("primitives");
const g = @import("../gas_costs.zig");
const eip2200 = @import("eip2200.zig");
const berlin = @import("berlin.zig");

const U256 = primitives.U256;

pub const sstore_params: eip2200.Params = blk: {
    var p = berlin.sstore_params;
    p.clears_refund = g.SSTORE_CLEARS_SCHEDULE_LONDON;
    break :blk p;
};

pub fn sstoreCost(original: U256, current: U256, new: U256, is_cold: bool, block_gas_limit: u64) g.SstoreGas {
    _ = block_gas_limit;
    return eip2200.sstoreCost(sstore_params, original, current, new, is_cold);
}
