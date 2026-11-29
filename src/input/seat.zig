const std = @import("std");
const c = @import("c");

const Pointer = @import("mouse/pointer.zig").Pointer;
const Keyboard = @import("keyboard/keyboard.zig").Keyboard;
const WlCompositor = @import("../display/compositor.zig").WlCompositor;
const WlDisplay = @import("../display/display.zig").WlDisplay;

pub fn Seat(comptime pointer_handler: ?type, keyboard_handler: ?type) type {
    const has_keyboard = keyboard_handler != null;
    const has_pointer = pointer_handler != null;

    return struct {
        wl_seat: ?*c.wl_seat = null,
        name: []const u8,

        pointer: if (has_pointer) Pointer(pointer_handler.?) else void = 
            if (has_pointer) .{ .handler = .{} } else {},
        keyboard: if (has_keyboard) Keyboard(keyboard_handler.?) else void =
            if (has_keyboard) .{ .handler = .{} } else {},

        const Self = @This();

        pub inline fn init(
            display: WlDisplay,
        ) !Self {
            const self: Self = .{
                .wl_seat = try display.globals.bindMultiple(
                    display.registry,
                    "wl_seat",
                ),
                .name = "none"
            };

            return self;
        }

        pub inline fn dispatch(self: *@This()) void {
            _ = c.wl_proxy_add_dispatcher(
                @ptrCast(self.wl_seat),
                seatDispatcher,
                @ptrCast(self),
                null,
            );
        }

        fn seatDispatcher(
            implementation: ?*const anyopaque,
            target: ?*anyopaque,
            opcode: u32,
            _: ?*const c.wl_message,
            args: ?*c.wl_argument,
        ) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(@constCast(implementation.?)));
            const wl_seat: *c.wl_seat = @ptrCast(target.?);

            switch (opcode) {
                0 => {
                    const capabilities = if (args) |arg| arg.u else return 0;

                    if (comptime has_pointer) {
                        if ((capabilities & c.WL_SEAT_CAPABILITY_POINTER) != 0) {
                            if (self.pointer.wl_pointer == null) {
                                self.pointer.enable(wl_seat);
                            }
                        } else {
                            if (self.pointer.wl_pointer != null) {
                                self.pointer.disable();
                            }
                        }
                    }

                    if (comptime has_keyboard) {
                        if ((capabilities & c.WL_SEAT_CAPABILITY_KEYBOARD) != 0) {
                            if (self.keyboard.wl_keyboard == null) {
                                self.keyboard.enable(wl_seat);
                            }
                        } else {
                            if (self.keyboard.wl_keyboard != null) {
                                self.keyboard.disable();
                            }
                        }
                    }
                },

                1 => {
                    self.name = std.mem.span(args.?.s.?);
                },

                else => unreachable,
            }

            return 0;
        }
    };
}
