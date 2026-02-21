import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:university_laba_app/config/Environment.dart';
import 'package:university_laba_app/services/appwrite_service.dart';

class RegisterPage extends StatefulWidget {
  final account = AppwriteService.account;
  final databases = AppwriteService.databases;

  RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final tagController = TextEditingController();

  bool loading = false;
  String? error;

  Future<void> register() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      await widget.account.create(
        userId: ID.unique(),
        email: emailController.text,
        password: passwordController.text,
        name: nameController.text,
      );

      await widget.account.createEmailPasswordSession(
        email: emailController.text,
        password: passwordController.text,
      );

      final user = await widget.account.get();

      await widget.databases.createDocument(
        databaseId: Environment.appwriteDatabaseId,
        collectionId: 'profiles',
        documentId: user.$id,
        data: {
          'userId': user.$id,
          'email': user.email,
          'name': user.name,
          'handle': tagController.text,
        },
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
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Регистрация',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Имя'),
              ),
              const SizedBox(height: 12),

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
              const SizedBox(height: 12),

              TextField(
                controller: tagController,
                decoration: const InputDecoration(labelText: 'Тег'),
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
                      onPressed: register,
                      child: const Text('Создать'),
                    ),

              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Уже есть аккаунт?'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
