import 'package:flutter/material.dart';

const Duration _animationDuration = Duration(milliseconds: 150);
const double _widgetSize = 60.0;

class NeumorphicIconToggle extends StatefulWidget {
  final bool initialValue;
  final ValueChanged<bool> onChanged;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Color? activeColor;
  final Color? color;

  const NeumorphicIconToggle({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.activeIcon = Icons.favorite,
    this.inactiveIcon = Icons.favorite_border,
    this.activeColor,
    this.color,
  });

  @override
  State<NeumorphicIconToggle> createState() => _NeumorphicIconToggleState();
}

class _NeumorphicIconToggleState extends State<NeumorphicIconToggle> {
  late bool _value;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  void _handleTap(TapDownDetails details) {
    setState(() {
      _isPressed = true;
    });
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
      _value = !_value;
    });
    widget.onChanged(_value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final baseColor = widget.color ?? colorScheme.surface;
    final activeColor = widget.activeColor ?? colorScheme.primary;
    final lightShadow = colorScheme.brightness == Brightness.dark ? Colors.white.withValues(alpha:0.1) : Colors.white.withValues(alpha:0.7);
    final darkShadow = colorScheme.brightness == Brightness.dark ? Colors.black.withValues(alpha:0.3) : Colors.grey.shade500;

    List<BoxShadow> getShadows(bool isPressed) {
      if (isPressed) {
        return [
          BoxShadow(
            color: darkShadow,
            offset: const Offset(1.5, 1.5),
            blurRadius: 3,
          ),
          BoxShadow(
            color: lightShadow,
            offset: const Offset(-1.5, -1.5),
            blurRadius: 3,
          ),
        ];
      } else {
        return [
          BoxShadow(
            color: darkShadow,
            offset: const Offset(3, 3),
            blurRadius: 6,
          ),
          BoxShadow(
            color: lightShadow,
            offset: const Offset(-3, -3),
            blurRadius: 6,
          ),
        ];
      }
    }

    return GestureDetector(
      onTapDown: _handleTap,
      onTapUp: _handleTapUp,
      child: AnimatedContainer(
        duration: _animationDuration,
        width: _widgetSize,
        height: _widgetSize,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(_widgetSize / 2),
          boxShadow: getShadows(_isPressed),
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: _animationDuration,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Icon(
              _value ? widget.activeIcon : widget.inactiveIcon,
              key: ValueKey<bool>(_value),
              color: _value ? activeColor : colorScheme.onSurface.withValues(alpha:0.7),
              size: _widgetSize * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}