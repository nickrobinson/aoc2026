const std = @import("std");
const expect = std.testing.expect;
const input = @embedFile("data/day01.txt");

const Entry = struct {
    key: usize,
    val: usize,
};

fn greaterThan(_: void, a: Entry, b: Entry) bool {
    return a.val > b.val;
}

fn lessThan(_: void, a: Entry, b: Entry) bool {
    return a.val < b.val;
}

pub fn findMostCommon(
    allocator: std.mem.Allocator,
    comptime n: usize,
    values: []const usize,
) ![n]usize {
    return findCommon(allocator, n, values, greaterThan);
}

pub fn findLeastCommon(
    allocator: std.mem.Allocator,
    comptime n: usize,
    values: []const usize,
) ![n]usize {
    return findCommon(allocator, n, values, lessThan);
}

fn findCommon(
    allocator: std.mem.Allocator,
    comptime n: usize,
    values: []const usize,
    comptime comesBefore: fn (void, Entry, Entry) bool,
) ![n]usize {
    var counts = std.AutoHashMap(usize, usize).init(allocator);
    defer counts.deinit();

    for (values) |value| {
        const entry = try counts.getOrPut(value);
        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    if (counts.count() < n) return error.NotEnoughDistinctValues;

    var list = try std.ArrayList(Entry).initCapacity(allocator, counts.count());
    defer list.deinit(allocator);

    var it = counts.iterator();
    while (it.next()) |kv| {
        list.appendAssumeCapacity(.{
            .key = kv.key_ptr.*,
            .val = kv.value_ptr.*,
        });
    }

    std.mem.sort(Entry, list.items, {}, comesBefore);

    var result: [n]usize = undefined;
    for (&result, list.items[0..n]) |*out, entry| {
        out.* = entry.key;
    }
    return result;
}

test "findTopThree" {
    const gpa = std.testing.allocator;
    const data = [_]usize{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };
    const mc = try findMostCommon(gpa, 3, &data);
    try std.testing.expectEqualSlices(usize, &.{ 57, 43, 76 }, &mc);
}

pub fn main(init: std.process.Init) !void {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");

    var list: std.ArrayList(usize) = .empty;
    defer list.deinit(init.gpa);

    while (lines.next()) |line| {
        const num = try std.fmt.parseInt(usize, line, 10);
        try list.append(init.gpa, num);
    }

    const mc = try findMostCommon(init.gpa, 3, list.items);
    std.debug.print("Day 01, part 1 val: {d}!\n", .{mc[0] * mc[1] * mc[2]});

    const lc = try findLeastCommon(init.gpa, 3, list.items);
    std.debug.print("Day 01, part 2 val: {d}!\n", .{lc[0] * lc[1] * lc[2]});
}
