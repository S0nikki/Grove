const std = @import("std");

const commands = @import("commands.zig");
const Theme = commands.Theme;
const printError = commands.printError;
const now = commands.now;
const elapsedMs = commands.elapsedMs;
const sleepMs = commands.sleepMs;

pub fn handle(
    io: std.Io,
    allocator: std.mem.Allocator,
    writer: *std.Io.Writer,
    theme: Theme,
    args: []const [:0]const u8,
    verbose: bool,
) !void {
    const start = now(io);

    var save_dev = false;
    var packages: std.ArrayList([]const u8) = .empty;
    defer packages.deinit(allocator);

    for (args) |arg| {
        if (std.mem.eql(u8, arg, "--save-dev") or std.mem.eql(u8, arg, "-D")) {
            save_dev = true;
        } else if (std.mem.startsWith(u8, arg, "-")) {
            try printError(writer, theme, "Unknown install flag", arg);
            return;
        } else {
            try packages.append(allocator, arg);
        }
    }

    if (packages.items.len == 0) {
        try printError(writer, theme, "No packages specified", "e.g. pkg install zap");
        return;
    }

    {
        const root = std.Progress.start(io, .{
            .root_name = "Resolving & installing",
            .estimated_total_items = packages.items.len,
        });
        defer root.end();

        for (packages.items) |pkg| {
            const task = root.start(pkg, 0);
            defer task.end();

            if (verbose) {
                std.debug.print("{s}  -> Fetching metadata for {s}...{s}\n", .{ theme.dim(), pkg, theme.reset() });
            }

            sleepMs(io, 350);
        }
    }

    const tag = if (save_dev) " (dev)" else "";
    try writer.print("{s}Resolved {d} package(s){s}{s}\n", .{
        theme.bold(),
        packages.items.len,
        tag,
        theme.reset(),
    });

    for (packages.items, 0..) |pkg, i| {
        const is_last = (i == packages.items.len - 1);
        const branch = if (is_last) "└──" else "├──";
        try writer.print("  {s}{s}{s} {s}{s}{s} {s}v1.0.0{s}\n", .{
            theme.dim(),
            branch,
            theme.reset(),
            theme.cyan(),
            pkg,
            theme.reset(),
            theme.dim(),
            theme.reset(),
        });
    }

    const elapsed_ms = elapsedMs(start, io);
    try writer.print("\n{s}✓{s} {s}Installed {d} package(s){s} {s}in {d}ms{s}\n", .{
        theme.green(),
        theme.reset(),
        theme.bold(),
        packages.items.len,
        theme.reset(),
        theme.dim(),
        elapsed_ms,
        theme.reset(),
    });
}
