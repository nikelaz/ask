const std = @import("std");
const Io = std.Io;

const config = @import("./config.zig");

// @TODO (nl): Consider streaming output, at least as an option
pub fn ask(
    allocator: std.mem.Allocator,
    init: std.process.Init,
    conf: config.Config,
    model: []const u8,
    prompt: []const u8,
) ![]const u8 {
    const io = init.io;

    const authorization = try std.fmt.allocPrint(
        allocator,
        "Bearer {s}",
        .{conf.api_key}
    );
    defer allocator.free(authorization);

    var client: std.http.Client = .{
        .allocator = allocator,
        .io = io
    };
    defer client.deinit();

    // @TODO (nl): This should evenrually support a system prompt (somehow)
    const body = try std.json.Stringify.valueAlloc(allocator, .{
        .model = model,
        .reasoning_effort = "low",
        .messages = &.{
            .{ .role = "user", .content = prompt },
        },
    }, .{});

    var response_body: Io.Writer.Allocating = .init(allocator);
    defer response_body.deinit();

    const result = try client.fetch(.{
        .location = .{ .url = conf.api_url },
        .method = .POST,
        .payload = body,
        .extra_headers = &.{
            .{ .name = "Authorization", .value = authorization },
            .{ .name = "Content-Type", .value = "application/json" },
        },
        .response_writer = &response_body.writer,
    });

    // @TODO (nl): Graceful error handling in case the API responds with != 200 
    std.debug.print("api call status: {}\n", .{result.status});

    const raw = response_body.written();

    var parsed = try std.json.parseFromSlice(std.json.Value, allocator, raw, .{});
    defer parsed.deinit();

    // @TODO (nl): I need to spend more time investigating the response 
    const choices = parsed.value.object.get("choices").?.array;
    const message = choices.items[0].object.get("message").?.object;

    if (message.get("content")) |content| {
        if (content != .null) {
            return content.string;
        }
    }

    return "";
}
