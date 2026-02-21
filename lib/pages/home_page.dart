import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:flutter/material.dart';
import 'package:university_laba_app/config/Environment.dart';
import 'package:university_laba_app/models/menu_item.dart';
import 'package:university_laba_app/pages/cart_page.dart';
import 'package:university_laba_app/services/appwrite_service.dart';
import 'package:university_laba_app/widgets/menu_item_card.dart';

class HomePage extends StatefulWidget {
  final account = AppwriteService.account;
  final databases = AppwriteService.databases;

  HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  User? user;
  bool loading = true;
  List<MenuItem> menuItems = [];

  @override
  void initState() {
    super.initState();
    loadUser();
    loadMenu();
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

  Future<void> loadMenu() async {
    try {
      final res = await widget.databases.listDocuments(
        databaseId: Environment.appwriteDatabaseId,
        collectionId: 'menuitems',
        queries: [Query.orderDesc('name')],
      );

      final loadedMenuItems = res.documents.map((d) {
        return MenuItem.fromMap(d.data, d.$id);
      }).toList();

      setState(() {
        menuItems = loadedMenuItems;
      });
    } catch (e) {
      print('error $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BubbleTea'),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
            icon: const Icon(Icons.person, size: 32),
          ),
        ],
      ),
      // extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadMenu,
              child: GridView.builder(
                padding: const EdgeInsets.all(6),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.6 / 1,
                ),
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  return MenuItemCard(item: menuItems[index]);
                },
              ),
            ),
      floatingActionButton: SizedBox(
        width: 64,
        height: 64,
        child: ElevatedButton(
          onPressed: () {
            showModalBottomSheet<CartPage>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              backgroundColor: Colors.white,
              builder: (BuildContext context) {
                return FractionallySizedBox(
                  heightFactor: 0.8,
                  child: CartPage(),
                );
              },
            );
          },
          style: ButtonStyle(
            elevation: WidgetStateProperty.all(5),
            padding: WidgetStateProperty.all(EdgeInsets.all(1)),
          ),
          child: Icon(Icons.shopping_basket_rounded, size: 32),
        ),
      ),
    );
  }
}
