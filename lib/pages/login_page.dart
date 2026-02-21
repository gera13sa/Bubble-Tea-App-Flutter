import 'package:flutter/material.dart';
import 'package:university_laba_app/services/appwrite_service.dart';

class LoginPage extends StatefulWidget {
  final account = AppwriteService.account;
  final databases = AppwriteService.databases;

  LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    clearSession();
  }

  Future<void> clearSession() async {
    try {
      await widget.account.get();
    } catch (e) {
      return;
    }

    try {
      await widget.account.deleteSession(sessionId: 'current');
    } finally {}
  }

  Future<void> login() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      await widget.account.createEmailPasswordSession(
        email: emailController.text,
        password: passwordController.text,
      );

      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Войти',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Электронная почта',
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Пароль'),
                obscureText: true,
              ),

              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              const SizedBox(height: 24),

              loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: login,
                      child: const Text('Войти'),
                    ),

              SizedBox(height: 12),

              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/register'),
                child: const Text('Создать аккаунт'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
