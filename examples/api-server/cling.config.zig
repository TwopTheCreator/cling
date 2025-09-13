// Example Cling Configuration for an API Server
// This demonstrates a REST API server setup

const ClingConfig = struct {
    // Project metadata
    name = "my-api-server",
    version = "2.1.0",
    description = "RESTful API server with authentication and database integration",
    author = "API Team",
    
    // API server project type
    project_type = .api_server,
    
    // API server configuration
    server = .{
        .port = 8080,
        .host = "localhost",
        .cors_enabled = true,
        .middleware = &[_][]const u8{
            "logging",
            "cors",
            "auth",
            "validation",
            "rate_limiting",
        },
    },
    
    // Database configuration for API
    database = .{
        .enabled = true,
        .driver = "sqlite",
        .connection_string = "api_database.db",
    },
    
    // Development build for debugging
    build = .{
        .optimize = "Debug",
        .target = "native",
        .strip = false,
    },
    
    // API-specific dependencies
    dependencies = &[_][]const u8{
        "httpz",
        "sqlite",
        "jwt",
        "bcrypt",
    },
    
    dev_dependencies = &[_][]const u8{
        "api-testing",
        "mock-db",
    },
};

// Export the configuration
pub const cling_config = ClingConfig{};