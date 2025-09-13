const std = @import("std");
const config = @import("config.zig");
const generator = @import("generator.zig");
const cli = @import("cli.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 2) {
        try cli.printHelp();
        return;
    }

    const command = args[1];

    if (std.mem.eql(u8, command, "init")) {
        try cli.initProject(allocator);
    } else if (std.mem.eql(u8, command, "build")) {
        try cli.buildProject(allocator);
    } else if (std.mem.eql(u8, command, "help")) {
        try cli.printHelp();
    } else {
        std.debug.print("Unknown command: {s}\n", .{command});
        try cli.printHelp();
    }
}