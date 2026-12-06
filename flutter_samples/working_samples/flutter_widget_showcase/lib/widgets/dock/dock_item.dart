import 'package:flutter/material.dart';

class DockItem extends StatefulWidget {
  final Widget icon;
  final VoidCallback onTap;
  final Color baseColor;

  const DockItem({
    super.key,
    required this.icon,
    required this.onTap,
    this.baseColor = Colors.transparent,
    required String label,
  });

  @override
  State<DockItem> createState() => _DockItemState();
}

class _DockItemState extends State<DockItem> {
  double _scale = 1.0;
  Color? _backgroundColor;

  static const Duration _animationDuration = Duration(milliseconds: 150);

  

  @override
  void initState() {
    super.initState();
    _backgroundColor = widget.baseColor;
  }

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _scale = 1.2;
      _backgroundColor = Colors.white12;
    });
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _scale = 1.0;
      _backgroundColor = widget.baseColor;
    });
    widget.onTap.call();
  }

  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
      _backgroundColor = widget.baseColor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: AnimatedContainer(
          duration: _animationDuration,
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: _backgroundColor,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: AnimatedScale(
            scale: _scale,
            duration: _animationDuration,
            curve: Curves.easeOut,
            child: widget.icon,
          ),
        ),
      ),
    );
  }
}
