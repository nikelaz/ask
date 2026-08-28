const std = @import("std");

fn getEnvVarOwned(
    allocator: std.mem.Allocator,
    environ_map: *const std.process.Environ.Map,
    key: []const u8,
) ![]u8 {
    const value = environ_map.get(key) orelse return error.EnvironmentVariableMissing;
    return allocator.dupe(u8, value);
}

fn windowsHomeFromDrive(
    allocator: std.mem.Allocator,
    environ_map: *const std.process.Environ.Map,
) ![]u8 {
    const drive = try getEnvVarOwned(allocator, environ_map, "HOMEDRIVE");
    defer allocator.free(drive);
    const path = try getEnvVarOwned(allocator, environ_map, "HOMEPATH");
    defer allocator.free(path);
    return std.fmt.allocPrint(allocator, "{s}{s}", .{ drive, path });
}

pub fn homeDirectory(
    allocator: std.mem.Allocator,
    environ_map: *const std.process.Environ.Map,
) ![]u8 {
    if (@import("builtin").os.tag == .windows) {
        return getEnvVarOwned(allocator, environ_map, "USERPROFILE") catch
            try windowsHomeFromDrive(allocator, environ_map);
    }
    return getEnvVarOwned(allocator, environ_map, "HOME");
}
