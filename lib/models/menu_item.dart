class MenuItem {
  final String $id;
  final String image;
  final String previewImage;
  final String name;
  final String description;
  final double price;
  final DateTime createdAt;

  MenuItem({
    required this.$id,
    required this.image,
    required this.previewImage,
    required this.name,
    required this.description,
    required this.price,
    required this.createdAt,
  });

  factory MenuItem.fromMap(Map<String, dynamic> map, String id) {
    return MenuItem(
      $id: id,
      name: map['name']?.toString().toString() ?? '',
      description: map['description'].toString(),
      image: map['image'].toString(),
      previewImage: map['previewImage'].toString(),
      price: map['price'].toDouble(),
      createdAt: DateTime.parse(map['\$createdAt']),
    );
  }
}
