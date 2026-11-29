const std = @import("std");
const c = @import("c");

const WlCompositor = @import("../../display/compositor.zig").WlCompositor;
const Dispatcher = @import("event.zig").RegisterDispatcher;

pub fn Pointer(handler: type) type {
    return struct {
        wl_pointer: ?*c.wl_pointer = null,
        surface: ?*c.wl_surface = null,
        handler: handler,

        const ds = Dispatcher(handler);

        pub fn emit(self: *@This(), message: PointerEvent) void {
            self.handler.handleEvent(message);
        }

        pub inline fn initPointerSurface(self: *@This(), wl_compositor: WlCompositor) void {
            const wl_surface = c.wl_compositor_create_surface(wl_compositor);
            self.*.surface = wl_surface;
        }

        pub inline fn setCursor(self: @This(), hostspot_x: i32, hostspot_y: i32) void {
            if (self.wl_pointer) |wl_pointer| {
                c.wl_pointer_set_cursor(
                    wl_pointer,
                    self.serial,
                    self.surface.?,
                    hostspot_x,
                    hostspot_y,
                );
            }
        }

        pub inline fn disable(self: *@This()) void {
            c.wl_pointer_release(self.wl_pointer.?);
            self.wl_pointer = null;
        }

        pub inline fn enable(self: *@This(), wl_seat: *c.wl_seat) void {
            self.wl_pointer = c.wl_seat_get_pointer(wl_seat);
            _ = c.wl_proxy_add_dispatcher(
                @ptrCast(self.wl_pointer.?),
                ds.dispatcher,
                @ptrCast(self),
                null,
            );
        }
    };
}

pub const PointerEvent = union(enum) {
    enter: struct {
        serial: u32,
        surface: *c.wl_surface,
        x: i32,
        y: i32,
    },

    leave: struct {
        serial: u32,
        surface: *c.wl_surface,
    },

    motion: struct {
        time: u32,
        x: f64,
        y: f64,
    },

    button: struct {
        serial: u32,
        time: u32,
        button: ButtonCode,
        state: ButtonState,
    },

    axis: struct {
        time: u32,
        axis: AxisType,
        value: i32,
    },

    frame,

    axis_source: struct {
        source: AxisSource,
    },

    axis_stop: struct {
        time: u32,
        axis: AxisType,
    },

    axis_discrete: struct {
        axis: AxisType,
        discrete: i32,
    },

    axis_value120: struct {
        axis: AxisType,
        value120: i32,
    },

    axis_relative_direction: struct {
        axis: AxisType,
        direction: AxisRelativeDirection,
    },
};

const AxisRelativeDirection = enum(u32) {
    identical = c.WL_POINTER_AXIS_RELATIVE_DIRECTION_IDENTICAL,
    inverted = c.WL_POINTER_AXIS_RELATIVE_DIRECTION_INVERTED,
};

const ButtonState = enum(u32) {
    released = c.WL_POINTER_BUTTON_STATE_RELEASED,
    pressed = c.WL_POINTER_BUTTON_STATE_PRESSED,
};

const AxisType = enum(u32) {
    vertical = c.WL_POINTER_AXIS_VERTICAL_SCROLL,
    horizontal = c.WL_POINTER_AXIS_HORIZONTAL_SCROLL,
};

const AxisSource = enum(u32) {
    wheel = c.WL_POINTER_AXIS_SOURCE_WHEEL,
    finger = c.WL_POINTER_AXIS_SOURCE_FINGER,
    continuous = c.WL_POINTER_AXIS_SOURCE_CONTINUOUS,
    wheel_tilt = c.WL_POINTER_AXIS_SOURCE_WHEEL_TILT,
};

const ButtonCode = enum(u32) {
    left = 0x110,
    right = 0x111,
    middle = 0x112,
    side = 0x113,
    extra = 0x114,
    forward = 0x115,
    back = 0x116,
    task = 0x117,

    _,
};
