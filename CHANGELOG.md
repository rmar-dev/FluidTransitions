# Changelog

All notable changes to FluidTransitions will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Center-based full screen expansion with smooth positioning from card center to screen center
- Multi-stage animation system (compact → expanded → full screen)
- `ExpandableCard` high-level API for creating expandable cards with custom content
- `InfoPanelLayout` system with smart, rule-based sizing and positioning
- Enhanced `ContentVisibility` enum with `String`, `CaseIterable`, `Identifiable`, and `Sendable` conformance
- Comprehensive documentation (17 markdown files covering architecture, APIs, and best practices)
- DemoApp with multiple examples showcasing framework capabilities
- Developer tools (`dev.sh`, `setup.sh`) for streamlined workflow
- GitHub Actions workflow for CI/CD (tests, linting, code coverage)

### Changed
- Improved `AnimationConstants` with cinematic full screen timing (0.6s response, 0.78 damping)
- Enhanced `ExpansionContainer` to handle center-based offsets for natural expansion animations
- Updated `.gitignore` to follow Swift/Xcode best practices

### Fixed
- Full screen positioning now expands from card center instead of top-left corner
- Smooth transitions through visible intermediate expanded state
- Proper geometry calculation for center-based animations

## [0.1.0] - 2024-10-13

### Added
- Initial framework implementation
- Core transition system with matched geometry effects
- `TransitionNamespace` for managing transition states
- `ExpansionMode` enum (pushContent, overlay)
- `ExpansionTarget` enum (custom, flexible, fullView, fullScreen)
- `ViewGeometry` system for safe geometry capture
- `ScreenSizeProvider` for accurate screen size tracking
- `ExpansionContainer` for managing expansion behavior
- Interactive gesture support
- Debug visualization tools
- Comprehensive test suite
- Example implementations

[Unreleased]: https://github.com/rmar-dev/FluidTransitions/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/rmar-dev/FluidTransitions/releases/tag/v0.1.0

