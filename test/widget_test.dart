import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/app.dart';
import 'package:pasa/core/supabase_config.dart';
import 'package:pasa/features/setup/setup_missing_app.dart';
import 'package:pasa/features/auth/validators.dart';
import 'package:pasa/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('the app opens on the login screen when logged out', (tester) async {
    authService.loggedIn = false;
    authService.profile = null;
    await tester.pumpWidget(const PasaApp());
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('a missing URL or key shows the setup screen', (tester) async {
    expect(isMissingConfig('PASTE_PROJECT_URL_HERE'), isTrue);
    expect(isMissingConfig(''), isTrue);
    expect(isMissingConfig('https://example.supabase.co'), isFalse);
    await tester.pumpWidget(const SetupMissingApp());
    expect(find.text("App isn't set up"), findsOneWidget);
    expect(find.text('Supabase URL/key missing.'), findsOneWidget);
  });

  // Tests must never reach the real project. Supabase only starts in main(),
  // which tests don't run, so using it here should fail.
  test('tests never start Supabase', () {
    expect(() => Supabase.instance.client, throwsA(anything));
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
