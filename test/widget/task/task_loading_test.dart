import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/screens/task_list_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockTaskProvider extends Mock implements TaskProvider {}

void main() {
  late MockTaskProvider provider;

  setUp(() {
    provider = MockTaskProvider();

    when(() => provider.isAuthLoading).thenReturn(false);
    when(() => provider.isTaskLoading).thenReturn(true);
    when(() => provider.isSyncing).thenReturn(false);
    when(() => provider.unsyncedCount).thenReturn(0);
    when(() => provider.errorMessage).thenReturn(null);
    when(() => provider.tasks).thenReturn([]);

    when(() => provider.loadTasksOfflineFirst()).thenAnswer((_) async {});
  });

  testWidgets(
    'Shows loading indicator when tasks are loading',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<TaskProvider>.value(
          value: provider,
          child: MaterialApp(
            home: TaskListScreen(),
          ),
        ),
      );

      await tester.pump();

      // ✅ Loading muncul
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.textContaining('Memuat'), findsOneWidget);
    },
  );
}
