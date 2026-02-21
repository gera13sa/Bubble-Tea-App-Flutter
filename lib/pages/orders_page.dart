import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:university_laba_app/config/Environment.dart';
import 'package:university_laba_app/models/order_item.dart';
import 'package:university_laba_app/services/appwrite_service.dart';

class OrdersPage extends StatefulWidget {
  final databases = AppwriteService.databases;
  final account = AppwriteService.account;

  OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late User user;
  late List<OrderItem> orderItems;
  Map<String, String> previewImagesById = {};
  bool _loading = true;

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

  Future<void> loadOrders() async {
    if (user.$id.isEmpty) return;

    final res = await widget.databases.listDocuments(
      databaseId: Environment.appwriteDatabaseId,
      collectionId: 'userorders',
      queries: [
        Query.equal('userId', user.$id),
        Query.orderAsc('orderDateTime'),
      ],
    );

    final loadedOrderItems = res.documents.map((d) {
      return OrderItem.fromMap(d.data, d.$id);
    }).toList();

    setState(() {
      _loading = false;
      orderItems = loadedOrderItems;
    });

    await loadPreviewImages();
  }

  Future<void> loadPreviewImages() async {
    final menuItemIds = orderItems
        .expand((order) => order.orderItems)
        .map((item) => item.id)
        .toSet()
        .toList();

    if (menuItemIds.isEmpty) return;

    final res = await widget.databases.listDocuments(
      databaseId: Environment.appwriteDatabaseId,
      collectionId: 'menuitems',
      queries: [Query.equal('\$id', menuItemIds)],
    );

    final map = <String, String>{};

    for (final doc in res.documents) {
      map[doc.$id] = doc.data['previewImage'];
    }

    setState(() {
      previewImagesById = map;
    });
  }

  @override
  void initState() {
    super.initState();
    loadUser().then((res) async {
      await loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('История заказов'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: ordersList(),
            ),
    );
  }

  ListView ordersList() {
    return ListView.builder(
      itemCount: orderItems.length,
      itemBuilder: (context, index) {
        double cost = orderItems[index].orderItems
            .reduce(
              (acc, item) => OrderItems(
                id: acc.id,
                amount: 1,
                price: acc.price + (item.price * item.amount),
              ),
            )
            .price;

        final formattedDate = DateFormat(
          'dd.MM.yyyy в HH:mm:ss',
        ).format(orderItems[index].orderDateTime);

        return GestureDetector(
          onTap: () => Navigator.pushNamed(
            context,
            '/profile/order',
            arguments: orderItems[index].$id,
          ),
          child: Column(
            children: [
              SizedBox(
                height: 80,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: BouncingScrollPhysics(),
                    child: Row(
                      children: orderItems[index].orderItems.map((orderItem) {
                        final imageUrl = previewImagesById[orderItem.id];
                        return Padding(
                          padding: const EdgeInsets.only(left: 6, right: 6),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: imageUrl ?? '',
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey.shade200,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey.shade300,
                                child: Icon(Icons.image_not_supported),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.only(left: 12, right: 12),
                child: Row(
                  children: [
                    Text(
                      '${cost.toStringAsFixed(2)} ₽',
                      style: TextStyle(fontSize: 15),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(left: 8, right: 8),
                      child: Icon(Icons.circle, size: 8, color: Colors.grey),
                    ),

                    Text(formattedDate, style: TextStyle(fontSize: 15)),
                  ],
                ),
              ),

              Divider(thickness: 0.7, height: 32),
            ],
          ),
        );
      },
    );
  }
}
