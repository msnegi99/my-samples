import 'package:flutter/material.dart';

const Color _baseColor = Color(0xFFE0E0E0);
const Color _lightShadow = Colors.white;
const Color _darkShadow = Color(0xFFA7A7A7);
const Duration _animationDuration = Duration(milliseconds: 300);

class NeumorphicSlideButton extends StatefulWidget {
  final bool initialValue;
  final ValueChanged<bool> onChanged;
  final IconData leftIcon;
  final IconData rightIcon;

  const NeumorphicSlideButton({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.leftIcon = Icons.lock_open,
    this.rightIcon = Icons.lock,
  });

  @override
  State<NeumorphicSlideButton> createState() => _NeumorphicSlideButtonState();
}

class _NeumorphicSlideButtonState extends State<NeumorphicSlideButton> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  void _handleTap() {
    setState(() {
      _value = !_value;
    });
    widget.onChanged(_value);
  }

  @override
  Widget build(BuildContext context) {
    const double width = 120.0;
    const double height = 50.0;
    const double borderRadius = 25.0;

    const double sliderDiameter = height * 0.8;

    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: _baseColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: const [
            BoxShadow(color: _darkShadow, offset: Offset(4, 4), blurRadius: 5),
            BoxShadow(
              color: _lightShadow,
              offset: Offset(-4, -4),
              blurRadius: 5,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Icon(
                  widget.leftIcon,
                  color: _value
                      ? _darkShadow.withValues(alpha: 0.5)
                      : Colors.black,
                ),
                Icon(
                  widget.rightIcon,
                  color: _value
                      ? Colors.black
                      : _darkShadow.withValues(alpha: 0.5),
                ),
              ],
            ),

            AnimatedPositioned(
              duration: _animationDuration,
              curve: Curves.easeOutCubic,
              left: _value ? (width - sliderDiameter - 5.0) : 5.0,
              child: Container(
                width: sliderDiameter,
                height: sliderDiameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _baseColor,
                  boxShadow: [
                    BoxShadow(
                      color: _darkShadow.withValues(alpha: 0.8),
                      offset: const Offset(2, 2),
                      blurRadius: 3,
                      spreadRadius: -1,
                    ),
                    const BoxShadow(
                      color: _lightShadow,
                      offset: Offset(-2, -2),
                      blurRadius: 3,
                      spreadRadius: -1,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _value ? widget.rightIcon : widget.leftIcon,
                    color: _value ? Colors.redAccent : Colors.green,
                    size: sliderDiameter * 0.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
