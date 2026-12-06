const std = @import("std");
const primitives = @import("primitives");

// Base gas costs
pub const G_ZERO = 0;
pub const G_BASE = 2;
pub const G_VERYLOW = 3;
pub const G_LOW = 5;
pub const G_MID = 8;
pub const G_HIGH = 10;

// Special operation costs
pub const G_JUMPDEST = 1;
pub const G_SSET = 20000; // Storage set (from zero to non-zero)
pub const G_SRESET = 5000; // Storage reset (non-zero to non-zero or zero)

// Call costs
pub const G_CALL_FRONTIER = 40; // Frontier/Homestead CALL base gas
pub const G_CALL = 700; // Tangerine+ (EIP-150) through pre-Berlin CALL base gas
pub const COLD_ACCOUNT_ACCESS = 2600;
pub const WARM_ACCOUNT_ACCESS = 100;
pub const COLD_SLOAD = 2100;
pub const WARM_SLOAD = 100;

// EIP-8037 (Amsterdam+): cold access repricing. Cold account access rises to
// 3000 (from Berlin's 2600); cold storage access stays at Berlin's 2100. Warm
// access stays 100. See execution-specs amsterdam/vm/gas.py GasCosts.
pub const COLD_ACCOUNT_ACCESS_AMSTERDAM = 3000;
pub const COLD_STORAGE_ACCESS_AMSTERDAM = 2100;

pub const G_CALLVALUE: u64 = 9000;
pub const G_NEWACCOUNT: u64 = 25000;

/// Fork-dependent rules, one file per fork that changed them (see forks/main.zig).
pub const forks = @import("forks/main.zig");

/// Cold account-access cost for the active spec (EIP-2929 / EIP-8037). Callers charge it
/// only from Berlin; earlier specs get Berlin's value.
pub inline fn coldAccountAccess(spec: primitives.SpecId) u64 {
    return switch (spec) {
        inline else => |s| forks.Rules(if (comptime primitives.isEnabledIn(s, .berlin)) s else .berlin).coldAccountAccess,
    };
}

/// Cold storage-access (SLOAD) cost for the active spec (EIP-2929 / EIP-8037). Callers
/// charge it only from Berlin; earlier specs get Berlin's value.
pub inline fn coldStorageAccess(spec: primitives.SpecId) u64 {
    return switch (spec) {
        inline else => |s| forks.Rules(if (comptime primitives.isEnabledIn(s, .berlin)) s else .berlin).coldStorageAccess,
    };
}
pub const CALL_STIPEND = 2300; // Gas gifted to callee on value-bearing CALL (not deducted from caller)

// Storage costs - Pre-Berlin
pub const G_SLOAD_FRONTIER = 50; // Frontier/Homestead SLOAD gas
pub const G_SLOAD_TANGERINE = 200; // Tangerine (EIP-150) through pre-Istanbul SLOAD gas
pub const G_SLOAD_ISTANBUL = 800; // Istanbul (EIP-1884) SLOAD gas

// Storage costs - Berlin and later (EIP-2929)
pub const G_SLOAD_BERLIN_COLD = 2100;
pub const G_SLOAD_BERLIN_WARM = 100;

// SSTORE costs (EIP-2200, EIP-2929, EIP-3529)
pub const SSTORE_SET = 20000;
pub const SSTORE_RESET = 5000;
pub const SSTORE_CLEARS_SCHEDULE = 15000; // Istanbul refund for clearing storage
// EIP-3529 (London): R_sclear reduced from 15000 → 4800 = SSTORE_RESET_GAS + ACCESS_LIST_STORAGE_KEY_COST (2900+1900)
pub const SSTORE_CLEARS_SCHEDULE_LONDON = 4800;

// EIP-8037 (Amsterdam): State creation gas constants
// GAS_STORAGE_UPDATE replaces SSTORE_SET for 0→nonzero writes (regular portion only)
pub const GAS_STORAGE_UPDATE: u64 = 5000;
// EIP-8037 (Amsterdam+): SSTORE regular write cost on first change to a slot.
pub const STORAGE_WRITE_AMSTERDAM: u64 = 10000;
// EIP-8037 (Amsterdam+): storage-clear refund = (STORAGE_WRITE + COLD_STORAGE_ACCESS) * 4800/5000.
pub const REFUND_STORAGE_CLEAR_AMSTERDAM: i64 = @intCast((STORAGE_WRITE_AMSTERDAM + COLD_STORAGE_ACCESS_AMSTERDAM) * 4800 / 5000);
// EIP-8037 (Amsterdam+): execution-lane cost to write a new account (CALL_VALUE, CREATE,
// EIP-7702 delegation). Pairs with STATE_BYTES_PER_NEW_ACCOUNT for the state lane.
pub const ACCOUNT_WRITE_COST: u64 = 9000;
// EIP-8037 (Amsterdam+): CALL_VALUE = ACCOUNT_WRITE + CALL_STIPEND.
pub const CALL_VALUE_AMSTERDAM: u64 = ACCOUNT_WRITE_COST + CALL_STIPEND;
// EIP-8037 (Amsterdam+): CREATE_ACCESS = ACCOUNT_WRITE + COLD_ACCOUNT_ACCESS.
pub const CREATE_ACCESS_AMSTERDAM: u64 = ACCOUNT_WRITE_COST + COLD_ACCOUNT_ACCESS_AMSTERDAM;
// State bytes charged per operation (used with cost_per_state_byte)
pub const STATE_BYTES_PER_STORAGE_SET: u64 = 64;
pub const STATE_BYTES_PER_NEW_ACCOUNT: u64 = 120;
pub const STATE_BYTES_PER_AUTH_BASE: u64 = 23;
// EIP-8037: cap of upfront SSTOREs per system call; used to size system call reservoir.
pub const SYSTEM_MAX_SSTORES_PER_CALL: u64 = 16;
// EIP-7825: TX gas limit boundary for state gas reservoir split
pub const TX_MAX_GAS_LIMIT: u64 = 1 << 24; // 16,777,216
// EIP-8037: cap on a transaction's total gas limit (execution + state gas).
pub const TX_MAX_TOTAL_GAS_LIMIT: u64 = (1 << 32) - 1; // 4,294,967,295

/// EIP-8037: cost_per_state_byte. bal-devnet-7 pins this to a fixed 1530.
pub fn costPerStateByte(block_gas_limit: u64) u64 {
    _ = block_gas_limit;
    return 1530;
}

// Create costs
pub const G_CREATE = 32000;
pub const G_CODEDEPOSIT = 200; // Per byte of deployed code

// Transaction costs
pub const G_TRANSACTION = 21000;
pub const G_TXCREATE = 32000;
pub const G_TXDATAZERO = 4;
// EIP-2028 (Istanbul) value; pre-Istanbul non-zero calldata cost 68.
pub const G_TXDATANONZERO = 16;
pub const G_TXDATANONZERO_ISTANBUL = 16;
pub const G_TXDATANONZERO_EIP2028 = 16;

// Memory expansion cost
pub const G_MEMORY = 3; // Per word

// Copy operations
pub const G_COPY = 3; // Per word

// Log costs
pub const G_LOG = 375;
pub const G_LOGDATA = 8;
pub const G_LOGTOPIC = 375;

// SHA3/Keccak costs
pub const G_KECCAK256 = 30;
pub const G_KECCAK256WORD = 6;

// EXP costs
pub const G_EXP = 10;
pub const G_EXPBYTE = 50; // Post-Spurious Dragon (EIP-160)
pub const G_EXPBYTE_FRONTIER = 10; // Pre-Spurious Dragon

// SELFDESTRUCT
pub const G_SELFDESTRUCT = 5000;
pub const R_SELFDESTRUCT = 24000; // Refund

// Memory expansion cost formula
// cost = memory_size_word * G_MEMORY + (memory_size_word ^ 2) / 512
pub fn memoryExpansionCost(current_words: usize, new_words: usize) u64 {
    if (new_words <= current_words) return 0;

    const new_cost = memoryCost(new_words);
    const current_cost = memoryCost(current_words);

    return new_cost - current_cost;
}

fn memoryCost(num_words: usize) u64 {
    const n: u64 = @intCast(num_words);
    const linear = std.math.mul(u64, n, G_MEMORY) catch return std.math.maxInt(u64);
    const quadratic = (std.math.mul(u64, n, n) catch return std.math.maxInt(u64)) / 512;
    return std.math.add(u64, linear, quadratic) catch std.math.maxInt(u64);
}

/// Memory size in words, rounded up. divCeil rather than (size + 31) / 32 so a huge
/// size saturates instead of overflow-panicking on the +31.
pub fn toWordSize(size: usize) usize {
    return std.math.divCeil(usize, size, 32) catch std.math.maxInt(usize);
}

// Get SLOAD gas cost based on spec and cold/warm access
pub fn getSloadCost(spec: primitives.SpecId, is_cold: bool) u64 {
    return switch (spec) {
        .frontier, .homestead => G_SLOAD_FRONTIER,
        .tangerine, .spurious, .byzantium, .constantinople, .petersburg => G_SLOAD_TANGERINE,
        .istanbul, .muir_glacier => G_SLOAD_ISTANBUL,
        .berlin, .london, .arrow_glacier, .gray_glacier => {
            return if (is_cold) G_SLOAD_BERLIN_COLD else G_SLOAD_BERLIN_WARM;
        },
        .merge, .shanghai, .cancun, .prague, .osaka => {
            return if (is_cold) G_SLOAD_BERLIN_COLD else G_SLOAD_BERLIN_WARM;
        },
        // EIP-8037 (Amsterdam+): COLD_STORAGE_ACCESS_AMSTERDAM (still 2100).
        .amsterdam => {
            return if (is_cold) COLD_STORAGE_ACCESS_AMSTERDAM else G_SLOAD_BERLIN_WARM;
        },
    };
}

// SSTORE gas cost result
pub const SstoreGas = struct {
    gas_cost: u64,
    gas_refund: i64,
    /// EIP-8037 (Amsterdam+): state gas to charge via spendStateGas. 0 for pre-Amsterdam.
    state_gas: u64 = 0,
    /// EIP-8037 (Amsterdam+): state gas to refund back to reservoir (SSTORE restores zero).
    state_gas_refund: u64 = 0,
};

/// SSTORE gas under `spec`'s rules: frontier.zig before Istanbul, eip2200.zig through
/// London's constants, amsterdam.zig from EIP-8037. Folds to one fork's rule when `spec`
/// is comptime-known.
pub fn getSstoreCost(
    spec: primitives.SpecId,
    original: primitives.U256,
    current: primitives.U256,
    new: primitives.U256,
    is_cold: bool,
    block_gas_limit: u64,
) SstoreGas {
    return switch (spec) {
        inline else => |s| forks.Rules(s).sstoreCost(original, current, new, is_cold, block_gas_limit),
    };
}

/// CALL-family base gas (access, value transfer, new account) under `spec`'s rules.
pub fn getCallGasCost(
    spec: primitives.SpecId,
    is_cold: bool,
    transfers_value: bool,
    account_exists: bool,
) u64 {
    return switch (spec) {
        inline else => |s| forks.Rules(s).callGasCost(is_cold, transfers_value, account_exists),
    };
}
