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

  setUp(() {
    provider = MockTaskProvider();

    // ====== WAJIB: stub semua getter yang dipakai UI ======
    when(() => provider.tasks).thenReturn(<Task>[]);
    when(() => provider.isTaskLoading).thenReturn(false);
    when(() => provider.isSyncing).thenReturn(false);
    when(() => provider.unsyncedCount).thenReturn(0);
    when(() => provider.errorMessage).thenReturn(null);

    // ====== WAJIB: stub async method ======
    when(() => provider.loadTasksOfflineFirst()).thenAnswer((_) async {});
  });

  Widget createWidget() {
    return ChangeNotifierProvider<TaskProvider>.value(
      value: provider,
      child: MaterialApp(
        home: TaskListScreen(),
      ),
    );
  }

  testWidgets(
    'Displays empty state when no tasks available',
    (WidgetTester tester) async {
      await tester.pumpWidget(createWidget());

      // Tunggu postFrameCallback + Future
      await tester.pumpAndSettle();

      expect(find.text('Belum ada tasks'), findsOneWidget);
      expect(
        find.text('Tap + untuk menambah task pertama'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.task_alt), findsOneWidget);
    },
  );
}
