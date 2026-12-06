import 'package:flutter/material.dart';
import 'dock_item.dart';

class DockRow extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const DockRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white10),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: items.map((item) {
            return DockItem(
              icon: item['icon'] as Widget,
              onTap: item['onTap'] as VoidCallback,
              label: '',
            );
          }).toList(),
        ),
      ),
    );
  }
}
