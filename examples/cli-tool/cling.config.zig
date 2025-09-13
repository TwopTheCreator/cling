// Example Cling Configuration for a CLI Tool
// This demonstrates a command-line application setup

const ClingConfig = struct {
    // Project metadata
    name = "my-cli-tool",
    version = "0.5.2",
    description = "A powerful command-line utility for file processing",
    author = "CLI Developer",
    
    // CLI tool project type
    project_type = .cli_tool,
    
    // Server config not needed for CLI tools
    server = .{},
    
    // Database might be used for local storage
    database = .{
        .enabled = true,
        .driver = "sqlite",
        .connection_string = "cli_data.db",
    },
    
    // Small, fast binary for CLI
    build = .{
        .optimize = "ReleaseSmall",
        .target = "native",
        .strip = true,
    },
    
    // CLI-specific dependencies
    dependencies = &[_][]const u8{
        "clap", // Command line argument parsing
        "sqlite",
        "file-utils",
    },
    
    dev_dependencies = &[_][]const u8{
        "cli-testing",
    },
};

// Export the configuration
pub const cling_config = ClingConfig{};