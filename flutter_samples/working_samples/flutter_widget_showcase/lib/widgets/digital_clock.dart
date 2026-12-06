import 'dart:async';
import 'package:flutter/material.dart';

class DigitalClock extends StatefulWidget {
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final double borderWidth;
  final double borderRadius;
  final double width;
  final double height;
  final double textScaleFactor;

  const DigitalClock({
    super.key,
    this.backgroundColor = const Color(0xFF282C34),
    this.borderColor = const Color(0xFF61AFEF),
    this.textColor = Colors.white,
    this.borderWidth = 3.0,
    this.borderRadius = 12.0,
    this.width = 250.0,
    this.height = 100.0,
    this.textScaleFactor = 1.0,
  });

  @override
  State<DigitalClock> createState() => _DigitalClockState();
}

class _DigitalClockState extends State<DigitalClock> {
  late String _timeString;
  late Stream<DateTime> _clockStream;

  @override
  void initState() {
    super.initState();
    _timeString = _formatDateTime(DateTime.now());
    _clockStream = Stream<DateTime>.periodic(const Duration(seconds: 1), (
      count,
    ) {
      return DateTime.now();
    });
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.borderColor,
          width: widget.borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.borderColor.withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: StreamBuilder<DateTime>(
        stream: _clockStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            _timeString = _formatDateTime(snapshot.data!);
          }
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _timeString,
              style: TextStyle(
                color: widget.textColor,
                fontSize: 48 * widget.textScaleFactor,
                fontFamily: 'Digital',
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
