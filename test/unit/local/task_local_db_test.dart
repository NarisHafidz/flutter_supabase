import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/local/task_local_db.dart';
import 'package:latihan_supabase/models/task.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late TaskLocalDb db;

  setUpAll(() {
    // Inisialisasi SQLite untuk unit test (tanpa emulator)
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = TaskLocalDb.instance;
    await db.clearAll();
  });

  tearDown(() async {
    await db.clearAll();
  });

  group('TaskLocalDb CRUD Tests', () {
    test('Insert task returns local_id', () async {
      final task = Task(
        title: 'Test Task',
        description: 'Desc',
        userId: 'user_1',
      );

      final id = await db.insertTask(task);

      expect(id, greaterThan(0));
    });

    test('Get all tasks returns inserted task', () async {
      final task = Task(
        title: 'Read Task',
        userId: 'user_1',
      );

      await db.insertTask(task);

      final tasks = await db.getAllTasks();

      expect(tasks.length, 1);
      expect(tasks.first.title, 'Read Task');
    });

    test('Update task updates completed status', () async {
      final task = Task(
        title: 'Update Task',
        userId: 'user_1',
      );

      final id = await db.insertTask(task);

      final updated = task.copyWith(
        localId: id,
        completed: true,
      );

      await db.updateTask(updated);

      final tasks = await db.getAllTasks();

      expect(tasks.first.completed, true);
    });

    test('Delete task removes task from database', () async {
      final task = Task(
        title: 'Delete Task',
        userId: 'user_1',
      );

      final id = await db.insertTask(task);

      await db.deleteTask(id);

      final tasks = await db.getAllTasks();

      expect(tasks.isEmpty, true);
    });
  });

  group('TaskLocalDb Sync Tests', () {
    test('Get unsynced tasks returns only unsynced data', () async {
      final syncedTask = Task(
        title: 'Synced',
        userId: 'user_1',
        isSynced: true,
      );

      final unsyncedTask = Task(
        title: 'Unsynced',
        userId: 'user_1',
        isSynced: false,
      );

      await db.insertTask(syncedTask);
      await db.insertTask(unsyncedTask);

      final unsynced = await db.getUnsyncedTasks();

      expect(unsynced.length, 1);
      expect(unsynced.first.title, 'Unsynced');
    });

    test('replaceAllTasks clears old data and inserts new synced tasks',
        () async {
      // Data lama
      await db.insertTask(
        Task(title: 'Old Task', userId: 'user_1'),
      );

      // Data dari server
      final serverTasks = [
        Task(
          serverId: 1,
          title: 'Server Task 1',
          userId: 'user_1',
        ),
        Task(
          serverId: 2,
          title: 'Server Task 2',
          userId: 'user_1',
        ),
      ];

      await db.replaceAllTasks(serverTasks);

      final tasks = await db.getAllTasks();

      expect(tasks.length, 2);
      expect(tasks.every((t) => t.isSynced), true);
      expect(tasks.first.serverId, isNotNull);
    });
  });

  group('Edge Case Tests', () {
    test('Insert task with null createdAt sets default value', () async {
      final task = Task(
        title: 'No Date',
        userId: 'user_1',
        createdAt: null,
      );

      final id = await db.insertTask(task);

      final tasks = await db.getAllTasks();

      expect(tasks.first.localId, id);
      expect(tasks.first.createdAt, isNotNull);
    });

    test('Update task with null localId does nothing', () async {
      final task = Task(
        title: 'Invalid Update',
        userId: 'user_1',
      );

      final result = await db.updateTask(task);

      expect(result, 0);
    });
  });
}
