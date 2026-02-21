import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:appwrite/appwrite.dart';
import 'package:university_laba_app/config/Environment.dart';
import 'package:university_laba_app/models/cart_item.dart';
import 'package:university_laba_app/models/menu_item.dart';
import 'package:university_laba_app/models/order_item.dart';
import 'package:university_laba_app/services/appwrite_service.dart';

class OrderDetailsPage extends StatefulWidget {
  const OrderDetailsPage({super.key});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  OrderItem? order;
  List<MenuItem> menuItems = [];
  bool loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final orderId = ModalRoute.of(context)!.settings.arguments as String;
    _loadOrder(orderId);
  }

  Future<void> _loadOrder(String orderId) async {
    final db = AppwriteService.databases;

    final doc = await db.getDocument(
      databaseId: Environment.appwriteDatabaseId,
      collectionId: 'userorders',
      documentId: orderId,
    );

    final loadedOrder = OrderItem.fromMap(doc.data, doc.$id);

    final cartItems = loadedOrder.orderItems
        .map((e) => CartItem(id: e.id, amount: e.amount))
        .toList();

    final ids = cartItems.map((e) => e.id).toList();

    final menuDocs = await db.listDocuments(
      databaseId: Environment.appwriteDatabaseId,
      collectionId: 'menuitems',
      queries: [Query.equal('\$id', ids)],
    );

    setState(() {
      order = loadedOrder;
      menuItems = menuDocs.documents
          .map((e) => MenuItem.fromMap(e.data, e.$id))
          .toList();
      loading = false;
    });
  }

  double get totalPrice {
    if (order == null) return 0;

    return order!.orderItems.fold(0.0, (sum, item) {
      final menuItem = menuItems.firstWhere((m) => m.$id == item.id);
      return sum + menuItem.price * item.amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        title: const Text('Детали заказа'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              DateFormat(
                'yyyy.MM.dd в HH:mm:ss',
              ).format(order!.orderDateTime.toLocal()),
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: order!.orderItems.length,
              itemBuilder: (context, index) {
                final orderItem = order!.orderItems[index];

                final cartItem = CartItem(
                  id: orderItem.id,
                  amount: orderItem.amount,
                );

                final menuItem = menuItems.firstWhere(
                  (m) => m.$id == cartItem.id,
                );

                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      menuItem.previewImage,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(menuItem.name),
                  subtitle: Text(
                    '${cartItem.amount} × ${menuItem.price.toStringAsFixed(2)} ₽',
                  ),
                  trailing: Text(
                    '${(menuItem.price * cartItem.amount).toStringAsFixed(2)} ₽',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0, top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Итого:', style: TextStyle(fontSize: 18)),
                  Text(
                    '${totalPrice.toStringAsFixed(2)} ₽',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
