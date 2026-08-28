const std = @import("std");
const Io = std.Io;

const args = @import("./args.zig");
const api = @import("./api.zig");
const home = @import("./home.zig");
const config = @import("./config.zig");

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(
        .stdout(),
        io,
        &stdout_buffer
    );
    const stdout_writer = &stdout_file_writer.interface;

    const home_dir = home.homeDirectory(
        arena,
        init.environ_map
    ) catch |err| {
        std.debug.print("Failed to get home directory: {}\n", .{err});
        return;
    };

    std.debug.print("Home Directory: {s}\n", .{home_dir});

    const options = try args.parse(arena, init);

    if (options.model) |model| {
        try stdout_writer.print("Model: {s}\n", .{model});
    }

    const conf = load_config: {
        break :load_config config.loadConfig(
            arena,
            io,
            home_dir,
        ) catch |err| {
            if (err == error.FileNotFound) {
                break :load_config config.createConfig(
                    arena,
                    io,
                    home_dir,
                ) catch |create_err| {
                    std.debug.print(
                        "Failed to create config in home dir {s}: {}\n",
                        .{ home_dir, create_err },
                    );
                    return;
                };
            }
            std.debug.print(
                "Failed to load config (.ask.toml) from home dir {s}: {}\n",
                .{ home_dir, err },
            );
            return;
        };
    };

    const answer =  try api.ask(
        arena,
        init,
        conf,
        "deepseek/deepseek-v4-flash-0731",
        "Ahoy!"
    );

    try stdout_writer.print("{s}", .{answer});

    try stdout_writer.flush();
}
