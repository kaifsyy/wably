const std = @import("std");
const specs = @import("spec.zig");
const c = @import("c");

pub const Global = struct {
    name: u32,
    version: u32,
};

pub const MultipleGlobal = struct {
    name: u32,
    version: u32,
    bound: bool = false,
};

pub const Globals = struct {
    wl_compositor: ?Global = null,
    wl_shm: ?Global = null,
    zwlr_layer_shell_v1: ?Global = null,
    xdg_wm_base: ?Global = null,

    wl_seat: std.ArrayList(MultipleGlobal) = .empty,
    wl_output: std.ArrayList(MultipleGlobal) = .empty,

    pub fn add(
        self: *Globals,
        allocator: std.mem.Allocator,
        interface: []const u8,
        name: u32,
        version: u32,
    ) !void {
        if (std.mem.eql(u8, interface, "wl_output")) {
            try self.wl_output.append(allocator, .{
                .name = name,
                .version = version,
            });
            return;
        }

        if (std.mem.eql(u8, interface, "wl_seat")) {
            try self.wl_seat.append(allocator, .{
                .name = name,
                .version = version,
            });
            return;
        }

        inline for (@typeInfo(@TypeOf(specs.globals)).@"struct".field_names) |field| {
            if (comptime std.mem.eql(u8, field, "wl_seat") or
                std.mem.eql(u8, field, "wl_output"))
                continue;

            if (std.mem.eql(u8, interface, field)) {
                @field(self, field) = Global{
                    .name = name,
                    .version = version,
                };
                return;
            }
        }
    }

    pub fn bindSingelton(
        self: *const Globals,
        registry: *c.wl_registry,
        comptime field: []const u8,
    ) !@field(specs.globals, field).type {
        const spec = @field(specs.globals, field);
        const global = @field(self, field) orelse
            return spec.err;

        return @ptrCast(c.wl_registry_bind(
            registry,
            global.name,
            spec.interface,
            @min(global.version, spec.max_version),
        ));
    }

    pub fn bindMultiple(
        self: *const Globals,
        registry: *c.wl_registry,
        comptime field: []const u8,
    ) !@field(specs.globals, field).type{
        const spec = @field(specs.globals, field);
        const global = @field(self, field);

        for (global.items) |*g| {
            if (!g.bound) {
                g.bound = true;
                return @ptrCast(c.wl_registry_bind(
                    registry,
                    g.name,
                    spec.interface,
                    @min(g.version, spec.max_version),
                ));
            }
        }

        return error.NoAvailableObjectProxies;
    }
};
