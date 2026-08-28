const std = @import("std");
const Io = std.Io;

pub const AppState = struct {
    prompt: []const u8,
};

pub fn printMessage(writer: *Io.Writer) Io.Writer.Error!void {
    try writer.print("Hello!", .{});
}

pub fn parseArgs(arena: std.mem.Allocator, init: *const std.process.Init, app_state: *AppState) !void {
    const args = try init.minimal.args.toSlice(arena);
    const prompt = try std.mem.join(arena, " ", args[1..]);
    app_state.prompt = prompt;
}
