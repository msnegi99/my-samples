import 'package:flutter/material.dart';

class ShowcaseCard extends StatefulWidget {
  const ShowcaseCard({super.key, this.widget});
  final Widget? widget;

  @override
  State<ShowcaseCard> createState() => _ShowcaseCardState();
}

class _ShowcaseCardState extends State<ShowcaseCard> {
  late Size size;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;
    final cardWidth = screenWidth * 0.25;
    final cardHeight = screenWidth * 0.25;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    final landscapeCardWidth = screenWidth * 0.15;
    final landscapeCardHeight = screenHeight * 0.15;

    final currentCardWidth = isPortrait ? cardWidth : landscapeCardWidth;
    final currentCardHeight = isPortrait ? cardHeight : landscapeCardHeight;

    return Card(
      margin: EdgeInsets.all(16.0),
      elevation: 1.0,
      color: Colors.white,
      shadowColor: Colors.grey,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: SizedBox(
          height: currentCardHeight,
          width: currentCardWidth,
          child: widget.widget,
        ),
      ),
    );
  }
}
