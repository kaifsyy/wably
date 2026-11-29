const std = @import("std");
const c = @import("c");

const Pointer = @import("pointer.zig").Pointer;

pub fn RegisterDispatcher(Callbacks: type) type {
    return struct {
        pub fn dispatcher(
            implementation: ?*const anyopaque,
            target: ?*anyopaque,
            opcode: u32,
            message: [*c]const c.wl_message,
            args: [*c]c.wl_argument,
        ) callconv(.c) c_int {
            _ = target;
            _ = message;

            const self: *Pointer(Callbacks) =
                @ptrCast(@alignCast(@constCast(implementation)));

            switch (opcode) {
                // enter
                0 => {
                    const serial = args[0].u;
                    const surface = args[1].o;
                    const x = args[2].f;
                    const y = args[3].f;

                    self.emit(.{
                        .enter = .{
                            .serial = serial,
                            .surface = @ptrCast(surface.?),
                            .x = c.wl_fixed_to_double(x),
                            .y = c.wl_fixed_to_double(y),
                        },
                    });
                },

                // leave
                1 => {
                    const serial = args[0].u;
                    const surface = args[1].o;

                    self.emit(.{
                        .leave = .{
                            .serial = serial,
                            .surface = @ptrCast(surface.?),
                        },
                    });
                },

                // motion
                2 => {
                    const time = args[0].u;
                    const x = args[1].f;
                    const y = args[2].f;

                    self.emit(.{
                        .motion = .{
                            .time = time,
                            .x = c.wl_fixed_to_double(x),
                            .y = c.wl_fixed_to_double(y),
                        },
                    });
                },

                // button
                3 => {
                    const serial = args[0].u;
                    const time = args[1].u;
                    const button = args[2].u;
                    const state = args[3].u;

                    self.emit(.{
                        .button = .{
                            .serial = serial,
                            .time = time,
                            .button = @fromBackingInt(@intCast(button)),
                            .state = @fromBackingInt(@intCast(state)),
                        },
                    });
                },

                // axis
                4 => {
                    const time = args[0].u;
                    const axis = args[1].u;
                    const value = args[2].f;

                    self.emit(.{
                        .axis = .{
                            .time = time,
                            .axis = @fromBackingInt(@intCast(axis)),
                            .value = value,
                        },
                    });
                },

                // frame
                5 => {
                    self.emit(.frame);
                },

                // axis_source
                6 => {
                    const source = args[0].u;

                    self.emit(.{
                        .axis_source = .{
                            .source = @fromBackingInt(@intCast(source)),
                        },
                    });
                },

                // axis_stop
                7 => {
                    const time = args[0].u;
                    const axis = args[1].u;

                    self.emit(.{
                        .axis_stop = .{
                            .time = time,
                            .axis = @fromBackingInt(@intCast(axis)),
                        },
                    });
                },

                // axis_discrete
                8 => {
                    const axis = args[0].u;
                    const discrete = args[1].i;

                    self.emit(.{
                        .axis_discrete = .{
                            .axis = @fromBackingInt(@intCast(axis)),
                            .discrete = discrete,
                        },
                    });
                },

                // axis_value120
                9 => {
                    const axis = args[0].u;
                    const value120 = args[1].i;

                    self.emit(.{
                        .axis_value120 = .{
                            .axis = @fromBackingInt(@intCast(axis)),
                            .value120 = value120,
                        },
                    });
                },

                // axis_relative_direction
                10 => {
                    const axis = args[0].u;
                    const direction = args[1].u;

                    self.emit(.{
                        .axis_relative_direction = .{
                            .axis = @fromBackingInt(@intCast(axis)),
                            .direction = @fromBackingInt(@intCast(direction)),
                        },
                    });
                },

                else => unreachable,
            }

            return 0;
        }
    };
}
