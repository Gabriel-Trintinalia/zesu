//! Fork-dependent gas rules, one file per fork that changed them. A fork's file holds only
//! what that fork changed; `Rules(spec)` takes each rule from the latest fork at or before
//! `spec` that defines it, so a rule stays in force until a later fork redefines it.

const primitives = @import("primitives");
const SpecId = primitives.SpecId;

/// Forks that define rules, oldest first.
const forks = .{
    .{ SpecId.frontier, @import("frontier.zig") },
    .{ SpecId.tangerine, @import("tangerine.zig") },
    .{ SpecId.spurious_dragon, @import("spurious_dragon.zig") },
    .{ SpecId.istanbul, @import("istanbul.zig") },
    .{ SpecId.berlin, @import("berlin.zig") },
    .{ SpecId.london, @import("london.zig") },
    .{ SpecId.amsterdam, @import("amsterdam.zig") },
};

/// The file of the latest fork at or before `spec` that defines `name`.
fn definingFork(comptime spec: SpecId, comptime name: []const u8) type {
    comptime var i = forks.len;
    inline while (i > 0) {
        i -= 1;
        const f = forks[i];
        if (comptime primitives.isEnabledIn(spec, f[0]) and @hasDecl(f[1], name)) return f[1];
    }
    @compileError("no fork at or before " ++ @tagName(spec) ++ " defines " ++ name);
}

/// The rule `name` in force at `spec`.
fn pick(comptime spec: SpecId, comptime name: []const u8) @TypeOf(@field(definingFork(spec, name), name)) {
    return @field(definingFork(spec, name), name);
}

/// The gas rules in force at `spec`. A rule is resolved only when referenced, so a rule a
/// fork does not have (cold access before Berlin) is an error only if something asks for it.
pub fn Rules(comptime spec: SpecId) type {
    return struct {
        pub const coldAccountAccess: u64 = pick(spec, "cold_account_access");
        pub const coldStorageAccess: u64 = pick(spec, "cold_storage_access");
        pub const sstoreCost = pick(spec, "sstoreCost");
        pub const callGasCost = pick(spec, "callGasCost");
    };
}
