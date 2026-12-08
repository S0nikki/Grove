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
    _ = allocator;
    _ = verbose;

    if (args.len == 0) {
        try printError(writer, theme, "No packages specified to remove", "e.g. pkg remove zap");
        return;
    }

    const start = now(io);

    {
        const root = std.Progress.start(io, .{
            .root_name = "Removing packages",
            .estimated_total_items = args.len,
        });
        defer root.end();

        for (args) |pkg| {
            const task = root.start(pkg, 0);
            defer task.end();
            sleepMs(io, 200);
        }
    }

    const elapsed_ms = elapsedMs(start, io);
    try writer.print("{s}✓{s} {s}Removed {d} package(s){s} {s}in {d}ms{s}\n", .{
        theme.yellow(),
        theme.reset(),
        theme.bold(),
        args.len,
        theme.reset(),
        theme.dim(),
        elapsed_ms,
        theme.reset(),
    });
}
