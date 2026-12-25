import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1.15,
              child: Hero(
                tag: 'product-${product.id}',
                child: Image.network(
                  product.thumbnail,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFFEDEFF5),
                    child: Icon(Icons.image_not_supported_outlined, size: 60),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(product.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 19),
              const SizedBox(width: 4),
              Text('${product.rating.toStringAsFixed(1)} rating'),
              const SizedBox(width: 14),
              Text('${product.stock} in stock',
                  style: const TextStyle(color: Colors.green)),
            ],
          ),
          const SizedBox(height: 14),
          Text('\$${product.price.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 18),
          const Text('Description',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 7),
          Text(product.description, style: const TextStyle(height: 1.5, color: Colors.black87)),
          const SizedBox(height: 18),
          _detailRow('Brand', product.brand),
          _detailRow('Category', product.category),
          _detailRow('Discount', '${product.discountPercentage.toStringAsFixed(1)}%'),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Demo app: connect your cart or checkout service here.')),
            ),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('Add to cart'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.black54))),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
      ],
    ),
  );
}
