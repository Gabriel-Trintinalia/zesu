//! EIP-2200 net-metered SSTORE, shared by Istanbul, Berlin and London, which differ only
//! in the constants below.

const primitives = @import("primitives");
const g = @import("../gas_costs.zig");

const U256 = primitives.U256;

pub const Params = struct {
    /// Added for a cold slot (EIP-2929); 0 before Berlin.
    cold_slot: u64,
    /// Cost of a no-op or dirty write: SLOAD gas (800, EIP-1884) or a warm read (100, EIP-2929).
    warm_read: u64,
    /// First write to a non-zero slot: 5000, or 5000 - COLD_SLOAD from Berlin (EIP-2929).
    reset: u64,
    /// R_sclear: 15000, or 4800 from London (EIP-3529).
    clears_refund: i64,
};

pub fn sstoreCost(comptime p: Params, original: U256, current: U256, new: U256, is_cold: bool) g.SstoreGas {
    const cold_cost: u64 = if (is_cold) p.cold_slot else 0;

    if (current == new) return .{ .gas_cost = p.warm_read + cold_cost, .gas_refund = 0 };

    // First modification in this transaction.
    if (original == current) {
        if (original == 0) return .{ .gas_cost = g.SSTORE_SET + cold_cost, .gas_refund = 0 };
        return .{ .gas_cost = p.reset + cold_cost, .gas_refund = if (new == 0) p.clears_refund else 0 };
    }

    // Dirty slot.
    var refund: i64 = 0;
    if (original != 0) {
        if (current == 0) {
            refund -= p.clears_refund;
        } else if (new == 0) {
            refund += p.clears_refund;
        }
    }
    if (original == new) {
        const first_write: u64 = if (original == 0) g.SSTORE_SET else p.reset;
        refund += @as(i64, @intCast(first_write)) - @as(i64, @intCast(p.warm_read));
    }
    return .{ .gas_cost = p.warm_read + cold_cost, .gas_refund = refund };
}
