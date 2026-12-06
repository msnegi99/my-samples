import 'dart:math' as math;

import 'package:flutter/material.dart';

class CustomizableCalendar extends StatefulWidget {
  final DateTime initialDisplayMonth;
  final DateTime? selectedDay;
  final ValueChanged<DateTime>? onDaySelected;
  final ValueChanged<DateTime>? onMonthChanged;

  final Color backgroundColor;
  final Color foregroundColor;
  final Color accentColor;
  final Color secondaryColor;

  const CustomizableCalendar({
    super.key,
    required this.initialDisplayMonth,
    this.selectedDay,
    this.onDaySelected,
    this.onMonthChanged,
    this.backgroundColor = Colors.white,
    this.foregroundColor = Colors.black87,
    this.accentColor = Colors.redAccent,
    this.secondaryColor = Colors.grey,
  });

  @override
  State<CustomizableCalendar> createState() => _CustomizableCalendarState();
}

class _CustomizableCalendarState extends State<CustomizableCalendar> {
  late DateTime _currentDisplayMonth;

  @override
  void initState() {
    super.initState();
    _currentDisplayMonth = widget.initialDisplayMonth;
  }

  @override
  void didUpdateWidget(covariant CustomizableCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDay != oldWidget.selectedDay) {
 
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _currentDisplayMonth = DateTime(
        _currentDisplayMonth.year,
        _currentDisplayMonth.month + offset,
        1,
      );
    });
    widget.onMonthChanged?.call(_currentDisplayMonth);
  }


  List<DateTime?> _getDaysInMonth(DateTime month) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final days = <DateTime?>[];

    final startingDayOfWeek = firstDayOfMonth.weekday % 7;
    for (int i = 0; i < startingDayOfWeek; i++) {
      days.add(null);
    }

    for (int i = 1; i <= DateTime(month.year, month.month + 1, 0).day; i++) {
      days.add(DateTime(month.year, month.month, i));
    }

    return days;
  }

  final List<String> _weekdays = const [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = math.min(constraints.maxWidth, 600.0);

        return Container(
          width: maxWidth,
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildWeekdayHeaders(),
              const SizedBox(height: 8),
              _buildDayGrid(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildNavButton(Icons.arrow_back_ios_new, () => _changeMonth(-1)),

          GestureDetector(
            onTap: () => _showMonthYearPicker(context),
            child: Text(
              '${_getMonthName(_currentDisplayMonth.month)} ${_currentDisplayMonth.year}',
              style: TextStyle(
                color: widget.foregroundColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          _buildNavButton(Icons.arrow_forward_ios, () => _changeMonth(1)),
        ],
      ),
    );
  }

  Future<void> _showMonthYearPicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _currentDisplayMonth,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: widget.accentColor),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked != null && picked != _currentDisplayMonth) {
      setState(() {
        _currentDisplayMonth = DateTime(picked.year, picked.month, 1);
      });
      widget.onMonthChanged?.call(_currentDisplayMonth);
    }
  }

  Widget _buildWeekdayHeaders() {
    return Row(
      children: _weekdays.map((day) {
        return Expanded(
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                color: day == 'Sun' || day == 'Sat'
                    ? widget.accentColor.withValues(alpha: 0.7)
                    : widget.foregroundColor.withValues(alpha: 0.7),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayGrid() {
    final days = _getDaysInMonth(_currentDisplayMonth);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.0,
        crossAxisSpacing: 4.0,
        mainAxisSpacing: 4.0,
      ),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        return day == null ? Container() : _buildDayCell(day);
      },
    );
  }

  Widget _buildDayCell(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentDay = DateTime(day.year, day.month, day.day);

    final bool isToday = currentDay == today;

    final bool isSelected =
        widget.selectedDay != null &&
        DateTime(
              widget.selectedDay!.year,
              widget.selectedDay!.month,
              widget.selectedDay!.day,
            ) ==
            currentDay;

    return GestureDetector(
      onTap: () => widget.onDaySelected?.call(day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? widget
                    .accentColor 
              : isToday
              ? widget.accentColor.withValues(
                  alpha: 0.1,
                ) 
              : widget.backgroundColor, 
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: TextStyle(
              color: isSelected
                  ? widget
                        .backgroundColor 
                  : isToday
                  ? widget
                        .accentColor 
                  : widget
                        .foregroundColor, 
              fontWeight: isSelected || isToday
                  ? FontWeight.bold
                  : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Icon(icon, color: widget.accentColor, size: 16),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month];
  }
}
