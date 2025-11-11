const std = @import("std");
const Message = @import("MessageQueue.zig").Message;

const win32 = @cImport({
    @cInclude("windows.h");
});

const Self = @This();

id: i32,

const Error = error{
    CouldNotRegisterHotkey,
    CouldNotUnregisterHotkey,
};

pub const Modifiers = enum(u16) {
    alt = win32.MOD_ALT,
    control = win32.MOD_CONTROL,
    shift = win32.MOD_SHIFT,
    gui = win32.MOD_WIN,
};

fn modifiersAsMask(modifiers: []const Modifiers) u16 {
    var mask: u16 = win32.MOD_NOREPEAT; // wait for key release.

    for (modifiers) |modifier| {
        mask |= @intFromEnum(modifier);
    }

    return mask;
}

pub fn init(modifiers: []const Modifiers, key: u8) Error!Self {
    const id: i32 = @intCast(std.time.timestamp());
    const modifier_mask = modifiersAsMask(modifiers);

    const err = win32.RegisterHotKey(null, id, modifier_mask, key) == 0;

    if (err) {
        return Error.CouldNotRegisterHotkey;
    }

    return .{ .id = id };
}

pub fn deinit(self: *const Self) Error!void {
    const err = win32.UnregisterHotKey(null, self.id) != 0;

    if (err) {
        return Error.CouldNotUnregisterHotkey;
    }
}

pub fn fired(self: *const Self, message: Message) bool {
    if (message.message != win32.WM_HOTKEY) {
        return false;
    }

    const is_fired = message.wParam == self.id;
    return is_fired;
}
