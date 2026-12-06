
import 'package:flutter/material.dart';

List<Map<String, dynamic>> dockItemData(ThemeData theme, ColorScheme colorScheme) {

  final List<Map<String, dynamic>> dockItems = [
      {
        'icon': Icon(Icons.folder, color: Colors.orange.shade400, size: 30),
        'onTap': () {},
      },
      {
        'icon': Icon(Icons.mail, color: theme.colorScheme.primary, size: 30),
        'onTap': () {},
      },
      {
        'icon': Icon(Icons.music_note, color: Colors.teal.shade300, size: 30),
        'onTap': () {},
      },
      {
        'icon': Icon(Icons.whatshot, color: Colors.red.shade400, size: 30),
        'onTap': () {},
      },
      {
        'icon': Icon(
          Icons.code,
          color: colorScheme.primary.withValues(alpha: 0.8),
          size: 30,
        ),
        'onTap': () {},
      },
      {
        'icon': Icon(Icons.flutter_dash, color: colorScheme.primary, size: 30),
        'onTap': () {},
      },
    ];

    return dockItems;

}