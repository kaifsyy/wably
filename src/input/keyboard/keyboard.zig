const std = @import("std");
const events = @import("event.zig");
const c = @import("c");

//provide a struct with a handleEvent named function that takes KeyboardMessage
//as the parameter
pub fn Keyboard(comptime handler: type) type {
    return struct {
        wl_keyboard: ?*c.wl_keyboard = null,
        handler: handler,

        const Self = @This();
        const ds = events.RegisterDispatcher(handler);

        pub inline fn emit(self: *Self, message: KeyboardEvent) void {
            self.handler.handleEvent(message);
        }

        pub inline fn enable(self: *Self, wl_seat: *c.wl_seat) void {
            self.wl_keyboard = c.wl_seat_get_keyboard(wl_seat);
            _ = c.wl_proxy_add_dispatcher(
                @ptrCast(self.wl_keyboard.?),
                ds.dispatcher,
                @ptrCast(self),
                null,
            );
        }

        pub inline fn disable(self: *Self) void {
            if (self.wl_keyboard) |wl_keyboard| {
                _ = c.wl_keyboard_release(wl_keyboard);
                self.wl_keyboard = null;
            }
        }
    };
}

pub const KeyboardEvent = union(enum) {
    key: struct {
        serial: u32,
        time: u32,
        key: u32,
        state: KeyState,
    },

    enter: struct {
        serial: u32,
        surface: *c.wl_surface,
        keys: []const u32,
    },

    keymap: struct {
        format: KeymapFormat,
        fd: std.posix.fd_t,
        size: u32,
    },

    leave: struct {
        serial: u32,
        surface: *c.wl_surface,
    },

    modifiers: struct {
        serial: u32,
        depressed: u32,
        latched: u32,
        locked: u32,
        group: u32,
    },

    repeat_info: struct {
        rate: i32,
        delay: i32,
    },
};

pub const KeymapFormat = enum(u32) {
    no_keymap = 0,
    xkb_v1 = 1,
};

pub const KeyState = enum(u32) {
    released = c.WL_KEYBOARD_KEY_STATE_RELEASED,
    pressed = c.WL_KEYBOARD_KEY_STATE_PRESSED,
    repeated = c.WL_KEYBOARD_KEY_STATE_REPEATED,
};
