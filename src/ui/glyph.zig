pub const Glyphs = struct {
    ok: []const u8,
    fail: []const u8,
    branch: []const u8,
    last: []const u8,
    play: []const u8,
    dash: []const u8,
};

pub const unicode = Glyphs{
    .ok = "✓",
    .fail = "✗",
    .branch = "├──",
    .last = "└──",
    .play = "▶",
    .dash = "—",
};

pub const ascii = Glyphs{
    .ok = "+",
    .fail = "x",
    .branch = "|--",
    .last = "`--",
    .play = ">",
    .dash = "-",
};

var selected: Glyphs = unicode;

pub fn set_ascii(enabled: bool) void {
    selected = if (enabled) ascii else unicode;
}

pub fn current() Glyphs {
    return selected;
}
