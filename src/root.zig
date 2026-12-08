const std = @import("std");
const Io = std.Io;
const testing = std.testing;

const commands = @import("cli/commands.zig");
const install = @import("cli/install.zig");
const remove = @import("cli/remove.zig");
const search = @import("cli/search.zig");

pub const Command = commands.Command;
pub const Theme = commands.Theme;
pub const resolveCommand = commands.resolveCommand;
pub const printError = commands.printError;
pub const now = commands.now;
pub const elapsedMs = commands.elapsedMs;
pub const sleepMs = commands.sleepMs;

pub const handleInstall = install.handle;
pub const handleRemove = remove.handle;
pub const handleSearch = search.handle;

test "resolveCommand maps every public name" {
    try testing.expectEqual(Command.install, resolveCommand("install").?);
    try testing.expectEqual(Command.remove, resolveCommand("remove").?);
    try testing.expectEqual(Command.search, resolveCommand("search").?);
    try testing.expectEqual(Command.run, resolveCommand("run").?);
    try testing.expectEqual(Command.help, resolveCommand("help").?);
}

test "uninstall is an alias for remove" {
    try testing.expectEqual(Command.remove, resolveCommand("uninstall").?);
    try testing.expect(resolveCommand("Uninstall") == null);
    try testing.expect(resolveCommand("frobnicate") == null);
    try testing.expect(resolveCommand("") == null);
}

test "theme stays silent without color and emits SGR with it" {
    const off = Theme{ .use_color = false };
    try testing.expectEqualStrings("", off.bold());
    try testing.expectEqualStrings("", off.cyan());
    try testing.expectEqualStrings("", off.reset());

    const on = Theme{ .use_color = true };
    try testing.expectEqualStrings("\x1b[1m", on.bold());
    try testing.expectEqualStrings("\x1b[1;36m", on.cyan());
    try testing.expectEqualStrings("\x1b[1;32m", on.green());
    try testing.expectEqualStrings("\x1b[1;31m", on.red());
    try testing.expectEqualStrings("\x1b[0m", on.reset());
}

test "printError formats title and detail" {
    var buf: [256]u8 = undefined;
    var w = Io.Writer.fixed(&buf);

    try printError(&w, .{ .use_color = false }, "Unknown command", "frobnicate");

    try testing.expectEqualStrings("✗ error: Unknown command (frobnicate)\n", buf[0..w.end]);
}

test "printError wraps the message in escapes when color is on" {
    var buf: [256]u8 = undefined;
    var w = Io.Writer.fixed(&buf);

    try printError(&w, .{ .use_color = true }, "Boom", "why");

    const want = "\x1b[1;31m✗ error:\x1b[0m \x1b[1mBoom\x1b[0m \x1b[2m(why)\x1b[0m\n";
    try testing.expectEqualStrings(want, buf[0..w.end]);
}

test "install rejects an empty package list" {
    var threaded: Io.Threaded = .init(testing.allocator, .{});
    defer threaded.deinit();

    var buf: [256]u8 = undefined;
    var w = Io.Writer.fixed(&buf);

    try handleInstall(threaded.io(), testing.allocator, &w, .{ .use_color = false }, &.{}, false);

    try testing.expectEqualStrings("✗ error: No packages specified (e.g. pkg install zap)\n", buf[0..w.end]);
}

test "install rejects an unknown flag before doing any work" {
    var threaded: Io.Threaded = .init(testing.allocator, .{});
    defer threaded.deinit();

    var buf: [256]u8 = undefined;
    var w = Io.Writer.fixed(&buf);

    const Arg = [:0]const u8;
    const args = [_]Arg{"--nope"};

    try handleInstall(threaded.io(), testing.allocator, &w, .{ .use_color = false }, &args, false);

    try testing.expectEqualStrings("✗ error: Unknown install flag (--nope)\n", buf[0..w.end]);
}

test "remove rejects an empty package list" {
    var threaded: Io.Threaded = .init(testing.allocator, .{});
    defer threaded.deinit();

    var buf: [256]u8 = undefined;
    var w = Io.Writer.fixed(&buf);

    try handleRemove(threaded.io(), testing.allocator, &w, .{ .use_color = false }, &.{}, false);

    try testing.expectEqualStrings("✗ error: No packages specified to remove (e.g. pkg remove zap)\n", buf[0..w.end]);
}

test "search rejects an empty query" {
    var threaded: Io.Threaded = .init(testing.allocator, .{});
    defer threaded.deinit();

    var buf: [256]u8 = undefined;
    var w = Io.Writer.fixed(&buf);

    try handleSearch(threaded.io(), testing.allocator, &w, .{ .use_color = false }, &.{});

    try testing.expectEqualStrings("✗ error: No search query (e.g. pkg search zap)\n", buf[0..w.end]);
}

test "elapsedMs measures forward progress" {
    var threaded: Io.Threaded = .init(testing.allocator, .{});
    defer threaded.deinit();
    const io = threaded.io();

    const start = now(io);
    sleepMs(io, 25);

    try testing.expect(elapsedMs(start, io) >= 20);
}
