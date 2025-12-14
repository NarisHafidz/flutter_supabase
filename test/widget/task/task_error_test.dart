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
    when(() => provider.isTaskLoading).thenReturn(false);
    when(() => provider.isSyncing).thenReturn(false);
    when(() => provider.unsyncedCount).thenReturn(0);
    when(() => provider.errorMessage).thenReturn('Gagal memuat data');
    when(() => provider.tasks).thenReturn([]);

    when(() => provider.loadTasksOfflineFirst()).thenAnswer((_) async {});
  });

  testWidgets(
    'Shows error state when errorMessage exists',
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

      // Icon error tampil
      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      // Pesan error tampil
      expect(find.text('Gagal memuat data'), findsOneWidget);

      // Tombol retry tampil
      expect(find.text('Coba Lagi'), findsOneWidget);
    },
  );
}
