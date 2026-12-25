class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final String thumbnail;
  final List<String> images;
  final int stock;
  final String brand;
  final double discountPercentage;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.thumbnail,
    required this.images,
    required this.stock,
    required this.brand,
    required this.discountPercentage,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Untitled product',
      description: json['description'] ?? '',
      category: json['category'] ?? 'Other',
      price: (json['price'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      thumbnail: json['thumbnail'] ?? '',
      images: (json['images'] as List<dynamic>? ?? []).cast<String>(),
      stock: json['stock'] ?? 0,
      brand: json['brand'] ?? 'Generic',
      discountPercentage:
          (json['discountPercentage'] as num? ?? 0).toDouble(),
    );
  }
}
