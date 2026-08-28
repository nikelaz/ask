const std = @import("std");
const Io = std.Io;

const ask = @import("ask");

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();

    var app_state = ask.AppState{
        .prompt = ""
    };

    try ask.parseArgs(arena, &init, &app_state);

    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    try stdout_writer.print("Prompt: {s}", .{app_state.prompt});

    try stdout_writer.flush();
}
