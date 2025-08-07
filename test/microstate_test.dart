import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:microstate/microstate.dart';

void main() {
  group('ValueState', () {
    test('should initialize with correct value', () {
      final counter = state(0);
      expect(counter.value, 0);
    });

    test('should update value and notify listeners', () {
      final counter = state(0);
      bool notified = false;

      counter.addListener(() {
        notified = true;
      });

      counter.value = 5;
      expect(counter.value, 5);
      expect(notified, true);
    });

    test('should not notify when value is the same', () {
      final counter = state(5);
      int notificationCount = 0;

      counter.addListener(() {
        notificationCount++;
      });

      counter.value = 5; // Same value
      expect(notificationCount, 0);
    });

    test('should work with update method', () {
      final counter = state(0);
      counter.update((value) => value + 10);
      expect(counter.value, 10);
    });

    test('should work with increment extension', () {
      final counter = state(0);
      counter.increment();
      expect(counter.value, 1);
    });

    test('should work with decrement extension', () {
      final counter = state(5);
      counter.decrement();
      expect(counter.value, 4);
    });

    test('should work with toggle extension', () {
      final isEnabled = state(false);
      isEnabled.toggle();
      expect(isEnabled.value, true);
      isEnabled.toggle();
      expect(isEnabled.value, false);
    });

    test('should work with debouncedUpdate', () async {
      final counter = state(0);
      counter.debouncedUpdate((value) => value + 1, Duration(milliseconds: 10));
      counter.debouncedUpdate((value) => value + 1, Duration(milliseconds: 10));

      // Wait for debounce to complete
      await Future.delayed(Duration(milliseconds: 20));
      expect(counter.value, 1); // Only the last update should be applied
    });

    test('should work with throttledUpdate', () async {
      final counter = state(0);
      counter.throttledUpdate((value) => value + 1, Duration(milliseconds: 50));
      counter.throttledUpdate((value) => value + 1, Duration(milliseconds: 50));

      expect(
        counter.value,
        1,
      ); // Only the first update should be applied immediately

      // Wait for throttle to reset
      await Future.delayed(Duration(milliseconds: 60));
      counter.throttledUpdate((value) => value + 1, Duration(milliseconds: 50));
      expect(counter.value, 2);
    });
  });

  group('Observer', () {
    testWidgets('should rebuild when state changes', (
      WidgetTester tester,
    ) async {
      final counter = state(0);
      String displayedValue = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Observer(
            state: counter,
            builder: (context, value) {
              displayedValue = 'Count: $value';
              return Text(displayedValue);
            },
          ),
        ),
      );

      expect(find.text('Count: 0'), findsOneWidget);

      counter.value = 5;
      await tester.pump();

      expect(find.text('Count: 5'), findsOneWidget);
    });

    testWidgets('should dispose properly', (WidgetTester tester) async {
      final counter = state(0);
      int buildCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Observer(
            state: counter,
            builder: (context, value) {
              buildCount++;
              return Text('Count: $value');
            },
          ),
        ),
      );

      expect(buildCount, 1);

      await tester.pumpWidget(Container()); // Remove Observer

      counter.value = 5; // This should not trigger a rebuild
      await tester.pump();

      expect(buildCount, 1); // Should still be 1
    });
  });
}
