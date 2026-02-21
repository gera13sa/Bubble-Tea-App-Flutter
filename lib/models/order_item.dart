import 'dart:convert';

class OrderItems {
  final String id;
  final int amount;
  final double price;

  OrderItems({required this.id, required this.amount, required this.price});

  factory OrderItems.fromMap(Map<String, dynamic> map) {
    return OrderItems(
      id: map['id'].toString(),
      amount: map['amount'] as int,
      price: (map['price'] as num).toDouble(),
    );
  }
}

class OrderItem {
  final String $id;
  final List<OrderItems> orderItems;
  final String userId;
  final DateTime orderDateTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderItem({
    required this.$id,
    required this.orderItems,
    required this.userId,
    required this.orderDateTime,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map, String id) {
    return OrderItem(
      $id: id,
      orderItems:
          (map['orderItems'] as List<dynamic>?)
              ?.map(
                (e) =>
                    OrderItems.fromMap(jsonDecode(e) as Map<String, dynamic>),
              )
              .toList() ??
          [],
      userId: map['userId'].toString(),
      orderDateTime: DateTime.parse(map['orderDateTime']),
      createdAt: DateTime.parse(map['\$createdAt']),
      updatedAt: DateTime.parse(map['\$updatedAt']),
    );
  }
}
