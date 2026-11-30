import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

/// Who is logged in. Uses Supabase when env.json is given. Without it, any
/// email and password logs in as a fake user so the app still runs.
class AuthService extends ChangeNotifier {
  static const _fakeUser = Profile(
    id: 'fake',
    email: 'mark@school.edu',
    fullName: 'Mark Reyes',
    course: 'BSIT',
    yearLevel: '3rd year',
    campus: 'Main campus',
  );

  bool _useSupabase = false;
  bool loggedIn = false;
  Profile? profile;

  bool get usesSupabase => _useSupabase;
  String get name => profile?.fullName ?? '';
  String get course => profile?.course ?? '';
  String get year => profile?.yearLevel ?? '';
  String get campus => profile?.campus ?? '';

  GoTrueClient get _auth => Supabase.instance.client.auth;

  /// Call once after Supabase.initialize().
  void useSupabase() {
    _useSupabase = true;
    // Supabase keeps the last login on the phone. Use it right away so a
    // returning user skips the login screen instead of seeing it flash.
    final saved = _auth.currentUser;
    if (saved != null) _setUser(saved);
    _auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      if (user == null) {
        if (!loggedIn) return;
        loggedIn = false;
        profile = null;
        notifyListeners();
      } else if (!loggedIn || profile?.id != user.id) {
        _setUser(user);
      }
    });
  }

  void _setUser(User user) {
    loggedIn = true;
    profile = _profileFromAccount(user);
    notifyListeners();
    _loadProfile(user.id);
  }

  /// The profiles table is the real source, since the seeded users and later
  /// profile edits are only saved there.
  Future<void> _loadProfile(String userId) async {
    try {
      final row = await Supabase.instance.client.from('profiles').select().eq('id', userId).maybeSingle();
      // Skip if the user logged out or switched accounts while this was loading.
      if (row == null || profile?.id != userId) return;
      profile = Profile.fromMap(row);
      notifyListeners();
    } catch (e) {
      // Offline: keep the details from the login account for now.
      debugPrint('Could not load profile: $e');
    }
  }

  /// Returns a message to show the user, or null when it worked.
  Future<String?> logIn(String email, String password) async {
    if (!_useSupabase) {
      profile = _fakeUser;
      loggedIn = true;
      notifyListeners();
      return null;
    }
    try {
      final res = await _auth.signInWithPassword(email: email.trim(), password: password);
      if (res.user != null) _setUser(res.user!);
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  /// Returns a message to show the user, or null when it worked.
  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String course,
    required String year,
    required String campus,
  }) async {
    if (!_useSupabase) {
      profile = Profile(id: 'fake', email: email.trim(), fullName: fullName, course: course, yearLevel: year, campus: campus);
      loggedIn = true;
      notifyListeners();
      return null;
    }
    try {
      // The database reads these details to create the user's profile row.
      final res = await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName, 'course': course, 'year_level': year, 'campus': campus},
      );
      // When email confirmation is on, Supabase hides "already used" this way instead of an error.
      if (res.user?.identities?.isEmpty ?? false) return emailUsedMessage;
      if (res.session == null) return 'Account created. Check your email to confirm it, then log in.';
      _setUser(res.user!);
      return null;
    } catch (e) {
      return authErrorMessage(e);
    }
  }

  Future<void> logOut() async {
    if (_useSupabase) {
      try {
        await _auth.signOut();
      } catch (e) {
        // The phone forgets the login even when offline, so this error can be ignored.
        debugPrint('Sign out could not reach the server: $e');
      }
    }
    loggedIn = false;
    profile = null;
    notifyListeners();
  }
}

/// Uses the details saved with the account at sign-up. Accounts made in the
/// dashboard have none, so fall back to the start of the email like the database does.
Profile _profileFromAccount(User user) {
  final p = Profile.fromMap({...?user.userMetadata, 'id': user.id, 'email': user.email});
  if (p.fullName.trim().isNotEmpty) return p;
  return Profile.fromMap({...?user.userMetadata, 'id': user.id, 'email': user.email, 'full_name': p.email.split('@').first});
}

const emailUsedMessage = 'An account with this email already exists. Try logging in.';
const schoolEmailMessage = 'Use your school email (ending in .edu or .edu.ph)';

/// Turns a Supabase error into something a student can act on.
String authErrorMessage(Object e) {
  if (e is AuthRetryableFetchException) return "Can't reach the server. Check your internet and try again.";
  if (e is! AuthException) return 'Something went wrong. Please try again.';
  switch (e.code) {
    case 'invalid_credentials':
      return 'Wrong email or password.';
    case 'user_already_exists':
    case 'email_exists':
      return emailUsedMessage;
    case 'email_not_confirmed':
      return 'Check your inbox and confirm your email first.';
    case 'weak_password':
      return 'That password is too easy to guess. Try a longer one.';
    case 'over_request_rate_limit':
    case 'over_email_send_rate_limit':
      return 'Too many tries. Wait a minute and try again.';
  }
  // The database blocks non-school emails at sign-up, which Supabase reports as this.
  if (e.message.contains('Database error saving new user')) return schoolEmailMessage;
  return 'Something went wrong. Please try again.';
}

final authService = AuthService();
