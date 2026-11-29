const c = @import("c");

pub const Spec = struct {
    max_version: u32,
    interface: *const c.wl_interface,
    type: type,
    err: anyerror,
};

pub const globals = .{
    .wl_compositor = Spec{
        .max_version = 4,
        .interface = &c.wl_compositor_interface,
        .type = *c.wl_compositor,
        .err = error.WlCompositorUnavailable,
    },
    .wl_shm = Spec{
        .max_version = 1,
        .interface = &c.wl_shm_interface,
        .type = *c.wl_shm,
        .err = error.WlShmUnavailable,
    },
    .zwlr_layer_shell_v1 = Spec{
        .max_version = 4,
        .interface = &c.zwlr_layer_shell_v1_interface,
        .type = *c.zwlr_layer_shell_v1,
        .err = error.ZwlrLayerShellV1Unavailable,
    },
    .xdg_wm_base = Spec{
        .max_version = 6,
        .interface = &c.xdg_wm_base_interface,
        .type = *c.xdg_wm_base,
        .err = error.XdgWmBaseUnavailable,
    },
    .wl_seat = Spec{
        .max_version = 10,
        .interface = &c.wl_seat_interface,
        .type = *c.wl_seat,
        .err = error.WlSeatUnavailable,
    },
    .wl_output = Spec{
        .max_version = 4,
        .interface = &c.wl_output_interface,
        .type = *c.wl_output,
        .err = error.WlOutputUnavailable,
    },
};
