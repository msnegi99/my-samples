import 'package:flutter/material.dart';

class SimpleStatusTagCard extends StatelessWidget {
  final String status;
  final String detail;
  final IconData icon;
  final Color iconColor;
  final Color cardColor;
  final Color textColor;
  final double cardSize;

  const SimpleStatusTagCard({
    super.key,
    this.status = 'In Progress',
    this.detail = '6 task',
    this.icon = Icons.bolt, 
    this.iconColor = const Color(0xFFFFF176), 
    this.cardColor = const Color(0xFF2C2C2C), 
    this.textColor = Colors.white,
    this.cardSize = 180, 
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: cardSize,
      height: cardSize * 0.45, 
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          
          Icon(
            icon,
            color: iconColor,
            size: cardSize * 0.18,
          ),
          const SizedBox(width: 10),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                status,
                style: TextStyle(
                  color: textColor,
                  fontSize: cardSize * 0.09,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                detail,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.7),
                  fontSize: cardSize * 0.08,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}