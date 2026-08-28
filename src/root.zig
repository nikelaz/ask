const std = @import("std");
const Io = std.Io;

pub fn printMessage(writer: *Io.Writer) Io.Writer.Error!void {
    try writer.print("Hello!", .{});
}
