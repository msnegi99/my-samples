import 'package:flutter/material.dart';

class MatteElevatedButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final String text;
  final Color surfaceColor;    
  final Color foregroundColor; 
  final double elevation;       
  final double borderRadius;  
  final double width;
  final double height;

  const MatteElevatedButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.surfaceColor = const Color(0xFF556080), 
    this.foregroundColor = Colors.white,
    this.elevation = 8.0, 
    this.borderRadius = 10.0,
    this.width = 250,
    this.height = 50,
  });

  @override
  State<MatteElevatedButton> createState() => _MatteElevatedButtonState();
}

class _MatteElevatedButtonState extends State<MatteElevatedButton> {
  double _scale = 1.0;
  static const Duration _animationDuration = Duration(milliseconds: 100);

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _scale = 0.95;
    });
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _scale = 1.0;
    });
    widget.onPressed?.call();
  }

  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
    });
  }

  Color _getShadowColor() {
    return Color.lerp(widget.surfaceColor, Colors.black, 0.2)!.withValues(alpha:0.5);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.0, end: _scale),
        duration: _animationDuration,
        builder: (context, scaleValue, child) {
          return Transform.scale(
            scale: scaleValue,
            child: Container(
              alignment: Alignment.center,
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                color: widget.surfaceColor,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: _getShadowColor(),
                    offset: Offset(0, widget.elevation / 2), 
                    blurRadius: widget.elevation,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Text(
                widget.text,
                style: TextStyle(
                  color: widget.foregroundColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}