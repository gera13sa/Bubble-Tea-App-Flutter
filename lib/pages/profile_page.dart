import 'package:appwrite/models.dart';
import 'package:flutter/material.dart';
import 'package:university_laba_app/services/appwrite_service.dart';

class ProfilePage extends StatefulWidget {
  final account = AppwriteService.account;
  final databases = AppwriteService.databases;

  ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? user;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    try {
      final u = await widget.account.get();
      setState(() {
        user = u;
      });
    } catch (_) {
      Navigator.pushReplacementNamed(context, '/login');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Профиль'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade200,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(Icons.person, color: Colors.white, size: 96),
            ),
          ),

          SizedBox(height: 24),

          Container(
            alignment: Alignment.center,
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Text('Имя пользователя: ${user?.name ?? 'No name'}'),
                Divider(height: 1, thickness: 0.2),

                Text('Эл. Почта: ${user?.email}'),
                Divider(height: 1, thickness: 0.2),

                Text(
                  'Дата регистрации: ${DateTime.parse(user?.registration ?? "")}',
                ),
                Divider(height: 1, thickness: 0.2),

                Center(
                  child: TextButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/profile/orders'),
                    label: Text(
                      "История заказов",
                      style: TextStyle(fontSize: 16),
                    ),
                    icon: Icon(Icons.history, size: 24),
                  ),
                ),

                // Text('тег: ${user?.}'),
                // Divider(height: 1),
                // if (widget.themeService != null) ...[
                //   Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     children: [
                //       Text('Темная тема'),
                //       Switch(
                //         value: widget.themeService!.isDarkMode,
                //         onChanged: (value) {
                //           widget.themeService!.setTheme(value);
                //         },
                //       ),
                //     ],
                //   ),
                //   Divider(height: 1, thickness: 0.2),
                // ],
              ],
            ),
          ),

          SizedBox(height: 64),

          Center(
            child: ElevatedButton.icon(
              onPressed: logout,
              icon: Icon(Icons.logout, color: Colors.red),
              label: Text('Выйти', style: TextStyle(color: Colors.red)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.only(
                  left: 32,
                  right: 32,
                  top: 14,
                  bottom: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
