import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/screens/login_screen.dart';
import 'package:latihan_supabase/screens/task_list_screen.dart';
import 'package:latihan_supabase/models/task.dart';

// 🔥 PATH SESUAI STRUKTUR ASLI
import '../unit/providers/task_provider_test.dart';

void main() {
  late MockTaskApiService mockApiService;
  late MockTaskLocalDb mockLocalDb;
  late TaskProvider taskProvider;

  setUpAll(() {
    registerFallbackValue(
      Task(title: 'fallback', userId: 'fallback'),
    );
  });

  Widget createMainApp() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TaskProvider>.value(
          value: taskProvider,
        ),
      ],
      child: MaterialApp(
        home: Consumer<TaskProvider>(
          builder: (context, provider, _) {
            return provider.isAuthenticated
                ? TaskListScreen() // ❌ TANPA const
                : LoginScreen(); // ❌ TANPA const
          },
        ),
      ),
    );
  }

  setUp(() {
    mockApiService = MockTaskApiService();
    mockLocalDb = MockTaskLocalDb();
    taskProvider = TaskProvider(mockApiService, mockLocalDb);
  });

  testWidgets('login flow works', (tester) async {
    when(() => mockApiService.loadSession()).thenAnswer((_) async => null);

    when(() => mockApiService.login(any(), any())).thenAnswer((_) async => {
          'user': {'id': 'u1', 'email': 'test@test.com'}
        });

    when(() => mockLocalDb.getAllTasks()).thenAnswer((_) async => []);

    when(() => mockApiService.getTasks()).thenAnswer((_) async => []);

    await taskProvider.checkSession();

    await tester.pumpWidget(createMainApp());
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(ElevatedButton, 'Login'),
      findsOneWidget,
    );
  });
}
