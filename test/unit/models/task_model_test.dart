import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/models/task.dart';

void main() {
  group('Task Model Unit Test', () {
    test('JSON serialization & deserialization (API)', () {
      final json = {
        'id': 1,
        'title': 'Test Task',
        'description': 'Description',
        'completed': true,
        'user_id': 'user123',
        'created_at': '2025-01-01T10:00:00.000Z',
      };

      final task = Task.fromJson(json);
      final result = task.toJson();

      expect(task.serverId, 1);
      expect(task.title, 'Test Task');
      expect(task.description, 'Description');
      expect(task.completed, true);
      expect(task.userId, 'user123');
      expect(task.isSynced, true);

      expect(result.containsKey('id'), true);
      expect(result['title'], 'Test Task');
    });

    test('Handle null & missing fields from API', () {
      final task = Task.fromJson({});

      expect(task.serverId, null);
      expect(task.title, '');
      expect(task.description, '');
      expect(task.completed, false);
      expect(task.userId, '');
      expect(task.createdAt, null);
      expect(task.isSynced, true);
    });

    test('Server ↔ SQLite data conversion', () {
      final task = Task(
        localId: 1,
        serverId: 10,
        title: 'SQLite Task',
        description: 'Local DB',
        completed: true,
        userId: 'user123',
        isSynced: true,
      );

      final map = task.toMap();
      final fromDb = Task.fromMap(map);

      expect(fromDb.localId, 1);
      expect(fromDb.serverId, 10);
      expect(fromDb.completed, true);
      expect(fromDb.isSynced, true);
      expect(fromDb.title, 'SQLite Task');
    });

    test('Edge cases: empty string & invalid date', () {
      final map = {
        'title': '',
        'description': '',
        'completed': 0,
        'user_id': '',
        'created_at': 'invalid-date',
        'is_synced': 0,
      };

      final task = Task.fromMap(map);

      expect(task.title, '');
      expect(task.description, '');
      expect(task.createdAt, null);
    });

    test('copyWith should override selected fields only', () {
      final task = Task(
        title: 'Original',
        userId: 'user1',
      );

      final updated = task.copyWith(title: 'Updated');

      expect(updated.title, 'Updated');
      expect(updated.userId, 'user1');
    });
  });
}
