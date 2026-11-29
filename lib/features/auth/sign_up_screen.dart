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
  String? _course;
  String? _campus = campuses.length == 1 ? campuses.first : null;
  String _year = years.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    authService.signUp(_name.text.trim(), _course!, _year, _campus!);
    Navigator.pop(context); // close this screen; app.dart shows the main app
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
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'School email', helperText: 'Must end in .edu or .edu.ph'),
                        validator: schoolEmailField,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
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
                      FilledButton(onPressed: _submit, child: const Text('Sign up')),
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