// Example Cling Configuration for a Library
// This demonstrates a reusable library setup

const ClingConfig = struct {
    // Project metadata
    name = "my-utility-library",
    version = "1.2.3",
    description = "A collection of utility functions for Zig applications",
    author = "Library Author",
    
    // Library project type
    project_type = .library,
    
    // No server configuration needed for libraries
    server = .{},
    
    // Libraries typically don't need databases
    database = .{
        .enabled = false,
        .driver = "",
        .connection_string = "",
    },
    
    // Optimized for library distribution
    build = .{
        .optimize = "ReleaseSafe",
        .target = "native",
        .strip = false, // Keep symbols for debugging
    },
    
    // Minimal dependencies for libraries
    dependencies = &[_][]const u8{
        // Keep dependencies minimal for libraries
    },
    
    dev_dependencies = &[_][]const u8{
        "testing-framework",
        "benchmark-tools",
    },
};

// Export the configuration
pub const cling_config = ClingConfig{};