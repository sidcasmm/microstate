# Microstate Examples

This directory contains comprehensive examples demonstrating how to use the microstate library for state management in Flutter applications.

## Examples Overview

### 1. Counter Example (`main.dart`)
**Basic state management with increment/decrement**

Demonstrates:
- Basic state creation with `state()`
- Observer widgets for reactive UI updates
- Extension methods (`increment()`, `decrement()`, `toggle()`)
- Debounced updates for search functionality

```dart
// Create reactive state
final counter = state(0);
final isDarkMode = state(false);

// Observer widget that rebuilds when counter changes
Observer(
  state: counter,
  builder: (context, value) => Text('Count: $value'),
)

// Use extension methods
counter.increment();
counter.decrement();
```

### 2. Simple API Example (`simple_api_example.dart`)
**Basic API calls with loading and error states**

Demonstrates:
- Managing loading states
- Error handling
- Async operations with state
- Simple data fetching patterns

```dart
// Create states for API data, loading, and error
final data = state<String?>(null);
final isLoading = state(false);
final error = state<String?>(null);

// Fetch data function
Future<void> fetchData() async {
  isLoading.value = true;
  error.value = null;
  
  try {
    final result = await ApiService.fetchData();
    data.value = result;
  } catch (e) {
    error.value = e.toString();
  } finally {
    isLoading.value = false;
  }
}
```

### 3. Advanced API Example (`api_example.dart`)
**Complex API calls with search, filtering, and user management**

Demonstrates:
- Complex state management with multiple related states
- Search functionality with debounced updates
- User list management
- Detailed error handling
- Loading states for individual items

```dart
// API state management class
class ApiState<T> {
  final ValueState<T?> data;
  final ValueState<bool> isLoading;
  final ValueState<String?> error;

  ApiState(T? initialData)
      : data = state(initialData),
        isLoading = state(false),
        error = state(null);

  void setLoading(bool loading) {
    isLoading.value = loading;
    if (loading) {
      error.value = null;
    }
  }

  void setData(T newData) {
    data.value = newData;
    error.value = null;
    isLoading.value = false;
  }

  void setError(String errorMessage) {
    error.value = errorMessage;
    isLoading.value = false;
  }
}
```

### 4. Business Logic Example (`business_logic_example.dart`) ⭐ **NEW**
**Separated business logic from UI - Developer friendly pattern**

Demonstrates:
- **Clean Architecture**: Separation of business logic from UI
- **Reusable Logic**: Business logic can be used across multiple screens
- **Testable Code**: Logic can be tested independently
- **Maintainable**: Changes to logic don't affect UI
- **Scalable**: Easy to add new features

```dart
// Business Logic Class
class CounterBusinessLogic {
  final ValueState<int> count = state(0);
  final ValueState<bool> isDarkMode = state(false);

  void increment() {
    count.value++;
  }

  void decrement() {
    count.value--;
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
  }
}

// UI Component
class CounterPage extends StatelessWidget {
  final CounterBusinessLogic logic = CounterBusinessLogic();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Observer(
            state: logic.count,
            builder: (context, count) => Text('Count: $count'),
          ),
          ElevatedButton(
            onPressed: logic.increment,
            child: Text('Increment'),
          ),
        ],
      ),
    );
  }
}
```

## Key Concepts Demonstrated

### 1. State Management Patterns

**Basic State:**
```dart
final counter = state(0);
counter.value++; // Automatically triggers UI updates
```

**Complex State:**
```dart
class ApiState<T> {
  final ValueState<T?> data;
  final ValueState<bool> isLoading;
  final ValueState<String?> error;
  // ... methods for managing state
}
```

**Business Logic Separation:**
```dart
class UserBusinessLogic {
  final ValueState<List<User>> users = state([]);
  final ValueState<bool> isLoading = state(false);
  final ValueState<String?> error = state(null);
  
  // Actions
  Future<void> loadUsers() async { /* ... */ }
  void updateSearchQuery(String query) { /* ... */ }
}
```

### 2. Reactive UI Updates

**Observer Widget:**
```dart
Observer(
  state: counter,
  builder: (context, value) => Text('Count: $value'),
)
```

**Multiple Observers:**
```dart
Observer(
  state: isLoading,
  builder: (context, loading) {
    if (loading) {
      return CircularProgressIndicator();
    }
    return Observer(
      state: data,
      builder: (context, data) => Text(data ?? 'No data'),
    );
  },
)
```

### 3. Async Operations

**Simple Async:**
```dart
Future<void> fetchData() async {
  isLoading.value = true;
  try {
    final result = await apiCall();
    data.value = result;
  } catch (e) {
    error.value = e.toString();
  } finally {
    isLoading.value = false;
  }
}
```

**Using updateAsync:**
```dart
await data.updateAsync((current) async => await fetchNewData());
```

### 4. Performance Optimizations

**Debounced Updates:**
```dart
searchQuery.debouncedUpdate(
  (current) => value,
  const Duration(milliseconds: 300),
);
```

**Throttled Updates:**
```dart
scrollPosition.throttledUpdate(
  (current) => newPosition,
  const Duration(milliseconds: 100),
);
```

## Running the Examples

1. **Navigate to the example directory:**
   ```bash
   cd example
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

4. **Choose an example from the home screen**

## Best Practices Demonstrated

1. **Separation of Concerns:** API logic is separated from UI logic
2. **Error Handling:** Comprehensive error states and user feedback
3. **Loading States:** Clear loading indicators for better UX
4. **Performance:** Debounced search and throttled updates
5. **Type Safety:** Full type safety with generics
6. **Clean Code:** Readable and maintainable code structure
7. **Business Logic Separation:** Clean architecture pattern for scalable apps

## Common Patterns

### Loading State Pattern
```dart
Observer(
  state: isLoading,
  builder: (context, loading) {
    if (loading) {
      return CircularProgressIndicator();
    }
    return YourContentWidget();
  },
)
```

### Error State Pattern
```dart
Observer(
  state: error,
  builder: (context, errorMessage) {
    if (errorMessage != null) {
      return ErrorWidget(errorMessage);
    }
    return YourContentWidget();
  },
)
```

### Data State Pattern
```dart
Observer(
  state: data,
  builder: (context, dataValue) {
    if (dataValue == null) {
      return EmptyStateWidget();
    }
    return DataWidget(dataValue);
  },
)
```

### Business Logic Pattern
```dart
// Create business logic instance
final UserBusinessLogic logic = UserBusinessLogic();

// Use in UI
Observer(
  state: logic.users,
  builder: (context, users) => UserList(users),
)

// Call actions
ElevatedButton(
  onPressed: logic.loadUsers,
  child: Text('Load Users'),
)
```

## Documentation

- **[Business Logic Pattern](BUSINESS_LOGIC_PATTERN.md)** - Comprehensive guide on separating business logic from UI
- **[API Examples](README.md)** - Detailed API usage examples
- **[Main Library Documentation](../README.md)** - Core library documentation

These examples provide a comprehensive foundation for using microstate in real-world Flutter applications, from simple state management to complex API-driven applications with clean architecture. 