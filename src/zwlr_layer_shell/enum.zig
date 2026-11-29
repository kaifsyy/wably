const c = @import("c");

pub const Layer = enum(u32) {
    background = c.ZWLR_LAYER_SHELL_V1_LAYER_BACKGROUND,
    bottom = c.ZWLR_LAYER_SHELL_V1_LAYER_BOTTOM,
    top = c.ZWLR_LAYER_SHELL_V1_LAYER_TOP,
    overlay = c.ZWLR_LAYER_SHELL_V1_LAYER_OVERLAY,
};

pub const Anchors = packed struct(u4) {
    top: bool = false,
    bottom: bool = false,
    left: bool = false,
    right: bool = false,

    pub inline fn bits(self: @This()) u32 {
        return @intCast(@as(u4, @bitCast(self)));
    }
};

pub const KeyboardInteractivity = enum(u32) {
    none = c.ZWLR_LAYER_SURFACE_V1_KEYBOARD_INTERACTIVITY_NONE,
    exclusive = c.ZWLR_LAYER_SURFACE_V1_KEYBOARD_INTERACTIVITY_EXCLUSIVE,
    on_demand = c.ZWLR_LAYER_SURFACE_V1_KEYBOARD_INTERACTIVITY_ON_DEMAND,
};
