const std = @import("std");

const Hotkey = @import("./lib/Hotkey.zig");
const MessageQueue = @import("./lib/MessageQueue.zig");
const Windows = @import("./lib/Windows.zig");

pub fn main() !void {
    const modifiers = &[_]Hotkey.Modifiers{ .control, .alt };
    const key = 'M';

    const hotkey = try Hotkey.init(modifiers, key);

    defer hotkey.deinit() catch {
        std.debug.print("error: failed to deinit hotkey", .{});
    };

    var message_qeueu = MessageQueue.init();

    while (message_qeueu.next()) |message| {
        if (hotkey.fired(message)) {
            const window = try Windows.getActive();
            try window.toggle();
        }
    }
}
