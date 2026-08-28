const std = @import("std");

pub fn parseTomlString(allocator: std.mem.Allocator, input: []const u8) ![]u8 {
    var value = std.mem.trim(u8, input, " \t\r");
    if (value.len < 2 or value[0] != '"' or value[value.len - 1] != '"') {
        return error.InvalidConfig;
    }

    value = value[1 .. value.len - 1];
    const result = try allocator.alloc(u8, value.len);
    var output: usize = 0;
    var escaped = false;
    for (value) |character| {
        if (escaped) {
            switch (character) {
                '"' => result[output] = '"',
                '\\' => result[output] = '\\',
                'n' => result[output] = '\n',
                'r' => result[output] = '\r',
                't' => result[output] = '\t',
                else => {
                    allocator.free(result);
                    return error.InvalidConfig;
                },
            }
            output += 1;
            escaped = false;
        } else if (character == '\\') {
            escaped = true;
        } else {
            result[output] = character;
            output += 1;
        }
    }
    if (escaped) {
        allocator.free(result);
        return error.InvalidConfig;
    }
    return result[0..output];
}
