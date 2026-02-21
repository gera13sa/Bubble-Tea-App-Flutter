import 'package:flutter/material.dart';
import 'package:university_laba_app/pages/cart_page.dart';
import 'package:university_laba_app/pages/home_page.dart';
import 'package:university_laba_app/pages/login_page.dart';
import 'package:university_laba_app/pages/order_details_page.dart';
import 'package:university_laba_app/pages/orders_page.dart';
import 'package:university_laba_app/pages/profile_page.dart';
import 'package:university_laba_app/pages/register_page.dart';
import 'package:university_laba_app/services/appwrite_service.dart';
import 'package:university_laba_app/services/cart_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppwriteService.init();
  await CartService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        '/home': (context) => HomePage(),
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/profile': (context) => ProfilePage(),
        '/profile/orders': (context) => OrdersPage(),
        '/profile/order': (context) => const OrderDetailsPage(),
        '/cart': (context) => CartPage(),
      },
      title: 'uniApp',
      theme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: const Color.fromARGB(255, 31, 5, 203),
        ),
      ),
      home: HomePage(),
    );
  }
}
