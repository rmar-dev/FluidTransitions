# Contributing to FluidTransitions

Thank you for your interest in contributing to FluidTransitions! We welcome contributions from the community.

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/FluidTransitions.git`
3. Create a new branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Push to your fork and submit a pull request

## Development Setup

### Requirements

- macOS 13.0+ / iOS 16.0+
- Xcode 15.0+
- Swift 5.9+

### Building

```bash
# Clone the repository
git clone https://github.com/rmar-dev/FluidTransitions.git
cd FluidTransitions

# Build the package
swift build

# Run tests
swift test

# Run tests with coverage
swift test --enable-code-coverage
```

### SwiftLint

We use SwiftLint to maintain code quality:

```bash
# Install SwiftLint
brew install swiftlint

# Run linter
swiftlint

# Auto-fix issues
swiftlint --fix
```

## Pull Request Process

1. **Update tests**: Add or update tests for your changes
2. **Update documentation**: Ensure all public APIs are documented
3. **Run tests**: Verify all tests pass (`swift test`)
4. **Run SwiftLint**: Ensure no warnings (`swiftlint`)
5. **Update CHANGELOG**: Add a note about your changes (if applicable)
6. **Write clear commit messages**: Follow conventional commits format

### Commit Message Format

We follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
type(scope): subject

body

footer
```

Types:
- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

Examples:
```
feat(transitions): add fade transition support

Adds support for custom fade transitions with configurable duration.

Closes #42
```

```
fix(namespace): resolve memory leak in namespace cleanup

Fixed a retain cycle that was causing memory leaks when namespaces
were deallocated.
```

## Code Style

- Follow Swift API Design Guidelines
- Use 4 spaces for indentation (not tabs)
- Maximum line length: 120 characters (flexible)
- Use `// MARK: -` to organize code sections
- Document all public APIs with DocC-style comments

### Example Code Style

```swift
// MARK: - Public API

/// A type-safe identifier for matched view transitions.
///
/// Example:
/// ```swift
/// let id = TransitionID("hero-card")
/// ```
public struct TransitionID: Hashable, Sendable {
    
    // MARK: - Properties
    
    private let value: String
    
    // MARK: - Initialization
    
    /// Creates a transition identifier.
    ///
    /// - Parameter value: A unique string identifier
    public init(_ value: String) {
        self.value = value
    }
}
```

## Testing

### Test Coverage

We aim for >90% test coverage. Please ensure your changes include appropriate tests:

- Unit tests for new functionality
- Integration tests for complex features
- Performance tests for performance-critical code
- Edge case tests for boundary conditions

### Running Tests

```bash
# Run all tests
swift test

# Run specific test
swift test --filter TransitionIDTests

# Run with verbose output
swift test -v

# Generate coverage report
swift test --enable-code-coverage
```

## Documentation

### Code Documentation

- All public types, methods, and properties must be documented
- Use DocC-style comments with `///`
- Include code examples where helpful
- Document parameters, return values, and thrown errors

### Example Documentation

```swift
/// Creates a transition ID for an indexed item.
///
/// This is useful for creating unique identifiers for items in a collection.
///
/// Example:
/// ```swift
/// ForEach(items.indices, id: \.self) { index in
///     ItemView()
///         .matchedTransition(id: .item(index), in: namespace)
/// }
/// ```
///
/// - Parameter index: The item index
/// - Returns: A unique transition ID
public static func item(_ index: Int) -> TransitionID {
    TransitionID("item-\(index)")
}
```

### Guides and Tutorials

When adding major features, please update or create:

- Getting Started guide (`Documentation/GettingStarted.md`)
- DocC articles (`Sources/FluidTransitions/FluidTransitions.docc/`)
- Example projects (`Examples/`)

## Reporting Issues

### Bug Reports

When reporting bugs, please include:

1. **Description**: Clear description of the bug
2. **Steps to Reproduce**: Minimal code example
3. **Expected Behavior**: What should happen
4. **Actual Behavior**: What actually happens
5. **Environment**: iOS version, Xcode version, etc.
6. **Screenshots/Videos**: If applicable

### Feature Requests

When requesting features, please include:

1. **Use Case**: Why you need this feature
2. **Proposed Solution**: How you envision it working
3. **Alternatives**: Other approaches you've considered
4. **Examples**: Similar features in other libraries

## Code of Conduct

### Our Pledge

We pledge to make participation in our project a harassment-free experience for everyone, regardless of age, body size, disability, ethnicity, gender identity and expression, level of experience, nationality, personal appearance, race, religion, or sexual identity and orientation.

### Our Standards

**Positive behavior includes:**

- Using welcoming and inclusive language
- Being respectful of differing viewpoints
- Gracefully accepting constructive criticism
- Focusing on what is best for the community
- Showing empathy towards others

**Unacceptable behavior includes:**

- Trolling, insulting/derogatory comments, and personal attacks
- Public or private harassment
- Publishing others' private information without permission
- Other conduct which could reasonably be considered inappropriate

### Enforcement

Instances of abusive, harassing, or otherwise unacceptable behavior may be reported by opening an issue or contacting the project maintainers. All complaints will be reviewed and investigated promptly and fairly.

## Review Process

1. **Automated checks**: CI/CD runs tests and linting
2. **Code review**: At least one maintainer reviews the PR
3. **Feedback**: Address any requested changes
4. **Approval**: Once approved, maintainers will merge

### Review Criteria

- Code quality and style
- Test coverage
- Documentation completeness
- Performance impact
- API design consistency
- Breaking changes (require special consideration)

## Getting Help

- **Documentation**: [API Documentation](https://rmar-dev.github.io/FluidTransitions/documentation/fluidtransitions/)
- **Examples**: Check the `Examples/` directory
- **Discussions**: [GitHub Discussions](https://github.com/rmar-dev/FluidTransitions/discussions)
- **Issues**: [GitHub Issues](https://github.com/rmar-dev/FluidTransitions/issues)

## License

By contributing to FluidTransitions, you agree that your contributions will be licensed under the MIT License.

## Recognition

Contributors will be recognized in:

- README.md contributors section
- Release notes
- GitHub contributors page

Thank you for contributing to FluidTransitions! 🎉

