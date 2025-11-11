const win32 = @cImport({
    @cInclude("windows.h");
});

const Self = @This();
pub const Message = win32.MSG;

message: Message,

pub fn init() Self {
    return .{ .message = undefined };
}

pub fn next(self: *Self) ?Message {
    const success = win32.GetMessageW(&self.message, null, 0, 0) != 0;

    if (success) {
        return self.message;
    } else {
        return null;
    }
}
