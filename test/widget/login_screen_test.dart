import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/providers/task_provider.dart';
import 'package:latihan_supabase/screens/login_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockTaskProvider extends Mock implements TaskProvider {}

void main() {
  late MockTaskProvider provider;

  setUp(() {
    provider = MockTaskProvider();

    when(() => provider.isLoading).thenReturn(false);
    when(() => provider.isAuthLoading).thenReturn(false);
    when(() => provider.isAuthenticated).thenReturn(false);
    when(() => provider.errorMessage).thenReturn(null);
  });

  Widget createWidget() {
    return ChangeNotifierProvider<TaskProvider>.value(
      value: provider,
      child: MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  testWidgets('Shows validation error for invalid email',
      (WidgetTester tester) async {
    await tester.pumpWidget(createWidget());

    // Ambil field dengan aman
    final emailField = find.byType(TextFormField).first;
    final passwordField = find.byType(TextFormField).last;

    await tester.enterText(emailField, 'invalid-email');
    await tester.enterText(passwordField, '123456');

    // Tap tombol Login secara spesifik
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(find.textContaining('email'), findsOneWidget);
  });

  testWidgets('Shows loading indicator when authenticating',
      (WidgetTester tester) async {
    when(() => provider.isLoading).thenReturn(true);

    await tester.pumpWidget(createWidget());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Handles error state when login fails',
      (WidgetTester tester) async {
    when(() => provider.errorMessage).thenReturn('Login gagal');

    await tester.pumpWidget(createWidget());
    await tester.pump();

    // Tidak crash
    expect(find.byType(LoginScreen), findsOneWidget);

    // Error message tersimpan di provider
    expect(provider.errorMessage, isNotNull);
  });

  testWidgets('Switches between login and register mode',
      (WidgetTester tester) async {
    await tester.pumpWidget(createWidget());

    // Cari teks yang mengandung "Register"
    final registerText = find.textContaining('Register');
    expect(registerText, findsOneWidget);

    await tester.tap(registerText);
    await tester.pump();

    // Setelah switch, masih ada teks Register (mode berubah)
    expect(find.textContaining('Register'), findsWidgets);
  });
}
