const std = @import("std");

const commands = @import("commands.zig");
const Theme = commands.Theme;
const printError = commands.printError;
const now = commands.now;
const elapsedMs = commands.elapsedMs;
const sleepMs = commands.sleepMs;

const Hit = struct {
    name: []const u8,
    version: []const u8,
    summary: []const u8,
};

pub fn handle(
    io: std.Io,
    allocator: std.mem.Allocator,
    writer: *std.Io.Writer,
    theme: Theme,
    args: []const [:0]const u8,
) !void {
    _ = allocator;

    if (args.len == 0) {
        try printError(writer, theme, "No search query", "e.g. pkg search zap");
        return;
    }

    const query = args[0];
    const start = now(io);

    const hits = [_]Hit{
        .{ .name = query, .version = "1.4.2", .summary = "Fast, memory-safe toolkit" },
        .{ .name = query, .version = "1.2.0", .summary = "Stable LTS line" },
        .{ .name = query, .version = "0.9.1", .summary = "Legacy (deprecated)" },
    };

    {
        const root = std.Progress.start(io, .{
            .root_name = "Searching registry",
            .estimated_total_items = 1,
        });
        defer root.end();

        const task = root.start(query, 0);
        defer task.end();

        sleepMs(io, 300);
    }

    try writer.print("{s}{d} result(s) for {s}{s}{s}\n", .{
        theme.bold(),
        hits.len,
        theme.cyan(),
        query,
        theme.reset(),
    });

    for (hits, 0..) |hit, i| {
        const is_last = (i == hits.len - 1);
        const branch = if (is_last) "└──" else "├──";
        try writer.print("  {s}{s}{s} {s}{s}{s} {s}v{s}{s}  {s}{s}{s}\n", .{
            theme.dim(),
            branch,
            theme.reset(),
            theme.green(),
            hit.name,
            theme.reset(),
            theme.dim(),
            hit.version,
            theme.reset(),
            theme.dim(),
            hit.summary,
            theme.reset(),
        });
    }

    const elapsed_ms = elapsedMs(start, io);
    try writer.print("\n{s}✓{s} {s}Searched the registry{s} {s}in {d}ms{s}\n", .{
        theme.green(),
        theme.reset(),
        theme.bold(),
        theme.reset(),
        theme.dim(),
        elapsed_ms,
        theme.reset(),
    });
}
