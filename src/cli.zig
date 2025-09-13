const std = @import("std");
const config = @import("config.zig");
const generator = @import("generator.zig");

pub fn printHelp() !void {
    const help_text =
        \\Cling - Zig Native Project Configuration Tool
        \\
        \\USAGE:
        \\    cling <COMMAND>
        \\
        \\COMMANDS:
        \\    init     Initialize a new native Zig project with cling.config.zig
        \\    build    Generate native project files from cling.config.zig
        \\    help     Show this help message
        \\
        \\WORKFLOW:
        \\    For new projects:
        \\        1. cling init          # Create cling.config.zig
        \\        2. Edit configuration  # Customize your project
        \\        3. cling build         # Generate project files
        \\        4. zig build run       # Build and run
        \\
        \\    For existing projects:
        \\        1. cd your-project     # Navigate to existing project
        \\        2. cling init          # Add cling.config.zig
        \\        3. Edit configuration  # Match existing project
        \\        4. cling build         # Update build.zig
        \\        5. zig build run       # Use new configuration
        \\
        \\EXAMPLES:
        \\    cling init                 # Create a new native project config
        \\    cling build                # Generate native project files
        \\    
        \\    # For existing projects:
        \\    cd my-existing-project && cling init && cling build
        \\
    ;
    
    std.debug.print("{s}", .{help_text});
}

pub fn initProject(allocator: std.mem.Allocator) !void {
    _ = allocator;
    
    // Check if cling.config.zig already exists
    if (std.fs.cwd().openFile("cling.config.zig", .{})) |file| {
        file.close();
        std.debug.print("Error: cling.config.zig already exists in current directory\n");
        return;
    } else |_| {
        // File doesn't exist, we can create it
    }

    const config_template =
        \\// Cling Configuration File
        \\// This file defines the configuration for your Zig backend project
        \\
        \\const ClingConfig = struct {
        \\    // Project metadata
        \\    name = "my-backend-project",
        \\    version = "0.1.0",
        \\    description = "A Zig backend project configured with Cling",
        \\    author = "Your Name",
        \\    
        \\    // Project type determines the generated structure
        \\    project_type = .web_server, // .web_server, .api_server, .microservice, .cli_tool, .library
        \\    
        \\    // Server configuration (for web/api projects)
        \\    server = .{
        \\        .port = 8080,
        \\        .host = "localhost",
        \\        .cors_enabled = true,
        \\        .middleware = &[_][]const u8{
        \\            "logging",
        \\            "cors",
        \\            "auth",
        \\        },
        \\    },
        \\    
        \\    // Database configuration
        \\    database = .{
        \\        .enabled = false,
        \\        .driver = "sqlite", // "sqlite", "postgres", "mysql"
        \\        .connection_string = "database.db",
        \\    },
        \\    
        \\    // Build configuration
        \\    build = .{
        \\        .optimize = "ReleaseFast", // "Debug", "ReleaseSafe", "ReleaseFast", "ReleaseSmall"
        \\        .target = "native",
        \\        .strip = false,
        \\    },
        \\    
        \\    // Dependencies (future feature)
        \\    dependencies = &[_][]const u8{
        \\        // "httpz",
        \\        // "sqlite",
        \\    },
        \\    
        \\    dev_dependencies = &[_][]const u8{
        \\        // "testing-utils",
        \\    },
        \\};
        \\
        \\// Export the configuration
        \\pub const cling_config = ClingConfig{};
        \\
    ;

    const file = try std.fs.cwd().createFile("cling.config.zig", .{});
    defer file.close();

    try file.writeAll(config_template);

    std.debug.print("✅ Created cling.config.zig\n");
    std.debug.print("📝 Edit the configuration file to match your project needs\n");
    std.debug.print("🚀 Run 'cling build' to generate your project files\n");
}

pub fn buildProject(allocator: std.mem.Allocator) !void {
    std.debug.print("🔧 Building project from cling.config.zig...\n");

    // Check if this is an existing project
    const has_existing_build = std.fs.cwd().openFile("build.zig", .{}) catch |err| switch (err) {
        error.FileNotFound => false,
        else => return err,
    } != false;
    
    if (has_existing_build) {
        std.debug.print("📁 Existing build.zig detected - will be updated with Cling configuration\n");
    }

    // Parse the configuration
    const cling_config = config.parseConfig(allocator, "cling.config.zig") catch |err| {
        std.debug.print("❌ Failed to parse cling.config.zig: {}\n", .{err});
        return;
    };

    std.debug.print("📋 Project: {s} v{s}\n", .{ cling_config.name, cling_config.version });
    std.debug.print("🎯 Type: {s}\n", .{@tagName(cling_config.project_type)});

    // Backup existing build.zig if it exists
    if (has_existing_build) {
        std.fs.cwd().copyFile("build.zig", std.fs.cwd(), "build.zig.backup", .{}) catch {};
        std.debug.print("💾 Backed up existing build.zig to build.zig.backup\n");
    }

    // Generate build.zig
    const build_content = try generator.generateBuildZig(allocator, cling_config);
    defer allocator.free(build_content);

    const build_file = try std.fs.cwd().createFile("build.zig", .{});
    defer build_file.close();
    try build_file.writeAll(build_content);

    if (has_existing_build) {
        std.debug.print("✅ Updated build.zig with Cling configuration\n");
    } else {
        std.debug.print("✅ Generated build.zig\n");
    }

    // Create src directory if it doesn't exist
    std.fs.cwd().makeDir("src") catch |err| switch (err) {
        error.PathAlreadyExists => {},
        else => return err,
    };

    // Check if main source files already exist
    const main_file_path = switch (cling_config.project_type) {
        .library => "src/lib.zig",
        else => "src/main.zig",
    };
    
    const has_existing_main = std.fs.cwd().openFile(main_file_path, .{}) catch |err| switch (err) {
        error.FileNotFound => false,
        else => return err,
    } != false;

    // Generate main source file
    if (!has_existing_main) {
        const main_content = try generator.generateMainZig(allocator, cling_config);
        defer allocator.free(main_content);

        const main_file = try std.fs.cwd().createFile(main_file_path, .{});
        defer main_file.close();
        try main_file.writeAll(main_content);

        std.debug.print("✅ Generated {s}\n", .{main_file_path});
    } else {
        std.debug.print("📁 Existing {s} preserved\n", .{main_file_path});
    }


    // Generate additional files based on project type
    switch (cling_config.project_type) {
        .web_server, .api_server, .microservice => {
            try generateServerFiles(allocator, cling_config);
        },
        else => {},
    }

    if (has_existing_build or has_existing_main) {
        std.debug.print("🎉 Existing project updated with Cling configuration!\n");
        std.debug.print("📁 Your existing source files have been preserved\n");
    } else {
        std.debug.print("🎉 Project generation complete!\n");
    }
    std.debug.print("📁 Project structure created for: {s}\n", .{@tagName(cling_config.project_type)});
    std.debug.print("🔨 Run 'zig build' to compile your project\n");
    std.debug.print("🚀 Run 'zig build run' to start your application\n");
}

fn generateServerFiles(allocator: std.mem.Allocator, cling_config: config.ClingConfig) !void {
    _ = allocator;
    _ = cling_config;
    
    // Check if README already exists
    const has_readme = std.fs.cwd().openFile("README.md", .{}) catch |err| switch (err) {
        error.FileNotFound => false,
        else => return err,
    } != false;
    
    if (has_readme) {
        std.debug.print("📁 Existing README.md preserved\n");
        return;
    }
    
    // Create a simple README
    const readme_content =
        \\# Backend Project
        \\
        \\Generated by Cling - Zig Backend Configuration Tool
        \\
        \\## Getting Started
        \\
        \\1. Build the project:
        \\   ```
        \\   zig build
        \\   ```
        \\
        \\2. Run the server:
        \\   ```
        \\   zig build run
        \\   ```
        \\
        \\## Configuration
        \\
        \\Edit `cling.config.zig` to modify your project settings, then run `cling build` to regenerate files.
        \\
    ;

    const readme_file = try std.fs.cwd().createFile("README.md", .{});
    defer readme_file.close();
    try readme_file.writeAll(readme_content);

    std.debug.print("✅ Generated README.md\n");
}