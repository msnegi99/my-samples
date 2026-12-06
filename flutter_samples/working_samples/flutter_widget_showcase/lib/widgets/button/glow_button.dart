import 'package:flutter/material.dart';

class GlowButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final BorderRadiusGeometry borderRadius;
  final String buttonText;
  final Color buttonColor;
  final TextStyle textStyle;
  final double initialBlurRadius;
  final double maxGlowRadius;
  final double spreadRadius;
  final double width;
  final double height;
  final bool isPulsing; 

  const GlowButton({
    super.key,
    required this.onPressed,
    this.borderRadius = const BorderRadius.all(Radius.circular(12.0)),
    this.buttonText = 'Glow Button',
    this.buttonColor = Colors.deepPurple,
    this.textStyle = const TextStyle(color: Colors.white, fontSize: 18),
    this.initialBlurRadius = 8.0,
    this.maxGlowRadius = 24.0,
    this.spreadRadius = 0,
    this.width = 200,
    this.height = 50,
    this.isPulsing = true,
  });

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  static const Duration _scaleDuration = Duration(milliseconds: 100);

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.0, end: _scale),
        duration: _scaleDuration,
        builder: (context, scaleValue, child) {
          return Transform.scale(
            scale: scaleValue,
            child: widget.isPulsing
                ? TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: widget.initialBlurRadius, end: widget.maxGlowRadius),
                    duration: const Duration(seconds: 2), 
                    curve: Curves.easeInOutSine,
                    builder: (context, blurValue, child) {
                      return _buildButtonContainer(blurValue);
                    },
                    
                    child: _buildButtonContainer(widget.initialBlurRadius), 
                  )
               
                : _buildButtonContainer(widget.initialBlurRadius),
          );
        },
      ),
    );
  }

  Widget _buildButtonContainer(double currentBlurRadius) {
    return Container(
      alignment: Alignment.center,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.buttonColor, 
        borderRadius: widget.borderRadius,
        boxShadow: [
          BoxShadow(
            color: widget.buttonColor.withValues(alpha:0.8), 
            blurRadius: currentBlurRadius,
            spreadRadius: widget.spreadRadius,
          ),
        ],
      ),
      child: Text(
        widget.buttonText,
        style: widget.textStyle,
      ),
    );
  }
}