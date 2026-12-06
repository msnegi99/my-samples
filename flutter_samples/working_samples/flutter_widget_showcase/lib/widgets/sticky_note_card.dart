import 'package:flutter/material.dart';
import 'dart:math' as math;

class StickyNoteCard extends StatelessWidget {
  final Widget childWidget;
  final String title;
  final Color noteColor;
  final double rotationAngleDegrees;
  final double cardWidth;
  final double cardHeight;

  const StickyNoteCard({
    super.key,
    required this.childWidget,
    this.title = 'Widget Showcase',
    this.noteColor = const Color(0xFFFFF7A7),
    this.rotationAngleDegrees = -2.5,
    this.cardWidth = 300,
    this.cardHeight = 250,
  });

  @override
  Widget build(BuildContext context) {
    final double rotationAngle = rotationAngleDegrees * (math.pi / 180.0);

    return Transform.rotate(
      angle: rotationAngle,
      child: Container(
        width: cardWidth,
        height: cardHeight,
        margin: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: noteColor,
          borderRadius: BorderRadius.circular(5.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              offset: const Offset(8, 8),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.black12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              Expanded(
                child: Center(
                  child: Transform.rotate(
                    angle: -rotationAngle,
                    child: childWidget,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
