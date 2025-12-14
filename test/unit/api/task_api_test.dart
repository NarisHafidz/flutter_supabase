import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:latihan_supabase/api/task_api.dart';
import 'package:latihan_supabase/models/task.dart';

class MockHttpClient extends Mock implements http.Client {}

class FakeUri extends Fake implements Uri {}

void main() {
  late MockHttpClient client;
  late TaskApiService api;

  setUpAll(() {
    registerFallbackValue(FakeUri());
  });

  setUp(() {
    client = MockHttpClient();
    api = TaskApiService(client: client);

    SharedPreferences.setMockInitialValues({});
  });

  group('Authentication Tests', () {
    test('Login success returns data and saves session', () async {
      final responseBody = {
        'access_token': 'token123',
        'user': {
          'id': 'user_1',
          'email': 'test@mail.com',
        }
      };

      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer(
        (_) async => http.Response(jsonEncode(responseBody), 200),
      );

      final result = await api.login('test@mail.com', 'password');

      expect(result, isNotNull);
      expect(result!['access_token'], 'token123');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('access_token'), 'token123');
      expect(prefs.getString('user_email'), 'test@mail.com');
    });

    test('Login failure returns null', () async {
      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer(
        (_) async => http.Response('Unauthorized', 401),
      );

      final result = await api.login('wrong', 'wrong');

      expect(result, null);
    });

    test('Register success returns data', () async {
      final responseBody = {
        'access_token': 'token_register',
        'user': {
          'id': 'user_2',
          'email': 'register@mail.com',
        }
      };

      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer(
        (_) async => http.Response(jsonEncode(responseBody), 200),
      );

      final result = await api.register('register@mail.com', 'password');

      expect(result, isNotNull);
      expect(result!['access_token'], 'token_register');
    });

    test('Logout clears saved session', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', 'token');
      await prefs.setString('user_id', '1');
      await prefs.setString('user_email', 'mail@test.com');

      await api.logout();

      expect(prefs.getString('access_token'), isNull);
      expect(prefs.getString('user_id'), isNull);
      expect(prefs.getString('user_email'), isNull);
    });
  });

  group('Task CRUD Tests', () {
    test('Get tasks success returns list of Task', () async {
      final responseBody = [
        {
          'id': 1,
          'title': 'Task 1',
          'description': '',
          'completed': false,
          'user_id': 'user_1',
          'created_at': '2025-01-01T00:00:00.000Z'
        }
      ];

      when(() => client.get(
            any(),
            headers: any(named: 'headers'),
          )).thenAnswer(
        (_) async => http.Response(jsonEncode(responseBody), 200),
      );

      final tasks = await api.getTasks();

      expect(tasks, isA<List<Task>>());
      expect(tasks.length, 1);
      expect(tasks.first.title, 'Task 1');
    });

    test('Get tasks network error returns empty list', () async {
      when(() => client.get(
            any(),
            headers: any(named: 'headers'),
          )).thenThrow(Exception('No internet'));

      final tasks = await api.getTasks();

      expect(tasks, isEmpty);
    });

    test('Create task success returns created Task', () async {
      final task = Task(
        title: 'New Task',
        userId: 'user_1',
      );

      final responseBody = [
        {
          'id': 10,
          'title': 'New Task',
          'description': '',
          'completed': false,
          'user_id': 'user_1',
        }
      ];

      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer(
        (_) async => http.Response(jsonEncode(responseBody), 201),
      );

      final result = await api.createTask(task);

      expect(result, isNotNull);
      expect(result!.serverId, 10);
    });

    test('Update task success returns true', () async {
      final task = Task(
        serverId: 1,
        title: 'Update Task',
        userId: 'user_1',
      );

      when(() => client.patch(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer(
        (_) async => http.Response('', 204),
      );

      final result = await api.updateTask(task);

      expect(result, true);
    });

    test('Delete task success returns true', () async {
      when(() => client.delete(
            any(),
            headers: any(named: 'headers'),
          )).thenAnswer(
        (_) async => http.Response('', 204),
      );

      final result = await api.deleteTask(1);

      expect(result, true);
    });
  });
}
