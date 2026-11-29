const std = @import("std");
const WlDisplay = @import("../display/display.zig").WlDisplay;
const c = @import("c");

const MFD_CLOEXEC: u32 = 0x0001;
const MFD_ALLOW_SEALING: u32 = 0x0002;

pub const Format = enum(u32) {
    c8 = 0x20203843,
    rgb332 = 0x38424752,
    bgr233 = 0x38524742,

    xrgb4444 = 0x32315258,
    xbgr4444 = 0x32314258,
    rgbx4444 = 0x32315852,
    bgrx4444 = 0x32315842,
    argb4444 = 0x32315241,
    abgr4444 = 0x32314241,
    rgba4444 = 0x32314152,
    bgra4444 = 0x32314142,

    xrgb1555 = 0x35315258,
    xbgr1555 = 0x35314258,
    rgbx5551 = 0x35315852,
    bgrx5551 = 0x35315842,
    argb1555 = 0x35315241,
    abgr1555 = 0x35314241,
    rgba5551 = 0x35314152,
    bgra5551 = 0x35314142,

    rgb565 = 0x36314752,
    bgr565 = 0x36314742,

    rgb888 = 0x34324752,
    bgr888 = 0x34324742,

    xrgb8888 = 1,
    xbgr8888 = 0x34324258,
    rgbx8888 = 0x34325852,
    bgrx8888 = 0x34325842,
    argb8888 = 0,
    abgr8888 = 0x34324241,
    rgba8888 = 0x34324152,
    bgra8888 = 0x34324142,

    xrgb2101010 = 0x30335258,
    xbgr2101010 = 0x30334258,
    rgbx1010102 = 0x30335852,
    bgrx1010102 = 0x30335842,
    argb2101010 = 0x30335241,
    abgr2101010 = 0x30334241,
    rgba1010102 = 0x30334152,
    bgra1010102 = 0x30334142,

    xrgb16161616 = 0x48345258,
    xbgr16161616 = 0x48344258,
    argb16161616 = 0x48345241,
    abgr16161616 = 0x48344241,
};

pub const WlShm = struct {
    wl_shm: *c.wl_shm,

    pub inline fn init(display: WlDisplay) !WlShm {
        return .{ .wl_shm = try display.globals.bindSingelton(
            display.registry,
            "wl_shm",
        ) };
    }

    pub fn createRegion(self: @This(), size: usize) !ShmRegion {
        const fd = try std.posix.memfd_create(
            "wl_shm",
            MFD_CLOEXEC | MFD_ALLOW_SEALING,
        );

        if (std.os.linux.ftruncate(fd, @intCast(size)) != 0) {
            return error.FtruncateFailed;
        }

        const mem = try std.posix.mmap(
            null,
            size,
            .{ .READ = true, .WRITE = true },
            .{ .TYPE = .SHARED },
            fd,
            0,
        );

        const wl_shm_pool = c.wl_shm_create_pool(
            self.wl_shm,
            fd,
            @intCast(size),
        ) orelse
            return error.WlShmPoolCreationFailed;

        return .{
            .fd = fd,
            .memory = mem,
            .wl_shm_pool = wl_shm_pool,
        };
    }
};

pub const ShmRegion = struct {
    fd: std.posix.fd_t,
    memory: []u8,
    wl_shm_pool: *c.wl_shm_pool,
    offset: usize = 0,

    // Type suppose to be the underlying memory view of the slot you need it kind helpful if you going
    // to ask for a bytes that might not be u8 type or could like Argb view type stuff
    pub fn createSlot(self: *@This(), T: type, width: i32, height: i32, stride: i32, format: Format) !Slot(T) {
        if (width <= 0 or height <= 0 or stride <= 0) return error.InvalidSize;
        const size = stride * height;

        if (self.memory.len - self.offset < size) return error.OutOfMemory;
        const offset = self.offset;
        const wl_buffer = c.wl_shm_pool_create_buffer(
            self.wl_shm_pool,
            @intCast(offset),
            width,
            height,
            stride,
            @intFromEnum(format),
        ) orelse return error.WlBufferCreationFailed;
        self.offset += @intCast(size);

        return Slot(T){
            .wl_buffer = wl_buffer,
            .memory = self.memory[offset..self.offset],
            .offset = offset,
            .width = width,
            .height = height,
            .stride = stride,
        };
    }
};

pub fn Slot(T: type) type {
    return struct {
        wl_buffer: *c.wl_buffer,
        memory: []u8,
        offset: usize,
        busy: bool = false,

        width: i32,
        height: i32,
        stride: i32,

        const listener = c.wl_buffer_listener{
            .release = handleRelease,
        };

        // Setup's the listener so you can know if the buffer is still use in my the compositor
        // or released useful when you want to reuse the buffer
        pub inline fn addListener(self: *@This()) void {
            _ = c.wl_buffer_add_listener(
                self.wl_buffer,
                &listener,
                @ptrCast(self),
            );
        }

        // returns T view that you passed before to ShmRegion
        pub inline fn pixels(self: @This()) []T {
            const bytes: []align(@alignOf(T)) u8 = @alignCast(self.memory);
            return std.mem.bytesAsSlice(T, bytes);
        }

        fn handleRelease(
            data: ?*anyopaque,
            _: ?*c.wl_buffer,
        ) callconv(.c) void {
            const slot: *Slot(T) = @ptrCast(@alignCast(data.?));
            slot.busy = false;
        }
    };
}
