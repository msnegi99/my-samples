import 'dart:async';

import 'package:flutter/material.dart';

class RotationItem {
  final String text;
  final Widget content; // Metin, İkon veya Resim (CircleAvatar vb.)
  final Color backgroundColor;
  final Color textColor;

  RotationItem({
    required this.text,
    required this.content,
    required this.backgroundColor,
    required this.textColor,
  });
}

class VerticalTextRotator extends StatefulWidget {
  final List<RotationItem> items;
  final Duration rotationDuration;
  final Duration transitionDuration;
  final double width;
  final double height;
  final double borderRadius;

  const VerticalTextRotator({
    super.key,
    required this.items,
    this.rotationDuration = const Duration(seconds: 4),
    this.transitionDuration = const Duration(milliseconds: 600),
    this.width = 320.0,
    this.height = 80.0,
    this.borderRadius = 10.0,
  });

  @override
  State<VerticalTextRotator> createState() => _VerticalTextRotatorState();
}

class _VerticalTextRotatorState extends State<VerticalTextRotator> {
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.items.isNotEmpty) {
      _startRotation();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startRotation() {
    _timer = Timer.periodic(widget.rotationDuration, (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.items.length;
        });
      }
    });
  }

  Widget _slideTransitionBuilder(Widget child, Animation<double> animation) {
    final offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.0),
      end: Offset.zero,
    ).animate(animation);

    return ClipRect(
      child: SlideTransition(position: offsetAnimation, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Container(
        width: widget.width,
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.shade800,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        child: const Text(
          'No Items to Display',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    final currentItem = widget.items[_currentIndex];

    return AnimatedContainer(
      duration: widget.transitionDuration,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: currentItem.backgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: [
          BoxShadow(
            color: currentItem.backgroundColor.withValues(alpha:0.4),
            blurRadius: 10,
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: widget.transitionDuration,
        transitionBuilder: _slideTransitionBuilder,
        child: Padding(
          key: ValueKey<int>(_currentIndex),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              SizedBox(width: 48, height: 48, child: currentItem.content),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  currentItem.text,
                  style: TextStyle(
                    color: currentItem.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
