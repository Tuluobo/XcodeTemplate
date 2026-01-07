# AGENTS.md

This file provides guidance to AI Agents when working with code in this repository.

## Project Structure

```
YourProject/
├── XcodeTemplate/              # Main source directory
│   ├── App.swift               # App entry point (@main)
│   ├── ContentView.swift       # Root view
│   └── Supporting Files/
│       ├── Assets.xcassets     # Asset catalog (icons, colors, images)
│       ├── Preview Content/    # SwiftUI preview assets
│       └── XcodeTemplate.entitlements  # App capabilities
├── XcodeTemplate.xcodeproj/    # Xcode project configuration
└── README.md
```

## Technical Requirements

| Item | Value |
|------|-------|
| **Swift Version** | 5.0 |
| **iOS Deployment Target** | 14.0 |
| **macOS Deployment Target** | 11.0 |
| **Supported Platforms** | iOS, iPadOS, macOS |


## Conventions

### Swift File Header

All Swift files should include a standard header:

```swift
//
//  FileName.swift
//  ModuleName
//
//  Created by {Author} on YYYY/MM/DD.
//
```

### App Architecture

- **SwiftUI-based** - Uses `@main` app lifecycle
- **Multi-platform** - Supports iOS 14.0+ and macOS 11.0+
- **Single WindowGroup** - Standard window management

## Build Commands

```bash
# Build for iOS Simulator
xcodebuild -project XcodeTemplate.xcodeproj -scheme XcodeTemplate -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' build

# Build for macOS
xcodebuild -project XcodeTemplate.xcodeproj -scheme XcodeTemplate -destination 'platform=macOS' build
```

## Key Directories

| Directory | Purpose |
|-----------|---------|
| `XcodeTemplate/` | All Swift source code |
| `Supporting Files/` | Non-code resources (assets, entitlements) |
| `Assets.xcassets/` | App icons, accent colors, image assets |
| `Preview Content/` | Assets only used in SwiftUI previews |
