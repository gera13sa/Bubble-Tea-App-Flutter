import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:university_laba_app/models/cart_item.dart';

class CartService {
  static List<CartItem>? cartItems;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('cartItems');
    if (jsonString == null) {
      cartItems = [];
      return;
    }

    final List decoded = jsonDecode(jsonString);
    cartItems = decoded
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> addToCart(String itemId) async {
    cartItems ??= [];

    bool isInList = false;
    cartItems = cartItems?.map((item) {
      if (item.id == itemId) {
        item.amount++;
        isInList = true;
      }
      return item;
    }).toList();
    if (!isInList) cartItems?.add(CartItem(id: itemId, amount: 1));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cartItems', jsonEncode(cartItems!));
  }

  static Future<void> decreaseAmount(String itemId) async {
    cartItems = cartItems
        ?.map((item) {
          if (item.id == itemId) {
            item.amount -= 1;
          }
          return item;
        })
        .where((item) => item.amount != 0)
        .toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cartItems', jsonEncode(cartItems!));
  }

  static Future<void> clear() async {
    cartItems = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cartItems', jsonEncode(cartItems));
  }
}
