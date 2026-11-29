const std = @import("std");
const global = @import("globals.zig");
const c = @import("c");

const Output = @import("../output/monitor.zig").WlOutput;

pub const WlDisplay = struct {
    display: *c.wl_display,
    registry: *c.wl_registry,
    allocator: std.mem.Allocator,

    globals: global.Globals,
    outputs: std.ArrayList(Output) = .empty,

    discovery_error: ?anyerror = null,

    pub inline fn init(allocator: std.mem.Allocator) !WlDisplay {
        const display = c.wl_display_connect(null) orelse
            return error.WaylandConnectionFailed;

        const registry = c.wl_display_get_registry(display) orelse
            return error.NoRegistry;

        return .{
            .display = display,
            .registry = registry,
            .allocator = allocator,
            .globals = .{},
        };
    }

    pub fn fillOutputs(self: *WlDisplay) !void {
        for (0..self.globals.wl_output.items.len) |idx| {
            const wl_output = try self.globals.bindMultiple(self.registry, "wl_output");
            try self.outputs.append(self.allocator, .{ .wl_output = wl_output });
            _ = c.wl_proxy_add_dispatcher(
                @ptrCast(wl_output),
                Output.dispatcher,
                @ptrCast(&self.outputs.items[idx]),
                null,
            );
        }
        try self.roundtrip();
    }

    pub inline fn discoverGlobals(self: *@This()) !void {
        _ = c.wl_proxy_add_dispatcher(
            @ptrCast(self.registry),
            registryDispatcher,
            @ptrCast(self),
            null,
        );
        try self.roundtrip();
        if (self.discovery_error) |err| return err;
    }

    pub inline fn roundtrip(self: *@This()) !void {
        if (c.wl_display_roundtrip(self.display) < 0)
            return error.RoundtripFailed;
    }

    pub inline fn dispatch(self: @This()) !void {
        if (c.wl_display_dispatch(self.display) < 0)
            return error.DispatchFailed;
    }

    pub inline fn deinit(self: @This()) void {
        c.wl_display_disconnect(self.display);
    }
};

fn registryDispatcher(
    implementation: ?*const anyopaque,
    _: ?*anyopaque,
    opcode: u32,
    _: [*c]const c.wl_message,
    args: [*c]c.wl_argument,
) callconv(.c) c_int {
    const self: *WlDisplay = @ptrCast(
        @alignCast(@constCast(implementation)),
    );

    switch (opcode) {
        0 => {
            const name = args[0].u;
            const interface = std.mem.span(args[1].s);
            const version = args[2].u;

            self.globals.add(
                self.allocator,
                interface,
                name,
                version,
            ) catch |err| {
                self.discovery_error = err;
                return -1;
            };
        },
        1 => {
            // registryGlobalHandleRemove
        },

        else => unreachable,
    }

    return 0;
}
