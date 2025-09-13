// Example Cling Configuration for a Web Server
// This demonstrates a typical web server setup

const ClingConfig = struct {
    // Project metadata
    name = "my-web-server",
    version = "1.0.0",
    description = "A high-performance web server built with Zig",
    author = "Developer Name",
    
    // Web server project type
    project_type = .web_server,
    
    // Server configuration
    server = .{
        .port = 3000,
        .host = "0.0.0.0",
        .cors_enabled = true,
        .middleware = &[_][]const u8{
            "logging",
            "cors",
            "rate_limiting",
            "auth",
        },
    },
    
    // Database enabled for web server
    database = .{
        .enabled = true,
        .driver = "postgres",
        .connection_string = "postgresql://user:password@localhost:5432/mydb",
    },
    
    // Optimized build for production
    build = .{
        .optimize = "ReleaseFast",
        .target = "native",
        .strip = true,
    },
    
    // Web server dependencies
    dependencies = &[_][]const u8{
        "httpz",
        "postgres",
        "json",
    },
    
    dev_dependencies = &[_][]const u8{
        "testing-utils",
        "benchmark",
    },
};

// Export the configuration
pub const cling_config = ClingConfig{};