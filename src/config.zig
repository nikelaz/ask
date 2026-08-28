const std = @import("std");
const Io = std.Io;

const home = @import("./home.zig");
const toml = @import("./toml.zig");

const CONFIG_FILE_NAME = ".ask.toml";

pub const Config = struct {
    api_url: []const u8,
    api_key: []const u8,
};

fn readConfigValue(
    allocator: std.mem.Allocator,
    reader: *Io.Reader,
    label: []const u8,
) ![]u8 {
    std.debug.print("{s}: ", .{label});
    const line = (try reader.takeDelimiter('\n')) orelse return error.InputEnded;
    const value = std.mem.trim(u8, line, " \t\r");
    if (value.len == 0) return error.EmptyConfigValue;
    return allocator.dupe(u8, value);
}

pub fn createConfig(
    allocator: std.mem.Allocator,
    io: Io,
    home_dir: []const u8,
) !Config {
    std.debug.print("No config found. Enter your API settings.\n", .{});

    var input_buffer: [4096]u8 = undefined;
    var stdin_reader = Io.File.Reader.init(.stdin(), io, &input_buffer);
    const api_url = try readConfigValue(
        allocator,
        &stdin_reader.interface,
        "API URL",
    );
    errdefer allocator.free(api_url);

    const api_key = try readConfigValue(
        allocator,
        &stdin_reader.interface,
        "API key",
    );
    errdefer allocator.free(api_key);

    const path = try std.fs.path.join(allocator, &.{ home_dir, CONFIG_FILE_NAME });
    defer allocator.free(path);

    const contents = try std.fmt.allocPrint(
        allocator,
        "api_url = \"{s}\"\napi_key = \"{s}\"\n",
        .{ api_url, api_key },
    );
    defer allocator.free(contents);

    try Io.Dir.writeFile(.cwd(), io, .{
        .sub_path = path,
        .data = contents,
        .flags = .{ .exclusive = true },
    });

    return .{
        .api_url = api_url,
        .api_key = api_key,
    };
}

pub fn loadConfig(
    allocator: std.mem.Allocator,
    io: Io,
    home_dir: []const u8,
) !Config {
    const path = try std.fs.path.join(allocator, &.{ home_dir, CONFIG_FILE_NAME });
    defer allocator.free(path);

    const contents = try Io.Dir.readFileAlloc(
        .cwd(),
        io,
        path,
        allocator,
        .limited(1024 * 1024),
    );
    defer allocator.free(contents);

    var api_url: ?[]const u8 = null;
    var api_key: ?[]const u8 = null;
    errdefer {
        if (api_url) |value| allocator.free(value);
        if (api_key) |value| allocator.free(value);
    }
    var lines = std.mem.splitScalar(u8, contents, '\n');
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, " \t\r");
        if (trimmed.len == 0 or trimmed[0] == '#') continue;

        const separator = std.mem.indexOfScalar(u8, trimmed, '=') orelse
            return error.InvalidConfig;
        const name = std.mem.trim(u8, trimmed[0..separator], " \t");
        const value = try toml.parseTomlString(allocator, trimmed[separator + 1 ..]);

        if (std.mem.eql(u8, name, "api_url")) {
            if (api_url != null) {
                allocator.free(value);
                return error.DuplicateApiUrl;
            }
            api_url = value;
        } else if (std.mem.eql(u8, name, "api_key")) {
            if (api_key != null) {
                allocator.free(value);
                return error.DuplicateApiKey;
            }
            api_key = value;
        } else {
            allocator.free(value);
            return error.UnknownConfigOption;
        }
    }

    return .{
        .api_url = api_url orelse return error.MissingApiUrl,
        .api_key = api_key orelse return error.MissingApiKey,
    };
}
