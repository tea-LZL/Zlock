const std = @import("std");

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();
    while (true) {
        const now = std.time.timestamp();
        const dt = std.time.epochSecondsToDateTime(now, std.time.timeZoneOffset());
        try stdout.print("\r{:0>2}:{:0>2}:{:0>2}", .{ dt.hour, dt.minute, dt.second });
        try stdout.flush();
        std.time.sleep(1_000_000_000); // sleep for 1 second
    }
}
