String? requiredField(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
String? emailField(String? v) => (v == null || !v.contains('@')) ? 'Enter your school email' : null;
String? passwordField(String? v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null;