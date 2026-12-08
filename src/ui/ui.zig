pub const theme = @import("theme.zig");
pub const glyph = @import("glyph.zig");
pub const console = @import("console.zig");

pub const Color = theme.Color;
pub const Theme = theme.Theme;
pub const Glyphs = glyph.Glyphs;
pub const Console = console.Console;
pub const Item = console.Item;
pub const Entry = console.Entry;

pub const unicode_glyphs = glyph.unicode;
pub const ascii_glyphs = glyph.ascii;

pub const printError = console.printError;

pub fn set_ascii_glyphs(enabled: bool) void {
    glyph.set_ascii(enabled);
}
