import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/api/task_api.dart';
import 'package:latihan_supabase/local/task_local_db.dart';
import 'package:latihan_supabase/models/task.dart';

class MockTaskApiService extends Mock implements TaskApiService {}

class MockTaskLocalDb extends Mock implements TaskLocalDb {}

void main() {
  late MockTaskApiService api;
  late MockTaskLocalDb localDb;
  late TaskProvider provider;

  setUpAll(() {
    registerFallbackValue(
      Task(
        title: 'fake',
        userId: 'fake',
      ),
    );
  });

  setUp(() {
    api = MockTaskApiService();
    localDb = MockTaskLocalDb();
    provider = TaskProvider(api, localDb);
  });

  Future<void> _mockSuccessfulLogin() async {
    when(() => api.login(any(), any())).thenAnswer(
      (_) async => {
        'user': {'id': 'u1', 'email': 'test@mail.com'}
      },
    );

    when(() => localDb.getAllTasks()).thenAnswer((_) async => []);

    when(() => api.getTasks()).thenAnswer((_) async => []);

    when(() => localDb.replaceAllTasks(any())).thenAnswer((_) async {});
  }

  test('Initial state is not authenticated', () {
    expect(provider.isAuthenticated, false);
    expect(provider.tasks.isEmpty, true);
    expect(provider.errorMessage, isNull);
  });

  test('Login success updates auth state and loads tasks', () async {
    await _mockSuccessfulLogin();

    final result = await provider.login('test@mail.com', '123456');

    expect(result, true);
    expect(provider.isAuthenticated, true);
    expect(provider.userId, 'u1');
    expect(provider.errorMessage, isNull);
  });

  test('Login failure sets error message', () async {
    when(() => api.login(any(), any())).thenAnswer((_) async => null);

    final result = await provider.login('x', 'y');

    expect(result, false);
    expect(provider.isAuthenticated, false);
    expect(provider.errorMessage, isNotNull);
  });

  test('Load tasks with offline-first strategy', () async {
    await _mockSuccessfulLogin();
    await provider.login('test@mail.com', '123456');

    final localTask = Task(
      localId: 1,
      title: 'Local Task',
      userId: 'u1',
    );

    when(() => localDb.getAllTasks()).thenAnswer((_) async => [localTask]);

    await provider.loadTasksOfflineFirst();

    expect(provider.tasks.length, 1);
    expect(provider.tasks.first.title, 'Local Task');
  });

  test('Add task offline when API fails', () async {
    await _mockSuccessfulLogin();
    await provider.login('test@mail.com', '123456');

    when(() => localDb.insertTask(any())).thenAnswer((_) async => 1);

    when(() => api.createTask(any())).thenThrow(Exception('Network error'));

    final result = await provider.addTask('Test Task', 'Description');

    expect(result, true);
    expect(provider.tasks.isNotEmpty, true);
    expect(provider.errorMessage, isNotNull);
  });

  test('Delete task removes task from local state', () async {
    await _mockSuccessfulLogin();
    await provider.login('test@mail.com', '123456');

    final task = Task(
      localId: 1,
      title: 'Delete Me',
      userId: 'u1',
    );

    when(() => localDb.deleteTask(any())).thenAnswer((_) async => 1);

    provider
      ..clearError()
      ..tasks.add(task);

    final result = await provider.deleteTask(task);

    expect(result, true);
    expect(provider.tasks.isEmpty, true);
  });
}
