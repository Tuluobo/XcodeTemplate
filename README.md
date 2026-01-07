# XcodeTemplate

A clean Xcode project template with iOS/macOS dual-platform support.

## Quick Start

### 1. Clone the Template

```bash
git clone https://github.com/Tuluobo/XcodeTemplate.git YourProject
cd YourProject
```

### 2. Run the Setup Script

```bash
# Provide all parameters at once
./setup_template.sh -n MyApp -a "Your Name" -b "com.yourcompany.myapp"

# Or use interactive mode
./setup_template.sh
```

### 3. Open the Project

```bash
open MyApp.xcodeproj
```

## Configuration Options

| Option | Description | Default |
|--------|-------------|---------|
| `-n, --name` | Project name (required) | - |
| `-a, --author` | Author name | Git username or system username |
| `-b, --bundle-id` | Bundle Identifier | `example.<project-name>` |

## Features

- 🍎 Supports iOS 14.0+ / macOS 11.0+
- 📱 SwiftUI app architecture
- 🔧 Pre-configured project structure
- ✨ Automated setup script

## Project Structure

```
YourProject/
├── XcodeTemplate/
│   ├── App.swift              # App entry point
│   └── Supporting Files/
│       ├── Assets.xcassets    # Asset catalog
│       ├── Preview Content/   # Preview assets
│       └── *.entitlements     # Entitlements
├── Modules/                   # Swift Package modules
│   └── App/                   # Main app module
│       └── Sources/App/
├── XcodeTemplate.xcodeproj/
├── setup_template.sh          # Setup script
└── README.md
```

## License

MIT License
