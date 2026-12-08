const std = @import("std");
const toml = @import("toml");

const PackageMeta = struct {
    name: []const u8,
    version: f32,
    authors: []const []const u8 = &.{},
};

const Dependency = struct {
    version: ?f32 = null,
    path: ?[]const u8 = null,
    git: ?[]const u8 = null,
};

const PkgManifest = struct {
    package: PackageMeta,
    dependencies: ?std.StringHashMap(Dependency) = null,
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;

    var parser = toml.Parser(PkgManifest).init(allocator);
    defer parser.deinit();

    // Dumbass remember this is for checks
    parser.options.disallow_unknown_fields = true;

    var result = parser.parseFile(init.io, "pkg.grove")
}
