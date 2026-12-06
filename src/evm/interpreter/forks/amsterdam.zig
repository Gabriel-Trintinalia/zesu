//! Amsterdam gas rules (EIP-8037 state gas and cold-access repricing).
//! Reference: execution-specs amsterdam/vm/gas.py, vm/instructions/storage.py.

const primitives = @import("primitives");
const g = @import("../gas_costs.zig");

const U256 = primitives.U256;

pub const cold_account_access: u64 = g.COLD_ACCOUNT_ACCESS_AMSTERDAM;
pub const cold_storage_access: u64 = g.COLD_STORAGE_ACCESS_AMSTERDAM;

/// access: cold/warm always; write: +STORAGE_WRITE on the first change this tx;
/// set: STORAGE_SET state gas when creating a slot from zero; refunds: storage clear,
/// STORAGE_WRITE on restore-to-original, STORAGE_SET state gas when a same-tx set slot
/// is restored to zero.
pub fn sstoreCost(original: U256, current: U256, new: U256, is_cold: bool, block_gas_limit: u64) g.SstoreGas {
    const storage_set_state = g.STATE_BYTES_PER_STORAGE_SET * g.costPerStateByte(block_gas_limit);

    var gas_cost: u64 = if (is_cold) cold_storage_access else g.WARM_SLOAD;
    var refund: i64 = 0;
    var state_gas: u64 = 0;
    var state_gas_refund: u64 = 0;

    const first_change = original == current and current != new;
    if (first_change) gas_cost += g.STORAGE_WRITE_AMSTERDAM;

    if (current != new) {
        if (original != 0 and current != 0 and new == 0) refund += g.REFUND_STORAGE_CLEAR_AMSTERDAM;
        if (original != 0 and current == 0) refund -= g.REFUND_STORAGE_CLEAR_AMSTERDAM;
        if (original == new) refund += @as(i64, @intCast(g.STORAGE_WRITE_AMSTERDAM));
    }

    if (first_change and original == 0) state_gas = storage_set_state;
    if (current != new and original == new and original == 0) state_gas_refund = storage_set_state;

    return .{ .gas_cost = gas_cost, .gas_refund = refund, .state_gas = state_gas, .state_gas_refund = state_gas_refund };
}

/// CALL_VALUE = ACCOUNT_WRITE + CALL_STIPEND; G_NEWACCOUNT moves to state gas, charged
/// by the CALL handler.
pub fn callGasCost(is_cold: bool, transfers_value: bool, account_exists: bool) u64 {
    _ = account_exists;
    const access: u64 = if (is_cold) cold_account_access else g.WARM_ACCOUNT_ACCESS;
    return access + (if (transfers_value) g.CALL_VALUE_AMSTERDAM else 0);
}
