import 'package:flutter/material.dart';

class DashboardHeroBanner extends StatelessWidget {
  final DateTime date;
  final int taskCount;
  final String statusTag;
  final Color startColor;
  final Color endColor;
  final Color primaryTextColor;
  final Color accentColor;

  const DashboardHeroBanner({
    super.key,
    required this.date,
    required this.taskCount,
    this.statusTag = 'AI-Report',
    this.startColor = const Color(0xFFF47B45),
    this.endColor = const Color(0xFF4A4AFF),
    this.primaryTextColor = Colors.white,
    this.accentColor = const Color(0xFFE0E0E0),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double padding = constraints.maxWidth * 0.05;
        final double baseFontSize = constraints.maxWidth * 0.05;

        return Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: startColor.withValues(alpha: 0.4),
                blurRadius: 20,
              ),
            ],
            gradient: LinearGradient(
              colors: [startColor, endColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: primaryTextColor,
                        size: baseFontSize * 0.7,
                      ),
                      SizedBox(width: constraints.maxWidth * 0.02),
                      Text(
                        '${date.day} ${_getMonthName(date.month)}',
                        style: TextStyle(
                          color: primaryTextColor,
                          fontSize: baseFontSize * 0.7,
                        ),
                      ),
                    ],
                  ),

                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: padding * 0.5,
                      vertical: padding * 0.2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Text(
                      statusTag,
                      style: TextStyle(
                        color: primaryTextColor,
                        fontSize: baseFontSize * 0.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: padding),

              Text(
                'Today\'s Ai Analysis',
                style: TextStyle(
                  color: accentColor.withValues(alpha: 0.8),
                  fontSize: baseFontSize * 0.6,
                ),
              ),

              RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: primaryTextColor,
                    fontSize: baseFontSize * 1.2,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                  children: [
                    TextSpan(text: 'You Have $taskCount\nTasks '),
                    WidgetSpan(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: padding * 0.4,
                          vertical: padding * 0.1,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(5.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Urgent',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: baseFontSize * 0.7,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(
                              Icons.trending_up,
                              color: Colors.black,
                              size: baseFontSize * 0.7,
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextSpan(text: ' for Today.'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month];
  }
}
