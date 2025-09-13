# Cling - Zig Native Project Configuration Tool

Cling is a configuration tool specifically designed for **Zig native projects** - backend services, CLI applications, libraries, and system tools. It uses a custom configuration file format (`cling.config.zig`) to generate and manage Zig project structures for native applications.

## What Cling Is For

✅ **Native Zig Projects**:
- Backend web servers and API services
- Command-line tools and utilities  
- System libraries and frameworks
- Microservices and daemons
- Database-driven applications
- Network services and protocols

❌ **Not For**:
- Frontend web applications (HTML/CSS/JS)
- Browser-based applications
- React/Vue/Angular projects

## Features

- 🚀 **Native Project Types**: Web servers, API servers, microservices, CLI tools, and libraries
- ⚙️ **Zig-Native Configuration**: Type-safe configuration format using Zig syntax
- 🏗️ **Code Generation**: Automatically generates `build.zig` and native project structure
- 🔧 **Backend-Focused**: Server settings, database integration, and native build options
- 📦 **Native Dependencies**: Organized dependency specification for Zig packages
- 🎯 **Performance-Oriented**: Optimized builds for native performance

## Installation

Build Cling from source:

```bash
zig build
```

## Quick Start

### For New Projects

1. **Initialize a new native project**:
   ```bash
   ./zig-out/bin/cling init
   ```

2. **Edit the generated `cling.config.zig`** to configure your native application

3. **Generate native project files**:
   ```bash
   ./zig-out/bin/cling build
   ```

4. **Build and run your native application**:
   ```bash
   zig build run
   ```

### For Existing Projects

1. **Navigate to your existing Zig project directory**:
   ```bash
   cd /path/to/your/existing/zig/project
   ```

2. **Initialize Cling configuration in your project**:
   ```bash
   /path/to/cling/zig-out/bin/cling init
   ```

3. **Edit `cling.config.zig`** to match your existing project structure and needs

4. **Generate/update build configuration**:
   ```bash
   /path/to/cling/zig-out/bin/cling build
   ```
   
   This will:
   - Update your `build.zig` with optimized configuration
   - Preserve your existing source files
   - Add any missing project structure

5. **Your existing project now uses Cling configuration**:
   ```bash
   zig build run
   ```

## Configuration Format

Cling uses a Zig-native configuration format in `cling.config.zig`:

```zig
const ClingConfig = struct {
    // Project metadata
    name = "my-backend-service",
    version = "0.1.0",
    description = "A high-performance native Zig backend service",
    author = "Your Name",
    
    // Native project type
    project_type = .web_server, // .web_server, .api_server, .microservice, .cli_tool, .library
    
    // Server configuration (for backend services)
    server = .{
        .port = 8080,
        .host = "localhost",
        .cors_enabled = true,
        .middleware = &[_][]const u8{
            "logging",
            "cors",
            "auth",
        },
    },
    
    // Database configuration (for data-driven apps)
    database = .{
        .enabled = true,
        .driver = "postgres", // "sqlite", "postgres", "mysql"
        .connection_string = "postgresql://localhost:5432/mydb",
    },
    
    // Native build configuration
    build = .{
        .optimize = "ReleaseFast", // Optimized for native performance
        .target = "native",
        .strip = false,
    },
    
    // Native Zig dependencies
    dependencies = &[_][]const u8{
        // "httpz",      // HTTP server
        // "sqlite",     // Database
        // "json",       // JSON parsing
    },
};

pub const cling_config = ClingConfig{};
```

## Project Types

### 🌐 Web Server
Native HTTP server applications with routing, middleware, and static file serving.

### 🔌 API Server  
RESTful API backends with authentication, validation, and database integration.

### ⚡ Microservice
Lightweight, focused services for distributed architectures.

### 🛠️ CLI Tool
Command-line applications and system utilities.

### 📚 Library
Reusable native libraries and frameworks.

## Commands

- `cling init` - Initialize a new native project with `cling.config.zig`
- `cling build` - Generate native project files from configuration
- `cling help` - Show help information

## Examples

Check the `examples/` directory for sample configurations:
- `examples/web-server/` - Native web server setup
- `examples/api-server/` - REST API backend
- `examples/cli-tool/` - Command-line utility
- `examples/library/` - Reusable library

## Why Cling?

- **Native Performance**: Optimized for system-level performance
- **Type Safety**: Zig's compile-time safety for configuration
- **Zero Dependencies**: Pure Zig implementation
- **Backend Focus**: Designed specifically for server-side and system applications
- **Rapid Prototyping**: Quickly scaffold native Zig projects

## Contributing

Contributions are welcome! Please ensure all contributions focus on native Zig project tooling and backend development workflows.

## License

MIT License - see LICENSE file for details.