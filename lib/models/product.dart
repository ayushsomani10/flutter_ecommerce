class Product {
  final int id;
  final String title;
  final String imageUrl;
  final double price;
  final String description;
  final bool inStock;

  Product({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.description,
    required this.inStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      imageUrl: json['thumbnailUrl'] ?? json['image'] ?? '', 
      price: json['price'] != null 
          ? double.tryParse(json['price'].toString()) ?? 0.0 
          : (json['id'] != null ? (json['id'] * 10).toDouble() : 0.0), 
      description: json['description'] ??
          "This is a sample description for product ${json['id'] ?? 'N/A'}. It’s a high-quality item you’ll love.",
      inStock: json['inStock'] ?? (json['id'] != null ? json['id'] % 2 == 0 : true), 
    );
  }
}
