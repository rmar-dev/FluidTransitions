#!/bin/bash

# FluidTransitions Development Helper Script
# Quick commands for common development tasks

case "$1" in
  demo)
    echo "🚀 Opening DemoApp..."
    cd DemoApp && open DemoApp.xcodeproj
    ;;
  build)
    echo "🔨 Building framework..."
    swift build
    if [ $? -eq 0 ]; then
      echo "✅ Framework built successfully"
      echo ""
      echo "🔨 Building demo app..."
      cd DemoApp && xcodebuild -project DemoApp.xcodeproj -scheme DemoApp -configuration Debug -destination 'generic/platform=iOS Simulator' build CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO -quiet
      if [ $? -eq 0 ]; then
        echo "✅ Demo app built successfully"
      else
        echo "❌ Demo app build failed"
        exit 1
      fi
    else
      echo "❌ Framework build failed"
      exit 1
    fi
    ;;
  test)
    echo "🧪 Running tests..."
    swift test
    ;;
  clean)
    echo "🧹 Cleaning build artifacts..."
    rm -rf .build
    echo "✅ Cleaned"
    ;;
  package)
    echo "📦 Opening package in Xcode..."
    open Package.swift
    ;;
  *)
    echo "FluidTransitions Development Helper"
    echo ""
    echo "Usage: ./dev.sh [command]"
    echo ""
    echo "Commands:"
    echo "  demo    - Open demo app in Xcode"
    echo "  build   - Build framework and demo app"
    echo "  test    - Run tests"
    echo "  clean   - Clean build artifacts"
    echo "  package - Open package in Xcode"
    echo ""
    echo "Examples:"
    echo "  ./dev.sh build  # Build framework and demo app"
    echo "  ./dev.sh demo   # Start working on demo app"
    echo "  ./dev.sh test   # Run all tests"
    ;;
esac
