const std = @import("std");
const e = @import("enum.zig");
const c = @import("c");

const WlDisplay = @import("../display/display.zig").WlDisplay;
const WlCompositor = @import("../display/compositor.zig").WlCompositor;
const ZwlrLayerSurface = @import("layer_surface.zig").ZwlrLayerSurface;

pub const ZwlrLayerShell = struct {
    compositor: WlCompositor,
    zwlr_layer_shell_v1: *c.zwlr_layer_shell_v1,

    pub inline fn init(display: WlDisplay, compositor: WlCompositor) !ZwlrLayerShell {
        return .{
            .compositor = compositor,
            .zwlr_layer_shell_v1 = try display.globals.bindSingelton(
                display.registry,
                "zwlr_layer_shell_v1",
            ),
        };
    }

    pub inline fn createLayerSurface(
        self: @This(),
        arg_namespace: [:0]const u8,
        layer: e.Layer,
        monitor: ?*c.wl_output,
    ) !ZwlrLayerSurface {
        const wl_surface = try self.compositor.CreateSurface();
        const zwlr_layer_surface_v1 = c.zwlr_layer_shell_v1_get_layer_surface(
            self.zwlr_layer_shell_v1,
            wl_surface,
            monitor,
            @backingInt(layer),
            arg_namespace.ptr,
        ) orelse return error.ZwlrLayerSurfaceCreationFailed;

        return .{
            .wl_surface = wl_surface,
            .zwlr_layer_surface_v1 = zwlr_layer_surface_v1,
        };
    }
};
