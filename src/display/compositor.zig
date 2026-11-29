const std = @import("std");
const WlDisplay = @import("display.zig").WlDisplay;
const c = @import("c");

fn CallbackContext(comptime Data: type, comptime func: anytype) type {
    return struct {
        fn done(
            raw: ?*anyopaque,
            callback: ?*c.wl_callback,
            time: u32,
        ) callconv(.c) void {
            const data: Data = @ptrCast(@alignCast(raw.?));
            @call(.auto, func, .{ data, time });
            c.wl_callback_destroy(callback.?);
        }

        const listener = c.wl_callback_listener{
            .done = done,
        };
    };
}

pub const WlCompositor = struct {
    wl_compositor: *c.wl_compositor,

    pub inline fn init(display: WlDisplay) !WlCompositor {
        return .{ .wl_compositor = try display.globals.bindSingelton(
            display.registry,
            "wl_compositor",
        ) };
    }

    pub inline fn CreateSurface(self: @This()) !*c.wl_surface {
        const surface = c.wl_compositor_create_surface(self.wl_compositor) orelse
            return error.SurfaceCreationFailed;
        return surface;
    }

    pub fn requestFrame(_: @This(), obj: anytype, data: anytype, func: anytype) void {
        comptime {
            if (!@hasField(@TypeOf(obj), "wl_surface")) {
                @compileError("The obj passed to requestFrame doesn't have the field wl_surface");
            }
        }

        const Context = CallbackContext(@TypeOf(data), func);
        const callback = c.wl_surface_frame(obj.wl_surface);
        _ = c.wl_callback_add_listener(
            callback,
            &Context.listener,
            @ptrCast(data),
        );
    }
};
