const std = @import("std");

const Io = std.Io;

pub const Color = enum {
    bold,
    dim,
    red,
    green,
    yellow,
    blue,
    magenta,
    cyan,
};

pub const Theme = struct {
    use_color: bool = false,

    pub fn detect(io: Io, file: Io.File, environ: *std.process.Environ.Map) Theme {
        const no_color = environ.get("NO_COLOR") != null;
        const ansi = file.supportsAnsiEscapeCodes(io) catch false;
        return .{ .use_color = ansi and !no_color };
    }

    pub fn bold(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[1m" else "";
    }
    pub fn dim(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[2m" else "";
    }
    pub fn cyan(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[1;36m" else "";
    }
    pub fn green(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[1;32m" else "";
    }
    pub fn yellow(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[1;33m" else "";
    }
    pub fn red(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[1;31m" else "";
    }
    pub fn blue(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[1;34m" else "";
    }
    pub fn magenta(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[1;35m" else "";
    }
    pub fn reset(self: Theme) []const u8 {
        return if (self.use_color) "\x1b[0m" else "";
    }

    pub fn esc(self: Theme, color: Color) []const u8 {
        return switch (color) {
            .bold => self.bold(),
            .dim => self.dim(),
            .red => self.red(),
            .green => self.green(),
            .yellow => self.yellow(),
            .blue => self.blue(),
            .magenta => self.magenta(),
            .cyan => self.cyan(),
        };
    }
};
