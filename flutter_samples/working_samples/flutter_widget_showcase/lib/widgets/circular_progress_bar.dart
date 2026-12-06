import 'dart:math';
import 'package:flutter/material.dart';

class CircularProgressBar extends StatefulWidget {
  final double size; 
  final double value; 
  final String? displayValue; 
  final String label; 
  
  final Color progressBarColor; 
  final Color backgroundColor; 
  final Color labelColor; 
  final Color displayValueColor; 
  
  final double progressBarWidth; 
  final double backgroundBarWidth; 
  
  final double displayValueFontSize; 
  final double labelFontSize; 
  
  final Duration animationDuration; 

  const CircularProgressBar({
    super.key,
    this.size = 150.0,
    required this.value, 
    this.displayValue,
    required this.label,
    this.progressBarColor = const Color(0xFF00C853), 
    this.backgroundColor = const Color(0xFFE0E0E0), 
    this.labelColor = const Color(0xFF757575), 
    this.displayValueColor = const Color(0xFF424242), 
    this.progressBarWidth = 10.0, 
    this.backgroundBarWidth = 10.0, 
    this.displayValueFontSize = 30.0, 
    this.labelFontSize = 18.0, 
    this.animationDuration = const Duration(milliseconds: 800),
  }) : assert(value >= 0.0 && value <= 1.0, 'Value must be between 0.0 and 1.0');

  @override
  State<CircularProgressBar> createState() => _CircularProgressBarState();
}

class _CircularProgressBarState extends State<CircularProgressBar> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _animation = Tween<double>(begin: 0.0, end: widget.value).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    )..addListener(() {
      setState(() {});
    });

    _animationController.forward();
  }

  @override
  void didUpdateWidget(covariant CircularProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _animationController.duration = widget.animationDuration;
      _animation = Tween<double>(begin: oldWidget.value, end: widget.value).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
      );
      _animationController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    
    final totalHeight = widget.size + widget.labelFontSize * 2;

    return SizedBox(
      width: widget.size,
      height: totalHeight, 
      child: Column(
        children: [
          
          CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _CircularProgressBarPainter(
              currentValue: _animation.value,
              progressBarColor: widget.progressBarColor,
              backgroundColor: widget.backgroundColor,
              progressBarWidth: widget.progressBarWidth,
              backgroundBarWidth: widget.backgroundBarWidth,
              
              innerPadding: widget.progressBarWidth + 5.0, 
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(widget.progressBarWidth / 2 + 5), 
                child: Text(
                  widget.displayValue ?? '${(widget.value * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: widget.displayValueColor,
                    fontSize: widget.displayValueFontSize,
                    fontWeight: FontWeight.w900, 
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 30),
          
          
          Text(
            widget.label,
            style: TextStyle(
              color: widget.labelColor,
              fontSize: widget.labelFontSize,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}


class _CircularProgressBarPainter extends CustomPainter {
  final double currentValue; 
  final Color progressBarColor;
  final Color backgroundColor;
  final double progressBarWidth;
  final double backgroundBarWidth;
  final double innerPadding; 

  _CircularProgressBarPainter({
    required this.currentValue,
    required this.progressBarColor,
    required this.backgroundColor,
    required this.progressBarWidth,
    required this.backgroundBarWidth,
    this.innerPadding = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    
    
    final effectiveRadius = min(size.width, size.height);
    final maxStroke = max(progressBarWidth, backgroundBarWidth);
    
    
    final radius = effectiveRadius - (maxStroke / 2);

    
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = backgroundBarWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, backgroundPaint);

    
    final foregroundPaint = Paint()
      ..color = progressBarColor
      ..strokeWidth = progressBarWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round; 
    
    final double sweepAngle = 2 * pi * currentValue;
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, 
      sweepAngle, 
      false, 
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressBarPainter oldDelegate) {
    return oldDelegate.currentValue != currentValue ||
           oldDelegate.progressBarColor != progressBarColor ||
           oldDelegate.backgroundColor != backgroundColor;
  }
}