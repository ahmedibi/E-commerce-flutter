class Product {
  final int id;
  final String title;
  final String description;
  final double price;
  final String thumbnail;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    return Product(
      id: j['id'] is int ? j['id'] : int.parse(j['id'].toString()),
      title: j['title'] ?? '',
      description: j['description'] ?? '',
      price: (j['price'] is num) ? (j['price'] as num).toDouble() : double.parse(j['price'].toString()),
      thumbnail: j['thumbnail'] ?? (j['images'] != null && j['images'].isNotEmpty ? j['images'][0] : ''),
    );
  }

  String get imgUrl => thumbnail;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'thumbnail': thumbnail,
  };
}