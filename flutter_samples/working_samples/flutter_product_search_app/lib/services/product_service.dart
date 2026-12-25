import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  static const String _baseUrl = 'https://dummyjson.com';

  Future<List<Product>> fetchProducts({String query = '', String? category}) async {
    final encodedQuery = Uri.encodeQueryComponent(query.trim());
    final endpoint = query.trim().isNotEmpty
        ? '$_baseUrl/products/search?q=$encodedQuery'
        : category != null && category != 'All'
            ? '$_baseUrl/products/category/${Uri.encodeComponent(category)}'
            : '$_baseUrl/products?limit=100';

    final response = await http.get(Uri.parse(endpoint)).timeout(
      const Duration(seconds: 20),
    );

    if (response.statusCode != 200) {
      throw Exception('Unable to load products (${response.statusCode}).');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['products'] as List<dynamic>? ?? [];
    return items
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<String>> fetchCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/products/category-list'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load categories.');
    }
    return (jsonDecode(response.body) as List<dynamic>).cast<String>();
  }
}
