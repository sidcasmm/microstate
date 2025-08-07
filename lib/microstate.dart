import 'dart:async';
import 'package:flutter/widgets.dart';

/// A reactive state container that wraps a single value and notifies listeners when the value changes.
class ValueState<T> extends ChangeNotifier {
  T _value;
  Timer? _debounceTimer;
  Timer? _throttleTimer;
  bool _throttlePending = false;
  final List<T> _history = [];
  final int _maxHistorySize;
  final T Function(T)? _validator;

  /// Creates a new [ValueState] with the given initial value.
  ///
  /// [maxHistorySize] determines how many previous values to keep in history (default: 10)
  /// [validator] is an optional function to validate values before setting them
  ValueState(this._value, {int maxHistorySize = 10, T Function(T)? validator})
    : _maxHistorySize = maxHistorySize,
      _validator = validator {
    _addToHistory(_value);
  }

  /// The current value.
  T get value => _value;

  /// Updates the value and notifies listeners.
  set value(T newValue) {
    if (_value != newValue) {
      // Validate the new value if validator is provided
      final validatedValue = _validator?.call(newValue) ?? newValue;

      _value = validatedValue;
      _addToHistory(validatedValue);
      notifyListeners();
    }
  }

  /// Gets the history of previous values
  List<T> get history => List.unmodifiable(_history);

  /// Gets the previous value (if available)
  T? get previousValue =>
      _history.length > 1 ? _history[_history.length - 2] : null;

  /// Reverts to the previous value
  void undo() {
    if (_history.length > 1) {
      _history.removeLast();
      _value = _history.last;
      notifyListeners();
    }
  }

  /// Checks if undo is available
  bool get canUndo => _history.length > 1;

  /// Clears the history
  void clearHistory() {
    _history.clear();
    _addToHistory(_value);
  }

  void _addToHistory(T value) {
    _history.add(value);
    if (_history.length > _maxHistorySize) {
      _history.removeAt(0);
    }
  }

  /// Updates the value using a transformation function.
  ///
  /// Example:
  /// ```dart
  /// final counter = state(0);
  /// counter.update((value) => value + 1);
  /// ```
  void update(T Function(T currentValue) transform) {
    value = transform(_value);
  }

  /// Updates the value asynchronously using a transformation function.
  ///
  /// Example:
  /// ```dart
  /// final user = stateAsync<User?>(null);
  /// user.updateAsync((current) async => await fetchUser());
  /// ```
  Future<void> updateAsync(Future<T> Function(T currentValue) transform) async {
    final newValue = await transform(_value);
    value = newValue;
  }

  /// Debounces updates to the value. Only the last update within the [duration] will be applied.
  ///
  /// Example:
  /// ```dart
  /// final searchQuery = state('');
  /// searchQuery.debouncedUpdate((value) => value + 'a', Duration(milliseconds: 300));
  /// ```
  void debouncedUpdate(
    T Function(T currentValue) transform,
    Duration duration,
  ) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(duration, () {
      update(transform);
    });
  }

  /// Throttles updates to the value. Updates are limited to once per [duration].
  ///
  /// Example:
  /// ```dart
  /// final scrollPosition = state(0.0);
  /// scrollPosition.throttledUpdate((value) => newPosition, Duration(milliseconds: 100));
  /// ```
  void throttledUpdate(
    T Function(T currentValue) transform,
    Duration duration,
  ) {
    if (_throttleTimer == null) {
      update(transform);
      _throttleTimer = Timer(duration, () {
        _throttleTimer = null;
        if (_throttlePending) {
          _throttlePending = false;
          throttledUpdate(transform, duration);
        }
      });
    } else {
      _throttlePending = true;
    }
  }

  /// Checks if the current value equals the given value.
  bool equals(T other) {
    return _value == other;
  }

  /// Returns a string representation of the current value.
  @override
  String toString() {
    return 'ValueState<$T>(${_value.toString()})';
  }

  /// Disposes of the state and cancels any pending timers.
  /// Call this when you're done with the state to prevent memory leaks.
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _throttleTimer?.cancel();
    super.dispose();
  }
}

/// Creates a reactive state container for the given initial value.
///
/// Example:
/// ```dart
/// final counter = state(0);
/// counter.value++; // Automatically triggers UI updates
/// ```
ValueState<T> state<T>(
  T initialValue, {
  int maxHistorySize = 10,
  T Function(T)? validator,
}) => ValueState<T>(
  initialValue,
  maxHistorySize: maxHistorySize,
  validator: validator,
);

/// Creates a reactive state container for async values.
///
/// Example:
/// ```dart
/// final user = stateAsync<User?>(null);
/// user.updateAsync((current) async => await fetchUser());
/// ```
ValueState<T> stateAsync<T>(
  T initialValue, {
  int maxHistorySize = 10,
  T Function(T)? validator,
}) => ValueState<T>(
  initialValue,
  maxHistorySize: maxHistorySize,
  validator: validator,
);

/// Creates a reactive state container with validation.
///
/// Example:
/// ```dart
/// final age = stateWithValidation(0, validator: (value) => value >= 0 ? value : 0);
/// age.value = -5; // Will be validated to 0
/// ```
ValueState<T> stateWithValidation<T>(
  T initialValue, {
  required T Function(T) validator,
  int maxHistorySize = 10,
}) => ValueState<T>(
  initialValue,
  maxHistorySize: maxHistorySize,
  validator: validator,
);

/// Creates a reactive state container with history tracking.
///
/// Example:
/// ```dart
/// final counter = stateWithHistory(0, maxHistorySize: 5);
/// counter.value = 1;
/// counter.value = 2;
/// counter.undo(); // Reverts to 1
/// ```
ValueState<T> stateWithHistory<T>(T initialValue, {int maxHistorySize = 10}) =>
    ValueState<T>(initialValue, maxHistorySize: maxHistorySize);

/// A widget that rebuilds whenever the observed [ValueState] changes.
///
/// Example:
/// ```dart
/// Observer(
///   state: counter,
///   builder: (context, value) => Text('Count: $value'),
/// )
/// ```
class Observer<T> extends StatefulWidget {
  /// The [ValueState] to observe for changes.
  final ValueState<T> state;

  /// The builder function that creates the widget based on the current value.
  final Widget Function(BuildContext context, T value) builder;

  /// Creates an [Observer] widget.
  const Observer({super.key, required this.state, required this.builder});

  @override
  State<Observer<T>> createState() => _ObserverState<T>();
}

class _ObserverState<T> extends State<Observer<T>> {
  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);
  }

  @override
  void didUpdateWidget(Observer<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      oldWidget.state.removeListener(_onStateChanged);
      widget.state.addListener(_onStateChanged);
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, widget.state.value);
  }
}

/// Extension methods for easier state management.
extension ValueStateExtensions<T> on ValueState<T> {
  /// Increments the value if it's a number.
  void increment() {
    if (value is int) {
      final intValue = value as int;
      value = (intValue + 1) as T;
    } else if (value is double) {
      final doubleValue = value as double;
      value = (doubleValue + 1.0) as T;
    }
  }

  /// Decrements the value if it's a number.
  void decrement() {
    if (value is int) {
      final intValue = value as int;
      value = (intValue - 1) as T;
    } else if (value is double) {
      final doubleValue = value as double;
      value = (doubleValue - 1.0) as T;
    }
  }

  /// Toggles the value if it's a boolean.
  void toggle() {
    if (value is bool) {
      final boolValue = value as bool;
      value = (!boolValue) as T;
    }
  }
}
