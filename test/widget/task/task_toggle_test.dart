import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/models/task.dart';
import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/screens/task_list_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockTaskProvider extends Mock implements TaskProvider {}

void main() {
  late MockTaskProvider provider;
  late Task task;

  setUpAll(() {
    registerFallbackValue(
      Task(
        title: 'fallback',
        description: '',
        userId: 'user123',
        completed: false,
        isSynced: true,
        createdAt: DateTime.now(),
      ),
    );
  });

  setUp(() {
    provider = MockTaskProvider();

    task = Task(
      title: 'Task Toggle',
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

    when(() => provider.toggleTask(any())).thenAnswer((_) async => true);
  });

  testWidgets(
    'Toggles task completion status',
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

      expect(find.byType(Checkbox), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      verify(() => provider.toggleTask(task)).called(1);
    },
  );
}
