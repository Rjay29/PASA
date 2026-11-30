import '../../services/auth_service.dart' show schoolEmailMessage;

String? requiredField(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
String? emailField(String? v) => (v == null || !v.contains('@')) ? 'Enter your school email' : null;
String? passwordField(String? v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null;

/// Sign-up only allows school emails. Must match handle_new_user() in supabase/schema.sql.
final _schoolEmail = RegExp(r'^[^@\s]+@[^@\s]+\.edu(\.ph)?$', caseSensitive: false);

String? schoolEmailField(String? v) {
  final email = v?.trim() ?? '';
  if (email.isEmpty) return 'Enter your school email';
  if (!_schoolEmail.hasMatch(email)) return schoolEmailMessage;
  return null;
}
