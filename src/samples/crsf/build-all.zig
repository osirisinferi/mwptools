const std = @import("std");
const zon = @import("build.zig.zon");

const targets: []const std.Target.Query = &.{
    .{ .cpu_arch = .x86_64, .os_tag = .linux, .abi = .musl },
    .{ .cpu_arch = .x86_64, .os_tag = .linux, .abi = .gnu },
    .{ .cpu_arch = .aarch64, .os_tag = .linux },
    .{ .cpu_arch = .aarch64, .os_tag = .macos },
    .{ .cpu_arch = .x86_64, .os_tag = .windows },
    .{ .cpu_arch = .x86_64, .os_tag = .freebsd },
};

pub fn build(b: *std.Build) !void {
    const optimize = b.standardOptimizeOption(.{});
    for (targets) |t| {
        const reader = b.addModule("reader", .{ .root_source_file = b.path("src/reader.zig") });
        const parser = b.addModule("parser", .{ .root_source_file = b.path("src/parser.zig") });
        const options = b.addOptions();

        const exe = b.addExecutable(.{
            .name = "zrsfreader",
            .root_module = b.createModule(.{
                .root_source_file = b.path("src/main.zig"),
                .target = b.resolveTargetQuery(t),
                .optimize = optimize,
                .strip = true,
                .single_threaded = true,
            }),
        });

        exe.root_module.addImport("reader", reader);
        reader.addImport("parser", parser);
        exe.root_module.addImport("args", b.dependency("args", .{
            .target = b.resolveTargetQuery(t),
            .optimize = optimize,
        }).module("args"));
        options.addOption([]const u8, "version", zon.version);
        exe.root_module.addOptions("config", options);

        const target_output = b.addInstallArtifact(exe, .{
            .dest_dir = .{
                .override = .{
                    .custom = try t.zigTriple(b.allocator),
                },
            },
        });

        b.getInstallStep().dependOn(&target_output.step);
    }
}
