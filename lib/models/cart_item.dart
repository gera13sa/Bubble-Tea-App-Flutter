class CartItem {
  final String id;
  int amount;

  CartItem({required this.id, required this.amount});

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(id: json['id'] as String, amount: json['amount'] as int);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'amount': amount};
  }
}
