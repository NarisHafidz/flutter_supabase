import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/models/task.dart';
import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/screens/task_list_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockTaskProvider extends Mock implements TaskProvider {}

class FakeTask extends Fake implements Task {}

void main() {
  late MockTaskProvider provider;
  late Task task;

  setUpAll(() {
    registerFallbackValue(FakeTask());
  });

  setUp(() {
    provider = MockTaskProvider();

    task = Task(
      title: 'Task Delete',
      description: '',
      userId: 'user123',
      completed: false,
      isSynced: true,
      createdAt: DateTime.now(),
    );

    when(() => provider.isAuthLoading).thenReturn(false);
    when(() => provider.isTaskLoading).thenReturn(false);
    when(() => provider.isSyncing).thenReturn(false);
    when(() => provider.unsyncedCount).thenReturn(0);
    when(() => provider.errorMessage).thenReturn(null);
    when(() => provider.tasks).thenReturn([task]);

    when(() => provider.loadTasksOfflineFirst()).thenAnswer((_) async {});
    when(() => provider.deleteTask(any())).thenAnswer((_) async => true);
  });

  testWidgets(
    'Deletes task via popup menu and confirmation dialog',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<TaskProvider>.value(
          value: provider,
          child: MaterialApp(
            home: TaskListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final taskText = find.text('Task Delete');
      expect(taskText, findsOneWidget);

      final popupMenu = find.descendant(
        of: find.ancestor(
          of: taskText,
          matching: find.byType(Card),
        ),
        matching: find.byType(PopupMenuButton<String>),
      );

      expect(popupMenu, findsOneWidget);

      await tester.tap(popupMenu);
      await tester.pumpAndSettle();

      expect(find.text('Hapus'), findsOneWidget);
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Hapus Task'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      verify(() => provider.deleteTask(task)).called(1);
    },
  );
}
