const std = @import("std");

pub const ProjectType = enum {
    web_server,
    api_server,
    microservice,
    cli_tool,
    library,
};

pub const DatabaseConfig = struct {
    enabled: bool = false,
    driver: []const u8 = "sqlite",
    connection_string: []const u8 = "",
};

pub const ServerConfig = struct {
    port: u16 = 8080,
    host: []const u8 = "localhost",
    cors_enabled: bool = true,
    middleware: [][]const u8 = &[_][]const u8{},
};

pub const BuildConfig = struct {
    optimize: []const u8 = "ReleaseFast",
    target: []const u8 = "native",
    strip: bool = false,
};

pub const ClingConfig = struct {
    name: []const u8,
    version: []const u8 = "0.1.0",
    description: []const u8 = "",
    author: []const u8 = "",
    project_type: ProjectType,
    
    // Backend specific configurations
    server: ServerConfig = .{},
    database: DatabaseConfig = .{},
    build: BuildConfig = .{},
    
    // Dependencies
    dependencies: [][]const u8 = &[_][]const u8{},
    dev_dependencies: [][]const u8 = &[_][]const u8{},
};

pub fn parseConfig(allocator: std.mem.Allocator, file_path: []const u8) !ClingConfig {
    const file = std.fs.cwd().openFile(file_path, .{}) catch |err| switch (err) {
        error.FileNotFound => {
            std.debug.print("Error: cling.config.zig not found in current directory\n");
            return err;
        },
        else => return err,
    };
    defer file.close();

    const content = try file.readToEndAlloc(allocator, 1024 * 1024);
    defer allocator.free(content);

    return parseConfigContent(allocator, content);
}

fn parseConfigContent(allocator: std.mem.Allocator, content: []const u8) !ClingConfig {
    // Simple parser for the Zig-like configuration format
    // This is a basic implementation - in a real project you'd want a proper parser
    
    var config_result = ClingConfig{
        .name = "",
        .project_type = .web_server,
    };

    var lines = std.mem.split(u8, content, "\n");
    while (lines.next()) |line| {
        const trimmed = std.mem.trim(u8, line, " \t\r");
        if (trimmed.len == 0 or trimmed[0] == '/' or trimmed[0] == '#') continue;

        if (std.mem.indexOf(u8, trimmed, "name =")) |_| {
            if (extractStringValue(trimmed)) |value| {
                config_result.name = try allocator.dupe(u8, value);
            }
        } else if (std.mem.indexOf(u8, trimmed, "version =")) |_| {
            if (extractStringValue(trimmed)) |value| {
                config_result.version = try allocator.dupe(u8, value);
            }
        } else if (std.mem.indexOf(u8, trimmed, "description =")) |_| {
            if (extractStringValue(trimmed)) |value| {
                config_result.description = try allocator.dupe(u8, value);
            }
        } else if (std.mem.indexOf(u8, trimmed, "project_type =")) |_| {
            if (extractEnumValue(trimmed)) |value| {
                config_result.project_type = parseProjectType(value);
            }
        } else if (std.mem.indexOf(u8, trimmed, "port =")) |_| {
            if (extractNumberValue(trimmed)) |value| {
                config_result.server.port = @intCast(value);
            }
        }
    }

    return config_result;
}

fn extractStringValue(line: []const u8) ?[]const u8 {
    if (std.mem.indexOf(u8, line, "\"")) |start| {
        if (std.mem.lastIndexOf(u8, line, "\"")) |end| {
            if (start != end) {
                return line[start + 1..end];
            }
        }
    }
    return null;
}

fn extractEnumValue(line: []const u8) ?[]const u8 {
    if (std.mem.indexOf(u8, line, ".")) |start| {
        const after_dot = line[start + 1..];
        if (std.mem.indexOf(u8, after_dot, ",")) |end| {
            return after_dot[0..end];
        } else {
            return std.mem.trim(u8, after_dot, " \t\r,");
        }
    }
    return null;
}

fn extractNumberValue(line: []const u8) ?u32 {
    if (std.mem.indexOf(u8, line, "=")) |eq_pos| {
        const after_eq = std.mem.trim(u8, line[eq_pos + 1..], " \t\r,");
        return std.fmt.parseInt(u32, after_eq, 10) catch null;
    }
    return null;
}

fn parseProjectType(type_str: []const u8) ProjectType {
    if (std.mem.eql(u8, type_str, "web_server")) return .web_server;
    if (std.mem.eql(u8, type_str, "api_server")) return .api_server;
    if (std.mem.eql(u8, type_str, "microservice")) return .microservice;
    if (std.mem.eql(u8, type_str, "cli_tool")) return .cli_tool;
    if (std.mem.eql(u8, type_str, "library")) return .library;
    return .web_server; // default
}