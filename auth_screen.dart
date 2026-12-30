import 'package:flutter/material.dart';
import 'db.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  bool signUp = false;

  void msg(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final e = email.text.trim().toLowerCase();
    if (signUp) {
      try {
        await DB.signUp(name.text.trim(), e, pass.text);
      } catch (_) {
        if (mounted) msg('This email is already registered');
        return;
      }
    }
    final user = await DB.login(e, pass.text);
    if (!mounted) return;
    if (user == null) return msg('Wrong email or password');
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => HomeScreen(user: user)));
  }

  Widget field(TextEditingController c, String label,
          String? Function(String) check, {bool hide = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          obscureText: hide,
          decoration: InputDecoration(labelText: label),
          validator: (v) => check(v ?? ''),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: form,
              child: Column(children: [
                const Icon(Icons.task_alt, size: 72, color: Colors.indigo),
                Text(signUp ? 'Create Account' : 'Login',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                if (signUp)
                  field(name, 'Name',
                      (v) => v.trim().isEmpty ? 'Enter your name' : null),
                field(
                    email,
                    'Email',
                    (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
                        ? null
                        : 'Enter a valid email'),
                field(pass, 'Password',
                    (v) => v.length < 6 ? 'At least 6 characters' : null,
                    hide: true),
                FilledButton(
                    onPressed: submit,
                    child: Text(signUp ? 'Sign Up' : 'Login')),
                TextButton(
                    onPressed: () => setState(() => signUp = !signUp),
                    child: Text(signUp
                        ? 'Have an account? Login'
                        : 'New user? Sign up')),
              ]),
            ),
          ),
        ),
      );
}
