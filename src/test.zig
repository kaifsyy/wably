const std = @import("std");
const wl = @import("wably");

pub fn main(init: std.process.Init) !void {
    var display = try wl.Display.init(init.gpa);
    try display.discoverGlobals();

    var seat = try wl.WlSeat(null, KeyboardHandler).init(display);
    seat.dispatch();

    const compositor = try wl.WlCompositor.init(display);
    var layer_shell = try wl.ZwlrLayerShell.init(display, compositor);
    var layer_surface = try layer_shell.createLayerSurface("none", .top, null);
    try layer_surface.init(&display, 0, 20, .{
        .left = true,
        .right = true,
        .top = true,
        .bottom = false,
    });
    layer_surface.setKeyboardInteractivity(.on_demand);

    var shm = try wl.WlShm.init(display);

    const width: i32 = @intCast(layer_surface.w);
    const stride = width * 4;
    const size = stride * 20;

    var region = try shm.createRegion(@intCast(size));
    var slot = try region.createSlot(u8, width, 20, stride, .argb8888);

    for (0..slot.memory.len) |idx| {
        slot.memory[idx] = 255;
    }

    layer_surface.attach(&slot);
    layer_surface.commit();

    while (!layer_surface.closed) {
        try display.dispatch();
    }
}

const KeyboardHandler = struct {
    pub fn handleEvent(
        _: *@This(),
        message: wl.seat.Keyboard.KeyboardEvent,
    ) void {
        switch (message) {
            .key => {
                std.debug.print("key!", .{});
            },
            .enter => {
                std.debug.print("enter!\n", .{});
            },

            else => {},
        }
    }
};
