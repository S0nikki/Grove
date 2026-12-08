const std = @import("std");

const Io = std.Io;

const theme_mod = @import("theme.zig");
const glyph_mod = @import("glyph.zig");

pub const Color = theme_mod.Color;
pub const Theme = theme_mod.Theme;

pub const Item = struct {
    index: usize,
    total: usize,
    name: []const u8,
    version: []const u8 = "",
    detail: []const u8 = "",
    color: Color = .cyan,
};

pub const Entry = struct {
    name: []const u8,
    description: []const u8,
    hint: []const u8 = "",
    color: Color = .cyan,
    width: usize = 10,
};

pub fn printError(writer: *Io.Writer, theme: Theme, title: []const u8, detail: []const u8) !void {
    try writer.print("{s}{s} error:{s} {s}{s}{s} {s}({s}){s}\n", .{
        theme.red(),
        glyph_mod.current().fail,
        theme.reset(),
        theme.bold(),
        title,
        theme.reset(),
        theme.dim(),
        detail,
        theme.reset(),
    });
}

pub const Console = struct {
    out: *Io.Writer,
    theme: Theme,

    pub fn init(out: *Io.Writer, theme: Theme) Console {
        return .{ .out = out, .theme = theme };
    }

    pub fn plain(out: *Io.Writer) Console {
        return .{ .out = out, .theme = .{ .use_color = false } };
    }

    pub fn glyphs(self: *Console) glyph_mod.Glyphs {
        return glyph_mod.current();
    }

    pub fn esc(self: *Console, color: Color) []const u8 {
        return self.theme.esc(color);
    }

    pub fn reset(self: *Console) []const u8 {
        return self.theme.reset();
    }

    pub fn text(self: *Console, comptime format: []const u8, args: anytype) void {
        self.out.print(format, args) catch {};
    }

    pub fn blank(self: *Console) void {
        self.text("\n", .{});
    }

    pub fn head(self: *Console, comptime format: []const u8, args: anytype) void {
        const t = self.theme;
        self.text("{s}", .{t.bold()});
        self.text(format, args);
        self.text("{s}\n", .{t.reset()});
    }

    pub fn muted(self: *Console, comptime format: []const u8, args: anytype) void {
        const t = self.theme;
        self.text("{s}", .{t.dim()});
        self.text(format, args);
        self.text("{s}\n", .{t.reset()});
    }

    pub fn accent(self: *Console, comptime format: []const u8, args: anytype) void {
        const t = self.theme;
        self.text("{s}", .{t.cyan()});
        self.text(format, args);
        self.text("{s}\n", .{t.reset()});
    }

    pub fn ok(self: *Console, comptime format: []const u8, args: anytype) void {
        const t = self.theme;
        self.text("{s}{s}{s} {s}", .{ t.green(), self.glyphs().ok, t.reset(), t.bold() });
        self.text(format, args);
        self.text("{s}\n", .{t.reset()});
    }

    pub fn finish(
        self: *Console,
        color: Color,
        comptime format: []const u8,
        args: anytype,
        ms: i64,
    ) void {
        const t = self.theme;
        self.text("{s}{s}{s} {s}", .{ t.esc(color), self.glyphs().ok, t.reset(), t.bold() });
        self.text(format, args);
        self.text("{s} {s}in {d}ms{s}\n", .{ t.reset(), t.dim(), ms, t.reset() });
    }

    pub fn fail(self: *Console, title: []const u8, detail: []const u8) void {
        printError(self.out, self.theme, title, detail) catch {};
    }

    pub fn tip(self: *Console, command: []const u8) void {
        const t = self.theme;
        self.text("  Run {s}{s}{s} to see available commands.\n", .{ t.cyan(), command, t.reset() });
    }

    pub fn tree(self: *Console, item: Item) void {
        const t = self.theme;
        const marks = self.glyphs();
        const branch = if (item.index + 1 >= item.total) marks.last else marks.branch;

        if (item.detail.len == 0) {
            self.text("  {s}{s}{s} {s}{s}{s} {s}v{s}{s}\n", .{
                t.dim(),
                branch,
                t.reset(),
                t.esc(item.color),
                item.name,
                t.reset(),
                t.dim(),
                item.version,
                t.reset(),
            });
            return;
        }

        self.text("  {s}{s}{s} {s}{s}{s} {s}v{s}{s}  {s}{s}{s}\n", .{
            t.dim(),
            branch,
            t.reset(),
            t.esc(item.color),
            item.name,
            t.reset(),
            t.dim(),
            item.version,
            t.reset(),
            t.dim(),
            item.detail,
            t.reset(),
        });
    }

    pub fn entry(self: *Console, item: Entry) void {
        const t = self.theme;
        var spaces: [32]u8 = undefined;
        const wanted: usize = if (item.name.len < item.width) item.width - item.name.len else 1;
        const pad = spaces[0..@min(wanted, spaces.len)];
        @memset(pad, ' ');

        if (item.hint.len == 0) {
            self.text("  {s}{s}{s} {s}{s}\n", .{
                t.esc(item.color),
                item.name,
                t.reset(),
                pad,
                item.description,
            });
            return;
        }

        self.text("  {s}{s}{s} {s}{s} {s}{s}{s}\n", .{
            t.esc(item.color),
            item.name,
            t.reset(),
            pad,
            item.description,
            t.dim(),
            item.hint,
            t.reset(),
        });
    }

    pub fn section(self: *Console, title: []const u8) void {
        const t = self.theme;
        self.text("{s}{s}{s}\n", .{ t.yellow(), title, t.reset() });
    }

    pub fn banner(self: *Console, name: []const u8, version: []const u8, tagline: []const u8) void {
        const t = self.theme;
        self.text("{s}{s}{s} {s}{s}{s} {s} {s}\n", .{
            t.bold(),
            name,
            t.reset(),
            t.dim(),
            version,
            t.reset(),
            self.glyphs().dash,
            tagline,
        });
    }
};
