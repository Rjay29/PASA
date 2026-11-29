import 'package:flutter/foundation.dart';

/// Who is signed in. Prototype: no credential check, no server.
/// feat/auth replaces this with Supabase Auth.
class AuthService extends ChangeNotifier {
  bool loggedIn = false;
  String name = 'Mark Reyes', course = 'BSIT', year = '3rd year', campus = 'Main campus';

  void login() {
    loggedIn = true;
    notifyListeners();
  }

  void signUp(String name, String course, String year, String campus) {
    this.name = name;
    this.course = course;
    this.year = year;
    this.campus = campus;
    loggedIn = true;
    notifyListeners();
  }

  void logout() {
    loggedIn = false;
    notifyListeners();
  }
}

final authService = AuthService();
