import 'package:flutter/material.dart';

/// Builds Flutter widgets from JSON-compatible maps.
///
/// Supported types: text, image, button, column, row, container, card,
/// divider, spacer, icon, textField, and list.
class DynamicWidgetRenderer extends StatelessWidget {
  const DynamicWidgetRenderer({
    super.key,
    required this.content,
    this.onAction,
    this.textFieldBuilder,
    this.unknownWidgetBuilder,
  });

  final Map<String, dynamic> content;
  final void Function(String action, Map<String, dynamic>? data)? onAction;
  final Widget Function(Map<String, dynamic> config)? textFieldBuilder;
  final Widget Function(String type, Map<String, dynamic> config)?
      unknownWidgetBuilder;

  @override
  Widget build(BuildContext context) => buildDynamicWidget(context, content);

  Widget buildDynamicWidget(
      BuildContext context, Map<String, dynamic> config) {
    final type = (config['type'] ?? 'text').toString();
    final children = _children(config['children']);

    switch (type) {
      case 'text':
        return Text(
          (config['text'] ?? '').toString(),
          style: _textStyle(config),
          textAlign: _textAlign(config['align']),
          maxLines: _int(config['maxLines']),
          overflow: config['ellipsis'] == true ? TextOverflow.ellipsis : null,
        );
      case 'image':
        final url = config['url']?.toString() ?? '';
        if (url.isEmpty) return const SizedBox.shrink();
        return Image.network(
          url,
          width: _double(config['width']),
          height: _double(config['height']),
          fit: _fit(config['fit']),
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
        );
      case 'button':
        return ElevatedButton(
          onPressed: config['action'] == null
              ? null
              : () => onAction?.call(
                    config['action'].toString(),
                    _map(config['data']),
                  ),
          child: Text((config['text'] ?? 'Button').toString()),
        );
      case 'column':
        return Column(
          mainAxisSize: _mainAxisSize(config['mainAxisSize']),
          crossAxisAlignment: _crossAxisAlignment(config['crossAxisAlignment']),
          mainAxisAlignment: _mainAxisAlignment(config['mainAxisAlignment']),
          children: children.map((e) => buildDynamicWidget(context, e)).toList(),
        );
      case 'row':
        return Row(
          mainAxisSize: _mainAxisSize(config['mainAxisSize']),
          crossAxisAlignment: _crossAxisAlignment(config['crossAxisAlignment']),
          mainAxisAlignment: _mainAxisAlignment(config['mainAxisAlignment']),
          children: children.map((e) => buildDynamicWidget(context, e)).toList(),
        );
      case 'container':
      case 'card':
        final child = children.isEmpty
            ? const SizedBox.shrink()
            : children.length == 1
                ? buildDynamicWidget(context, children.first)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        children.map((e) => buildDynamicWidget(context, e)).toList(),
                  );
        final decorated = Container(
          width: _double(config['width']),
          height: _double(config['height']),
          padding: _edgeInsets(config['padding']),
          margin: _edgeInsets(config['margin']),
          alignment: _alignment(config['alignment']),
          decoration: BoxDecoration(
            color: _color(config['backgroundColor']),
            borderRadius: BorderRadius.circular(_double(config['radius']) ?? 0),
            border: config['borderColor'] == null
                ? null
                : Border.all(color: _color(config['borderColor'])!),
          ),
          child: child,
        );
        return type == 'card'
            ? Card(
                elevation: _double(config['elevation']) ?? 1,
                margin: EdgeInsets.zero,
                child: decorated,
              )
            : decorated;
      case 'divider':
        return Divider(
          height: _double(config['height']) ?? 16,
          thickness: _double(config['thickness']),
          color: _color(config['color']),
        );
      case 'spacer':
        return SizedBox(
          width: _double(config['width']),
          height: _double(config['height']) ?? 12,
        );
      case 'icon':
        return Icon(
          _iconData(config['name']),
          size: _double(config['size']),
          color: _color(config['color']),
        );
      case 'textField':
        return textFieldBuilder?.call(config) ??
            TextField(
              decoration: InputDecoration(
                labelText: config['label']?.toString(),
                hintText: config['hint']?.toString(),
                border: const OutlineInputBorder(),
              ),
            );
      case 'list':
        return Column(
          children: children.map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: buildDynamicWidget(context, e),
            );
          }).toList(),
        );
      default:
        return unknownWidgetBuilder?.call(type, config) ??
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Unsupported widget: $type',
                  style: const TextStyle(color: Colors.red)),
            );
    }
  }

  List<Map<String, dynamic>> _children(dynamic value) {
    if (value is! List) return [];
    return value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Map<String, dynamic>? _map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  TextStyle _textStyle(Map<String, dynamic> c) => TextStyle(
        fontSize: _double(c['fontSize']),
        fontWeight: c['bold'] == true ? FontWeight.bold : FontWeight.normal,
        color: _color(c['color']),
        fontStyle: c['italic'] == true ? FontStyle.italic : FontStyle.normal,
      );

  double? _double(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');
  int? _int(dynamic v) => v is num ? v.toInt() : int.tryParse(v?.toString() ?? '');

  Color? _color(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().replaceFirst('#', '').replaceFirst('0x', '');
    final hex = raw.length == 6 ? 'FF$raw' : raw;
    final parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? null : Color(parsed);
  }

  EdgeInsets? _edgeInsets(dynamic value) {
    if (value == null) return null;
    if (value is num) return EdgeInsets.all(value.toDouble());
    if (value is List && value.length == 4) {
      return EdgeInsets.fromLTRB(
        _double(value[0]) ?? 0, _double(value[1]) ?? 0,
        _double(value[2]) ?? 0, _double(value[3]) ?? 0,
      );
    }
    return null;
  }

  TextAlign? _textAlign(dynamic v) => switch (v) {
        'center' => TextAlign.center,
        'right' => TextAlign.right,
        'justify' => TextAlign.justify,
        'left' => TextAlign.left,
        _ => null,
      };

  BoxFit _fit(dynamic v) => switch (v) {
        'contain' => BoxFit.contain,
        'cover' => BoxFit.cover,
        'fill' => BoxFit.fill,
        'fitWidth' => BoxFit.fitWidth,
        _ => BoxFit.cover,
      };

  MainAxisSize _mainAxisSize(dynamic v) =>
      v == 'min' ? MainAxisSize.min : MainAxisSize.max;

  MainAxisAlignment _mainAxisAlignment(dynamic v) => switch (v) {
        'center' => MainAxisAlignment.center,
        'end' => MainAxisAlignment.end,
        'spaceBetween' => MainAxisAlignment.spaceBetween,
        'spaceAround' => MainAxisAlignment.spaceAround,
        'spaceEvenly' => MainAxisAlignment.spaceEvenly,
        _ => MainAxisAlignment.start,
      };

  CrossAxisAlignment _crossAxisAlignment(dynamic v) => switch (v) {
        'center' => CrossAxisAlignment.center,
        'end' => CrossAxisAlignment.end,
        'stretch' => CrossAxisAlignment.stretch,
        _ => CrossAxisAlignment.start,
      };

  Alignment? _alignment(dynamic v) => switch (v) {
        'center' => Alignment.center,
        'topLeft' => Alignment.topLeft,
        'topRight' => Alignment.topRight,
        'bottomLeft' => Alignment.bottomLeft,
        'bottomRight' => Alignment.bottomRight,
        _ => null,
      };

  IconData _iconData(dynamic name) {
    const icons = <String, IconData>{
      'home': Icons.home, 'person': Icons.person, 'settings': Icons.settings,
      'email': Icons.email, 'phone': Icons.phone, 'search': Icons.search,
      'star': Icons.star, 'favorite': Icons.favorite, 'menu': Icons.menu,
      'add': Icons.add, 'check': Icons.check, 'info': Icons.info,
      'warning': Icons.warning, 'calendar': Icons.calendar_today,
      'location': Icons.location_on, 'edit': Icons.edit, 'delete': Icons.delete,
    };
    return icons[name?.toString()] ?? Icons.widgets;
  }
}
