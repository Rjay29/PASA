import 'package:flutter/foundation.dart';

/// Who is logged in. Fake for now: any email and password works.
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
