import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/app.dart';
import 'package:pasa/features/auth/validators.dart';
import 'package:pasa/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  // Tests run without env.json, so this uses the fake login.
  testWidgets('login leads to the home screen', (tester) async {
    authService.loggedIn = false;
    authService.profile = null;
    await tester.pumpWidget(const PasaApp());
    expect(find.text('Log in'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'student@school.edu');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hi,'), findsOneWidget);
    expect(find.text('Post item'), findsOneWidget);
  });

  test('sign-up only accepts school emails', () {
    expect(schoolEmailField('someone@gmail.com'), schoolEmailMessage);
    expect(schoolEmailField('new@pasa.edu.ph'), isNull);
    expect(schoolEmailField('new@school.edu'), isNull);
  });

  test('Supabase errors become plain messages', () {
    expect(authErrorMessage(const AuthApiException('Invalid login credentials', code: 'invalid_credentials')),
        'Wrong email or password.');
    expect(authErrorMessage(const AuthApiException('User already registered', code: 'user_already_exists')),
        emailUsedMessage);
    expect(authErrorMessage(const AuthApiException('Database error saving new user', code: 'unexpected_failure')),
        schoolEmailMessage);
    expect(authErrorMessage(AuthRetryableFetchException()), contains('internet'));
  });
}
