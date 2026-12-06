import 'package:flutter/material.dart';

class UnderlineIconButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color baseColor;
  final Color hoverColor;
  final IconData icon;

  const UnderlineIconButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.baseColor = Colors.white70,
    this.hoverColor = Colors.redAccent,
    this.icon = Icons.arrow_forward_ios,
  });

  @override
  State<UnderlineIconButton> createState() => _UnderlineIconButtonState();
}

class _UnderlineIconButtonState extends State<UnderlineIconButton> {
  bool _isHovering = false;
  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final Color currentColor = _isHovering ? widget.hoverColor : widget.baseColor;

    return MouseRegion(
      onEnter: (event) => setState(() => _isHovering = true),
      onExit: (event) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: _duration,
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedDefaultTextStyle(
                duration: _duration,
                style: TextStyle(
                  color: currentColor,
                  fontSize: 16,
                  decoration: TextDecoration.underline,
                  decorationColor: currentColor,
                  decorationThickness: 2.0,
                  fontWeight: FontWeight.w500,
                ),
                child: Text(widget.text),
              ),
              const SizedBox(width: 6),
              AnimatedContainer(
                duration: _duration,
                transform: Matrix4.translationValues(_isHovering ? 5 : 0, 0, 0),
                child: Icon(
                  widget.icon,
                  color: currentColor,
                  size: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}