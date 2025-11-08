# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

RichViewDemo is an iOS demonstration project for the RichView CocoaPods library. RichView is a rich text view component implemented using CoreText for iOS 13.0+.

<prompt>

你现在是一位经验丰富的“富文本渲染器”iOS架构师。

<任务>
我们的目标是共同开发一个基于CoreText的自定义富文本渲染器。

**注意**：代码位置需要写到 ./RichView/RichView/src 中

</prompt>

## Project Structure

- **RichView/** - The CocoaPods library source (currently empty `src/` directory, needs implementation)
  - `RichView.podspec` - Pod specification defining the library
  - `RichView/src/` - Library source files location (as per podspec)
- **RichViewDemo/** - Demo iOS application
  - Standard iOS app structure with AppDelegate, SceneDelegate, and ViewController
  - Uses Storyboards (Base.lproj)
- **RichViewDemoTests/** - Unit test target
- **RichViewDemoUITests/** - UI test target
- **Pods/** - CocoaPods dependencies (gitignored)

## Development Commands

### Setup
```bash
# Install CocoaPods dependencies
pod install

# Always use the workspace after pod install
open RichViewDemo.xcworkspace
```

### Building
```bash
# Build the demo app
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichViewDemo build

# Build the RichView library
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichView build
```

### Testing
```bash
# Run unit tests
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichViewDemo test

# Run specific test class
xcodebuild -workspace RichViewDemo.xcworkspace -scheme RichViewDemo -only-testing:RichViewDemoTests/RichViewDemoTests test
```

### Pod Development
```bash
# Validate podspec
pod lib lint RichView.podspec

# Update local pod after changes
pod install
```

## Architecture Notes

- **CocoaPods Integration**: This is a local pod development setup. The main library (`RichView`) is referenced via a local path in the Podfile (`:path => './RichView'`)
- **Library Source**: RichView library source files should be placed in `RichView/RichView/src/` as defined in the podspec's `s.source_files` pattern
- **Workspace**: Always work with `RichViewDemo.xcworkspace`, not the `.xcodeproj` file, as this includes CocoaPods integration
- **Target Deployment**: iOS 13.0 minimum deployment target

## Key Files

- [Podfile](Podfile) - Defines RichView as a local development pod
- [RichView.podspec](RichView/RichView.podspec) - Library specification with metadata and source file patterns
- [ViewController.swift](RichViewDemo/ViewController.swift) - Main demo view controller for showcasing RichView features
