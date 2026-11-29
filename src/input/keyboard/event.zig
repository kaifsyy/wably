const std = @import("std");
const c = @import("c");

const Keyboard = @import("keyboard.zig").Keyboard;

pub fn RegisterDispatcher(comptime handler: type) type {
    return struct {
        pub fn dispatcher(
            implementation: ?*const anyopaque,
            target: ?*anyopaque,
            opcode: u32,
            message: [*c]const c.wl_message,
            args: [*c]c.wl_argument,
        ) callconv(.c) c_int {
            _ = message;
            _ = target;
            const self: *Keyboard(handler) =
                @ptrCast(@alignCast(@constCast(implementation)));

            switch (opcode) {
                //keymap
                0 => {
                    const format = args[0].u;
                    const fd = args[1].h;
                    const size = args[2].u;

                    self.emit(.{
                        .keymap = .{
                            .format = @fromBackingInt(@intCast(format)),
                            .fd = @intCast(fd),
                            .size = size,
                        },
                    });
                },

                //enter
                1 => {
                    const serial = args[0].u;
                    const wl_surface = args[1].o;
                    const wl_keys: *c.wl_array = @ptrCast(args[2].a.?);

                    const keys: [*]const u32 = @ptrCast(@alignCast(wl_keys.data.?));
                    const key_count = wl_keys.size / @sizeOf(u32);

                    const key_slice = keys[0..key_count];

                    self.emit(.{
                        .enter = .{
                            .serial = serial,
                            .surface = @ptrCast(wl_surface.?),
                            .keys = key_slice,
                        },
                    });
                },

                //leave
                2 => {
                    const serial = args[0].u;
                    const wl_surface = args[1].o;
                    self.emit(.{
                        .leave = .{
                            .serial = serial,
                            .surface = @ptrCast(wl_surface.?),
                        },
                    });
                },

                //key
                3 => {
                    const serial = args[0].u;
                    const time = args[1].u;
                    const wl_key = args[2].u;
                    const state = args[3].u;

                    self.emit(.{ .key = .{
                        .key = wl_key,
                        .serial = serial,
                        .state = @fromBackingInt(@intCast(state)),
                        .time = time,
                    } });
                },

                //modifiers
                4 => {
                    const serial = args[0].u;
                    const mods_depressed = args[1].u;
                    const mods_latched = args[2].u;
                    const mods_locked = args[3].u;
                    const group = args[4].u;

                    self.emit(.{
                        .modifiers = .{
                            .serial = serial,
                            .depressed = mods_depressed,
                            .latched = mods_latched,
                            .locked = mods_locked,
                            .group = group,
                        },
                    });
                },

                //repeat_info
                5 => {
                    const rate = args[0].i;
                    const delay = args[1].i;

                    self.emit(.{
                        .repeat_info = .{
                            .rate = rate,
                            .delay = delay,
                        },
                    });
                },
                else => unreachable,
            }

            return 0;
        }
    };
}
