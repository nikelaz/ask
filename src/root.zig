const std = @import("std");
const Io = std.Io;

const Options = struct {
    model: ?[]const u8 = null,
    prompt: []u8,
};

pub fn parseArgs(
    allocator: std.mem.Allocator,
    init: *const std.process.Init,
) !Options {
    const args = try init.minimal.args.toSlice(allocator);

    var model: ?[]const u8 = null;
    var prompt: std.ArrayList(u8) = .empty;
    var parsing_options = true;

    var i: usize = 1;
    while (i < args.len) : (i += 1) {
        const arg = args[i];

        if (parsing_options) {
            if (std.mem.eql(u8, arg, "--")) {
                parsing_options = false;
                continue;
            }

            if (std.mem.eql(u8, arg, "-m") or
                std.mem.eql(u8, arg, "--model"))
            {
                if (model != null) {
                    return error.DuplicateModel;
                }

                i += 1;

                if (i >= args.len) {
                    return error.MissingModel;
                }

                model = args[i];
                continue;
            }
        }

        if (prompt.items.len > 0) {
            try prompt.append(allocator, ' ');
        }

        try prompt.appendSlice(allocator, arg);
    }

    return .{
        .model = model,
        .prompt = prompt.items,
    };
}
