const std = @import("std");

const install = @import("install.zig");
const remove = @import("remove.zig");
const search = @import("search.zig");

const ui = @import("../ui/ui.zig");

const Io = std.Io;
const Writer = Io.Writer;

pub const Command = enum {
    install,
    remove,
    search,
    run,
    help,
};

pub fn resolveCommand(name: []const u8) ?Command {
    const canonical = if (std.mem.eql(u8, name, "uninstall")) "remove" else name;
    return std.meta.stringToEnum(Command, canonical);
}

pub const Theme = ui.Theme;
pub const Color = ui.Color;
pub const Console = ui.Console;
pub const Glyphs = ui.Glyphs;

pub const printError = ui.printError;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    const arena = init.arena.allocator();

    const stderr_file = Io.File.stderr();
    var buffer: [8192]u8 = undefined;
    var stderr_state = stderr_file.writer(io, &buffer);
    const stderr = &stderr_state.interface;
    defer stderr.flush() catch {};

    const theme = Theme.detect(io, stderr_file, init.environ_map);

    const args = try init.minimal.args.toSlice(arena);
    if (args.len < 2) {
        try printHelp(stderr, theme);
        return;
    }

    var index: usize = 1;
    var verbose = false;
    while (index < args.len and std.mem.startsWith(u8, args[index], "-")) : (index += 1) {
        if (std.mem.eql(u8, args[index], "--verbose") or std.mem.eql(u8, args[index], "-v")) {
            verbose = true;
        } else if (std.mem.eql(u8, args[index], "--help") or std.mem.eql(u8, args[index], "-h")) {
            try printHelp(stderr, theme);
            return;
        } else {
            try printError(stderr, theme, "Unknown global flag", args[index]);
            return;
        }
    }

    if (index >= args.len) {
        try printHelp(stderr, theme);
        return;
    }

    const cmd = resolveCommand(args[index]) orelse {
        try printError(stderr, theme, "Unknown command", args[index]);
        try stderr.print("  Run {s}pkg help{s} to see available commands.\n", .{ theme.cyan(), theme.reset() });
        return;
    };

    const sub_args = args[index + 1 ..];
    switch (cmd) {
        .install => try install.handle(io, gpa, stderr, theme, sub_args, verbose),
        .remove => try remove.handle(io, gpa, stderr, theme, sub_args, verbose),
        .search => try search.handle(io, gpa, stderr, theme, sub_args),
        .run => try handleRun(io, gpa, stderr, theme, sub_args),
        .help => try printHelp(stderr, theme),
    }
}

fn handleRun(
    io: Io,
    allocator: std.mem.Allocator,
    writer: *Writer,
    theme: Theme,
    args: []const [:0]const u8,
) !void {
    if (args.len == 0) {
        try printError(writer, theme, "Missing script or command", "e.g. pkg run build");
        return;
    }

    try writer.print("{s}▶{s} {s}Running:{s} {s}{s}{s}\n", .{
        theme.cyan(),
        theme.reset(),
        theme.dim(),
        theme.reset(),
        theme.bold(),
        args[0],
        theme.reset(),
    });

    try writer.flush();

    const argv = try allocator.alloc([]const u8, args.len);
    defer allocator.free(argv);
    for (args, 0..) |a, i| argv[i] = a;

    var child = std.process.spawn(io, .{ .argv = argv }) catch {
        try printError(writer, theme, "Failed to run", args[0]);
        return;
    };
    _ = child.wait(io) catch {
        try printError(writer, theme, "Failed to finish", args[0]);
        return;
    };
}

pub fn printError(writer: *Writer, theme: Theme, title: []const u8, detail: []const u8) !void {
    try writer.print("{s}✗ error:{s} {s}{s}{s} {s}({s}){s}\n", .{
        theme.red(),
        theme.reset(),
        theme.bold(),
        title,
        theme.reset(),
        theme.dim(),
        detail,
        theme.reset(),
    });
}

fn printHelp(writer: *Writer, theme: Theme) !void {
    try writer.print(
        \\{s}pkg{s} {s}v0.1.0{s} — Fast, modern package manager
        \\
        \\{s}USAGE:{s}
        \\  pkg {s}[global-options]{s} <command> {s}[args]{s}
        \\
        \\{s}COMMANDS:{s}
        \\  {s}install{s}   Add packages to your project {s}(-D, --save-dev){s}
        \\  {s}remove{s}    Uninstall packages and clean cache (alias: uninstall)
        \\  {s}search{s}    Search the registry for packages
        \\  {s}run{s}       Execute a project script or binary
        \\  {s}help{s}      Show this help message
        \\
        \\{s}GLOBAL OPTIONS:{s}
        \\  {s}-v, --verbose{s}   Enable detailed resolution logs
        \\  {s}-h, --help{s}      Print help information
        \\
    , .{
        theme.bold(),   theme.reset(), theme.dim(),    theme.reset(),
        theme.yellow(), theme.reset(), theme.dim(),    theme.reset(),
        theme.dim(),    theme.reset(), theme.yellow(), theme.reset(),
        theme.cyan(),   theme.reset(), theme.dim(),    theme.reset(),
        theme.cyan(),   theme.reset(), theme.cyan(),   theme.reset(),
        theme.cyan(),   theme.reset(), theme.cyan(),   theme.reset(),
        theme.yellow(), theme.reset(), theme.cyan(),   theme.reset(),
        theme.cyan(),   theme.reset(),
    });
}

pub fn now(io: Io) Io.Timestamp {
    return Io.Clock.awake.now(io);
}

pub fn elapsedMs(start: Io.Timestamp, io: Io) i64 {
    return start.durationTo(now(io)).toMilliseconds();
}

pub fn sleepMs(io: Io, ms: i64) void {
    std.Io.sleep(io, Io.Duration.fromMilliseconds(ms), .awake) catch {};
}
