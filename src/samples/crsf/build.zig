const std = @import("std");
const zon = @import("build.zig.zon");

pub fn build(b: *std.Build) !void {
    const optimize = b.standardOptimizeOption(.{});
    const target = b.standardTargetOptions(.{});
    const reader = b.addModule("reader", .{ .root_source_file = b.path("src/reader.zig") });
    const parser = b.addModule("parser", .{ .root_source_file = b.path("src/parser.zig") });
    const options = b.addOptions();

    const exe = b.addExecutable(.{
        .name = "crsfparser",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .optimize = optimize,
            .target = target,
            .strip = true,
            .single_threaded = true,
            .unwind_tables = .none,
        }),
    });
    exe.root_module.addImport("reader", reader);
    exe.root_module.addImport("parser", parser);
    exe.root_module.addImport("args", b.dependency("args", .{ .target = target, .optimize = optimize }).module("args"));
    options.addOption([]const u8, "version", zon.version);
    exe.root_module.addOptions("config", options);

    b.installArtifact(exe);
}
