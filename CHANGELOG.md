# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-01-XX

### Added
- Initial release of microstate package
- `ValueState<T>` class for reactive state management
- `state()` function for creating basic state containers
- `stateWithHistory()` function for state with undo/redo capabilities
- `stateWithValidation()` function for state with validation
- `stateAsync()` function for async state management
- `Observer<T>` widget for automatic UI updates
- Built-in debouncing and throttling capabilities
- History tracking with configurable max history size
- Extension methods for common operations (increment, decrement, toggle)
- Type-safe API with full generic support
- Comprehensive test coverage
- Example application demonstrating usage

### Features
- **Reactive State Management**: Automatic UI updates when state changes
- **History Tracking**: Built-in undo/redo functionality with configurable history size
- **Validation**: Optional value validation before state updates
- **Debouncing**: Control update frequency for frequent changes
- **Throttling**: Limit update frequency for high-frequency events
- **Widget Integration**: Seamless integration with Flutter widgets via Observer
- **Type Safety**: Full type safety with generics
- **Lightweight**: Minimal overhead and dependencies

### Technical Details
- Extends `ChangeNotifier` for Flutter integration
- Uses `Timer` for debouncing and throttling
- Implements proper disposal to prevent memory leaks
- Provides unmodifiable history access
- Supports async operations
- Includes comprehensive documentation and examples 