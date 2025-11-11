const win32 = @cImport({
    @cInclude("windows.h");
});

const Error = error{NoActiveWindow};

const Window = struct {
    hwnd: win32.HWND,

    const WindowError = error{
        FailedToRetrievePlacement,
        UnknownState,
    };

    const State = enum(i32) {
        normal = win32.SW_SHOWNORMAL,
        maximized = win32.SW_SHOWMAXIMIZED,
    };

    fn getState(self: *const Window) WindowError!State {
        var placement: win32.WINDOWPLACEMENT = undefined;

        const err = win32.GetWindowPlacement(self.hwnd, &placement) == 0;

        if (err) {
            return WindowError.FailedToRetrievePlacement;
        }

        const state: State = switch (placement.showCmd) {
            win32.SW_SHOWNORMAL,
            win32.SW_SHOWMAXIMIZED,
            => @enumFromInt(placement.showCmd),
            else => return WindowError.UnknownState,
        };

        return state;
    }

    pub fn toggle(self: *const Window) !void {
        const state = try self.getState();

        // I don't care about wether or not it was shown/hidden
        _ = switch (state) {
            .normal => win32.ShowWindow(self.hwnd, win32.SW_SHOWMAXIMIZED),
            .maximized => win32.ShowWindow(self.hwnd, win32.SW_RESTORE),
        };
    }
};

pub fn getActive() Error!Window {
    const hwnd = win32.GetForegroundWindow();

    if (hwnd == null) {
        return Error.NoActiveWindow;
    }

    return .{ .hwnd = hwnd };
}
