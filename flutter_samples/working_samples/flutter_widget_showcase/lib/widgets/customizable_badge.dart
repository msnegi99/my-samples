import 'package:flutter/material.dart';

class CustomizableBadge extends StatefulWidget {
  final IconData icon;
  final double size; 
  final double iconSize;
  final Color backgroundColor;
  final Color iconColor;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final double hoverScale; 
  final Duration animationDuration;
  final VoidCallback? onTap;

  const CustomizableBadge({
    super.key,
    required this.icon,
    this.size = 60.0,
    this.iconSize = 32.0,
    this.backgroundColor = Colors.blueAccent,
    this.iconColor = Colors.white,
    this.borderColor = Colors.transparent,
    this.borderWidth = 0.0,
    this.borderRadius = 15.0,
    this.hoverScale = 1.1,
    this.animationDuration = const Duration(milliseconds: 200),
    this.onTap,
  });

  @override
  State<CustomizableBadge> createState() => _CustomizableBadgeState();
}

class _CustomizableBadgeState extends State<CustomizableBadge> {
  double _scale = 1.0;

  void _onHover(bool isHovering) {
    setState(() {
      _scale = isHovering ? widget.hoverScale : 1.0;
    });
  }

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _scale = widget.hoverScale;
    });
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _scale = 1.0;
    });
    widget.onTap?.call();
  }

  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (event) => _onHover(true),
      onExit: (event) => _onHover(false),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: widget.onTap, 
        child: AnimatedScale(
          scale: _scale,
          duration: widget.animationDuration,
          curve: Curves.easeOutCubic,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(
                color: widget.borderColor,
                width: widget.borderWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.backgroundColor.withValues(alpha:0.4),
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              widget.icon,
              color: widget.iconColor,
              size: widget.iconSize,
            ),
          ),
        ),
      ),
    );
  }
}