import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/screens/add_task_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockTaskProvider extends Mock implements TaskProvider {}

void main() {
  late MockTaskProvider provider;

  setUp(() {
    provider = MockTaskProvider();

    when(() => provider.isLoading).thenReturn(false);

    when(() => provider.addTask(any(), any())).thenAnswer((_) async => true);
  });

  Widget createWidget() {
    return ChangeNotifierProvider<TaskProvider>.value(
      value: provider,
      child: MaterialApp(
        home: AddTaskScreen(),
      ),
    );
  }

  testWidgets(
    'Shows validation error when title is empty',
    (WidgetTester tester) async {
      await tester.pumpWidget(createWidget());

      final before = tester.widgetList<Text>(find.byType(Text)).length;

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      final after = tester.widgetList<Text>(find.byType(Text)).length;

      expect(after, greaterThan(before));
    },
  );

  testWidgets(
    'Successfully adds task when form is valid',
    (WidgetTester tester) async {
      await tester.pumpWidget(createWidget());

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Belajar Flutter',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Widget testing',
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(() => provider.addTask(
            'Belajar Flutter',
            'Widget testing',
          )).called(1);
    },
  );

  testWidgets(
    'Handles addTask failure without crashing',
    (WidgetTester tester) async {
      when(() => provider.addTask(any(), any())).thenAnswer((_) async => false);

      await tester.pumpWidget(createWidget());

      await tester.enterText(
        find.byType(TextFormField).first,
        'Task gagal',
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.byType(AddTaskScreen), findsOneWidget);
    },
  );
}
