const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("wably", .{
        .root_source_file = b.path("src/wably.zig"),
        .optimize = optimize,
        .target = target,
    });

    const c = b.addTranslateC(.{
        .root_source_file = b.path("src/c/include.h"),
        .target = target,
        .optimize = optimize,
    });

    const enable_xkb = b.option(
        bool,
        "xkbcommon",
        "Enable xkbcommon keyboard support",
    ) orelse false;

    mod.addCSourceFile(.{ .file = b.path("src/c/protocols/wlr-layer-shell/wlr-layer-shell-protocol.c") });
    mod.addCSourceFile(.{ .file = b.path("src/c/protocols/xdg-shell/xdg-shell-protocol.c") });

    const c_mod = c.createModule();
    mod.addImport("c", c_mod);
    mod.linkSystemLibrary("wayland-client", .{});

    if (enable_xkb) {
        c.defineCMacro("WABLY_XKB", "1");
        mod.linkSystemLibrary("xkbcommon", .{});
    }

    const exe = b.addExecutable(.{
        .name = "wably-test",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/test.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    exe.root_module.addImport("wably", mod);

    b.installArtifact(exe);
}
