import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../services/auth_service.dart';
import 'validators.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _course;
  String? _campus = campuses.length == 1 ? campuses.first : null;
  String _year = years.first;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final error = await authService.signUp(
      email: _email.text,
      password: _password.text,
      fullName: _name.text.trim(),
      course: _course!,
      year: _year,
      campus: _campus!,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context); // app.dart already switched to the home screen behind this one
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(labelText: 'Full name'),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'School email', helperText: 'Must end in .edu or .edu.ph'),
                        validator: schoolEmailField,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: const InputDecoration(labelText: 'Password'),
                        validator: passwordField,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _course,
                        decoration: const InputDecoration(labelText: 'Course'),
                        hint: const Text('Select your course'),
                        items: [for (final c in courses) DropdownMenuItem(value: c, child: Text(c))],
                        onChanged: (v) => setState(() => _course = v),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        // ignore: deprecated_member_use
                        value: _year,
                        decoration: const InputDecoration(labelText: 'Year level'),
                        items: [for (final y in years) DropdownMenuItem(value: y, child: Text(y))],
                        onChanged: (v) => setState(() => _year = v ?? _year),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _campus,
                        decoration: const InputDecoration(labelText: 'Campus'),
                        hint: const Text('Select your campus'),
                        items: [for (final c in campuses) DropdownMenuItem(value: c, child: Text(c))],
                        onChanged: (v) => setState(() => _campus = v),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Sign up'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}