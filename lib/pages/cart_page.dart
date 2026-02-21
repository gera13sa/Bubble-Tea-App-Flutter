import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:flutter/material.dart';
import 'package:university_laba_app/config/Environment.dart';
import 'package:university_laba_app/models/cart_item.dart';
import 'package:university_laba_app/models/menu_item.dart';
import 'package:university_laba_app/services/appwrite_service.dart';
import 'package:university_laba_app/services/cart_service.dart';
import 'package:university_laba_app/widgets/cart_item_card.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CartPage extends StatefulWidget {
  final databases = AppwriteService.databases;
  final account = AppwriteService.account;

  CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<MenuItem> cardItems = [];
  List<CartItem> cartItems = [];
  bool _loading = true;
  User? user;

  @override
  void initState() {
    super.initState();
    cartItems = CartService.cartItems ?? [];
    loadCartItems();
    loadUser();
  }

  void _refreshCart() {
    setState(() {
      cartItems = CartService.cartItems ?? [];
      // cardItems = [];
    });
  }

  Future<void> loadUser() async {
    try {
      final u = await widget.account.get();
      setState(() {
        user = u;
      });
    } catch (_) {
      Navigator.pushReplacementNamed(context, '/login');
    } finally {}
  }

  Future<void> loadCartItems() async {
    if (cartItems.isEmpty) {
      setState(() {
        _loading = false;
      });
      return;
    }

    final res = await widget.databases.listDocuments(
      databaseId: Environment.appwriteDatabaseId,
      collectionId: 'menuitems',
      queries: [
        Query.equal('\$id', cartItems.map((item) => item.id).toList()),
        Query.orderAsc('name'),
      ],
    );

    if (!mounted) return;

    final loadedMenuItems = res.documents.map((d) {
      return MenuItem.fromMap(d.data, d.$id);
    }).toList();

    setState(() {
      cardItems = loadedMenuItems;
      _loading = false;
    });
  }

  Future<void> createOrder() async {
    final orderItems = cartItems.map((item) {
      final map = {
        'id': item.id,
        'amount': item.amount,
        'price': cardItems
            .firstWhere((cardItem) => cardItem.$id == item.id)
            .price,
      };

      return jsonEncode(map);
    }).toList();

    await widget.databases.createDocument(
      databaseId: Environment.appwriteDatabaseId,
      collectionId: 'userorders',
      documentId: ID.unique(),
      data: {
        'userId': user?.$id,
        'orderItems': orderItems,
        'orderDateTime': DateTime.now().toIso8601String(),
      },
    );

    await CartService.clear();
    Navigator.pop(context);

    Fluttertoast.showToast(
      msg: "Заказ успешно оформлен!",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 4,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? Center(child: CircularProgressIndicator())
        : Scaffold(
            backgroundColor: Colors.white,
            body: cardItems.isEmpty
                ? Center(
                    child: Text(
                      'В корзине сейчас пусто!',
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(bottom: 64),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: cardItems.length,
                      itemBuilder: (context, index) {
                        final cartItem = cartItems.firstWhere(
                          (item) => item.id == cardItems[index].$id,
                          orElse: () =>
                              CartItem(id: cardItems[index].$id, amount: 0),
                        );

                        // if (cartItem.amount == 0) return null;

                        return IntrinsicHeight(
                          child: CartItemCard(
                            item: cardItems[index],
                            amount: cartItem.amount,
                            increaseAmount: () {
                              CartService.addToCart(cardItems[index].$id);
                              _refreshCart();
                            },
                            decreaseAmount: () {
                              CartService.decreaseAmount(cardItems[index].$id);
                              _refreshCart();
                            },
                          ),
                        );
                      },
                    ),
                  ),
            bottomSheet: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: cardItems.isEmpty ? null : createOrder,
                  child: const Text('Оформить', style: TextStyle(fontSize: 18)),
                ),
              ),
            ),
          );
  }
}
