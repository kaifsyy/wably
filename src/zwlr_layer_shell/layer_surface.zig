const c = @import("c");
const e = @import("enum.zig");

const WlDisplay = @import("../display/display.zig").WlDisplay;
const dispatcher = @import("dispatcher.zig").layerSurfaceDispatcher;

pub const ZwlrLayerSurface = struct {
    wl_surface: *c.wl_surface,
    zwlr_layer_surface_v1: *c.zwlr_layer_surface_v1,

    w: u32 = 0,
    h: u32 = 0,
    configured: bool = false,
    closed: bool = false,

    /// This is just helpful wrapper for the first commit
    /// you could do it yourself by calling the addDispatcher first
    /// then setSize finally commit then block until cofigured is true
    ///
    /// or you can just can just use this wrapper directly
    pub inline fn init(self: *@This(), display: *WlDisplay, width: u32, height: u32, anchors: e.Anchors) !void {
        self.addDispatcher();
        self.setSize(width, height);
        self.setAnchors(anchors);
        self.commit();

        while (!self.configured) {
            try display.dispatch();
        }
    }

    pub inline fn addDispatcher(self: *@This()) void {
        _ = c.wl_proxy_add_dispatcher(
            @ptrCast(self.zwlr_layer_surface_v1),
            dispatcher,
            @ptrCast(self),
            null,
        );
    }

    pub inline fn setLayer(self: @This(), layer: e.Layer) void {
        c.zwlr_layer_surface_v1_set_layer(
            self.zwlr_layer_surface_v1,
            @backingInt(layer),
        );
    }

    pub inline fn setSize(self: @This(), w: u32, h: u32) void {
        c.zwlr_layer_surface_v1_set_size(
            self.zwlr_layer_surface_v1,
            w,
            h,
        );
    }

    pub inline fn setAnchors(self: @This(), anchors: e.Anchors) void {
        c.zwlr_layer_surface_v1_set_anchor(
            self.zwlr_layer_surface_v1,
            anchors.bits(),
        );
    }

    pub inline fn commit(self: @This()) void {
        c.wl_surface_commit(self.wl_surface);
    }

    pub inline fn setKeyboardInteractivity(self: @This(), keyboard_interactivity: e.KeyboardInteractivity) void {
        _ = c.zwlr_layer_surface_v1_set_keyboard_interactivity(
            self.zwlr_layer_surface_v1,
            @backingInt(keyboard_interactivity),
        );
    }

    pub inline fn attach(self: @This(), slot: anytype) void {
        c.wl_surface_attach(
            self.wl_surface,
            slot.wl_buffer,
            0,
            0,
        );
    }

    pub inline fn damage(
        self: @This(),
        x: i32,
        y: i32,
        width: u32,
        height: u32,
    ) void {
        c.wl_surface_damage_buffer(
            self.wl_surface,
            x,
            y,
            @intCast(width),
            @intCast(height),
        );
    }
};
