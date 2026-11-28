import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/app.dart';
import 'package:pasa/services/auth_service.dart';

void main() {
  testWidgets('login leads to the home screen', (tester) async {
    authService.loggedIn = false;
    await tester.pumpWidget(const PasaApp());
    expect(find.text('Log in'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'student@school.edu');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hi, Mark'), findsOneWidget);
    expect(find.text('Post item'), findsOneWidget);
  });
}