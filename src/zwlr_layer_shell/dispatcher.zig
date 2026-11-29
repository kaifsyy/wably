const std = @import("std");
const c = @import("c");

const ZwlrLayerSurface = @import("layer_surface.zig").ZwlrLayerSurface;

pub fn layerSurfaceDispatcher(
    implementation: ?*const anyopaque,
    _: ?*anyopaque,
    opcode: u32,
    _: [*c]const c.wl_message,
    args: [*c]c.wl_argument,
) callconv(.c) c_int {
    const self: *ZwlrLayerSurface = @ptrCast(
        @alignCast(@constCast(implementation.?)),
    );

    switch (opcode) {
        0 => {
            const serial = args[0].u;
            const width = args[1].u;
            const height = args[2].u;

            self.w = width;
            self.h = height;

            c.zwlr_layer_surface_v1_ack_configure(
                self.zwlr_layer_surface_v1,
                serial,
            );

            self.configured = true;
        },
        1 => {
            self.closed = true;
        },
        else => unreachable,
    }

    return 0;
}
