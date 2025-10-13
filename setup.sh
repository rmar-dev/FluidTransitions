#!/bin/bash

# FluidTransitions Setup Script
# Automates initial project setup
# Usage: ./setup.sh

set -e  # Exit on error

echo "🚀 FluidTransitions Setup Script"
echo "================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if we're in the right directory
if [ ! -d ".git" ]; then
    echo "${RED}❌ Error: Not in a git repository${NC}"
    echo "Please run this script from the FluidTransitions root directory"
    exit 1
fi

echo "${BLUE}📋 Step 1: Creating directory structure${NC}"
mkdir -p Sources/FluidTransitions/Core
mkdir -p Sources/FluidTransitions/MatchedTransitions
mkdir -p Sources/FluidTransitions/NavigationTransitions
mkdir -p Sources/FluidTransitions/InteractiveGestures
mkdir -p Sources/FluidTransitions/Animations
mkdir -p Sources/FluidTransitions/Collections
mkdir -p Tests/FluidTransitionsTests/Core
mkdir -p Tests/FluidTransitionsTests/Integration
mkdir -p Tests/FluidTransitionsTests/Performance
mkdir -p Examples
mkdir -p Documentation
mkdir -p .github/workflows
echo "${GREEN}✓ Directory structure created${NC}"
echo ""

echo "${BLUE}📋 Step 2: Creating Package.swift${NC}"
cat > Package.swift << 'EOF'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FluidTransitions",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "FluidTransitions",
            targets: ["FluidTransitions"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "FluidTransitions",
            dependencies: [],
            path: "Sources/FluidTransitions"
        ),
        .testTarget(
            name: "FluidTransitionsTests",
            dependencies: ["FluidTransitions"],
            path: "Tests/FluidTransitionsTests"
        ),
    ]
)
EOF
echo "${GREEN}✓ Package.swift created${NC}"
echo ""

echo "${BLUE}📋 Step 3: Creating main module file${NC}"
cat > Sources/FluidTransitions/FluidTransitions.swift << 'EOF'
import SwiftUI

/// FluidTransitions - A modern, declarative animation framework for SwiftUI
///
/// Import this framework:
/// ```swift
/// import FluidTransitions
/// ```

@_exported import SwiftUI

public let fluidTransitionsVersion = "1.0.0"
public let fluidTransitionsIdentifier = "com.rmar-dev.FluidTransitions"
EOF
echo "${GREEN}✓ Main module file created${NC}"
echo ""

echo "${BLUE}📋 Step 4: Creating .gitignore${NC}"
cat > .gitignore << 'EOF'
# Swift Package Manager
.build/
.swiftpm/

# Xcode
xcuserdata/
*.xcworkspace
!*.xcworkspace/contents.xcworkspacedata
*.xcodeproj
!*.xcodeproj/project.pbxproj
!*.xcodeproj/xcshareddata/

# macOS
.DS_Store

# SPM
Package.resolved

# Build
*.o
*.a
*.dylib

# Coverage
*.profdata
*.profraw
.build/debug/codecov/
EOF
echo "${GREEN}✓ .gitignore created${NC}"
echo ""

echo "${BLUE}📋 Step 5: Creating README.md${NC}"
cat > README.md << 'EOF'
# FluidTransitions

[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2016%2B-lightgrey.svg)](https://developer.apple.com/ios/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A modern, declarative animation framework for SwiftUI.

## 🚀 Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/rmar-dev/FluidTransitions.git", from: "1.0.0")
]
```

## 📖 Quick Start

```swift
import SwiftUI
import FluidTransitions

struct ContentView: View {
    @TransitionNamespace var transition
    
    var body: some View {
        CardView()
            .matchedTransition(id: .card, in: transition)
    }
}
```

## 📋 Requirements

- iOS 16.0+ / macOS 13.0+
- Swift 5.9+
- Xcode 15.0+

## 📄 License

MIT License
EOF
echo "${GREEN}✓ README.md created${NC}"
echo ""

echo "${BLUE}📋 Step 6: Creating LICENSE${NC}"
cat > LICENSE << 'EOF'
MIT License

Copyright (c) 2025 rmar-dev

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF
echo "${GREEN}✓ LICENSE created${NC}"
echo ""

echo "${BLUE}📋 Step 7: Creating initial test${NC}"
cat > Tests/FluidTransitionsTests/FluidTransitionsTests.swift << 'EOF'
import XCTest
@testable import FluidTransitions

final class FluidTransitionsTests: XCTestCase {
    
    func testFrameworkVersion() {
        XCTAssertEqual(fluidTransitionsVersion, "1.0.0")
    }
    
    func testFrameworkIdentifier() {
        XCTAssertEqual(fluidTransitionsIdentifier, "com.rmar-dev.FluidTransitions")
    }
}
EOF
echo "${GREEN}✓ Initial test created${NC}"
echo ""

echo "${BLUE}📋 Step 8: Creating GitHub Actions workflow${NC}"
cat > .github/workflows/tests.yml << 'EOF'
name: Tests

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  test:
    name: Test Swift Package
    runs-on: macos-14
    
    steps:
    - uses: actions/checkout@v4
    
    - name: Select Xcode
      run: sudo xcode-select -s /Applications/Xcode_15.2.app
    
    - name: Build
      run: swift build -v
    
    - name: Run tests
      run: swift test -v
EOF
echo "${GREEN}✓ GitHub Actions workflow created${NC}"
echo ""

echo "${BLUE}📋 Step 9: Creating SwiftLint config${NC}"
cat > .swiftlint.yml << 'EOF'
included:
  - Sources
  - Tests

excluded:
  - .build
  - Package.swift

line_length:
  warning: 120
  error: 150

identifier_name:
  min_length: 2
  
disabled_rules:
  - todo
EOF
echo "${GREEN}✓ SwiftLint config created${NC}"
echo ""

echo "${BLUE}📋 Step 10: Verifying package builds${NC}"
if swift build; then
    echo "${GREEN}✓ Package builds successfully!${NC}"
else
    echo "${RED}❌ Package build failed${NC}"
    exit 1
fi
echo ""

echo "${BLUE}📋 Step 11: Running tests${NC}"
if swift test; then
    echo "${GREEN}✓ Tests pass!${NC}"
else
    echo "${YELLOW}⚠ Some tests failed (this is OK for initial setup)${NC}"
fi
echo ""

echo "${GREEN}=================================${NC}"
echo "${GREEN}✅ Setup Complete!${NC}"
echo "${GREEN}=================================${NC}"
echo ""
echo "Next steps:"
echo "1. Review created files"
echo "2. Commit and push:"
echo "   ${BLUE}git add .${NC}"
echo "   ${BLUE}git commit -m \"Initial setup: Swift Package structure\"${NC}"
echo "   ${BLUE}git push origin main${NC}"
echo ""
echo "3. Create first tag:"
echo "   ${BLUE}git tag -a v0.1.0 -m \"Initial setup\"${NC}"
echo "   ${BLUE}git push origin v0.1.0${NC}"
echo ""
echo "4. Start Sprint 1 development!"
echo ""
echo "To test in another app:"
echo "  ${BLUE}import FluidTransitions${NC}"
echo ""
echo "Happy coding! 🚀"