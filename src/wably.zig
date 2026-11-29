pub const Display = @import("display/display.zig").WlDisplay;
pub const ZwlrLayerShell = @import("zwlr_layer_shell/layer_shell.zig").ZwlrLayerShell;
pub const ZwlrLayerSurface = @import("zwlr_layer_shell/layer_surface.zig").ZwlrLayerSurface;
pub const WlCompositor = @import("display/compositor.zig").WlCompositor;
pub const WlShm = @import("shm/shm.zig").WlShm;
pub const WlSeat = @import("input/seat.zig").Seat;

pub const shm = struct {
    pub const Region = @import("shm/shm.zig").ShmRegion;

    pub const Slot = @import("shm/shm.zig").Slot;
    pub const Format = @import("shm/shm.zig").Format;
};

pub const seat = struct {
    pub const Mouse = struct {
        pub const Pointer = @import("input/mouse/pointer.zig").Pointer;
        pub const PointerEvent = @import("input/mouse/pointer.zig").PointerEvent;
    };

    pub const Keyboard = struct {
        pub const KeyboardEvent = @import("input/keyboard/keyboard.zig").KeyboardEvent;
    };
};

