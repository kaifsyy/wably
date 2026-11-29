const std = @import("std");
const c = @import("c");

const Display = @import("../display/display.zig").WlDisplay;

pub const WlOutput = struct {
    wl_output: ?*c.wl_output = null,

    x: i32 = 0,
    y: i32 = 0,

    physical_width: i32 = 0,
    physical_height: i32 = 0,

    width: i32 = 0,
    height: i32 = 0,
    refresh_rate: i32 = 0,

    scale: i32 = 1,
    name: [*c]const u8 = null,
    description: [*c]const u8 = null,

    pub fn dispatcher(
        implementation: ?*const anyopaque,
        _: ?*anyopaque,
        opcode: u32,
        _: [*c]const c.wl_message,
        args: [*c]c.wl_argument,
    ) callconv(.c) c_int {
        const self: *@This() =
            @ptrCast(@alignCast(@constCast(implementation.?)));

        switch (opcode) {
            0 => {
                self.x = args[0].i;
                self.y = args[1].i;
                self.physical_width = args[2].i;
                self.physical_height = args[3].i;
            },
            1 => {
                // flags = args[0].u;
                self.width = args[1].i;
                self.height = args[2].i;
                self.refresh_rate = args[3].i;
            },
            2 => {
                // Done: compositor finished this batch of updates.
            },
            3 => {
                self.scale = args[0].i;
            },
            4 => {
                self.name = args[0].s;
            },
            5 => {
                self.description = args[0].s;
            },
            else => unreachable,
        }
        return 0;
    }
};
