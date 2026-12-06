import 'package:flutter/material.dart';

class OutlineIconGroupButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color primaryColor;
  final double iconSize;

  const OutlineIconGroupButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.primaryColor = Colors.deepPurple,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final Color currentColor = isSelected ? primaryColor : primaryColor.withValues(alpha:0.4);
    final Color backgroundColor = isSelected ? primaryColor.withValues(alpha:0.1) : Colors.transparent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 75, 
        height: 75, 
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: currentColor,
            width: isSelected ? 2.0 : 1.0, 
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: currentColor,
              size: iconSize,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: currentColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}