import 'package:flutter/material.dart';

class MinimalSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  const MinimalSearchBar({
    super.key,
    this.hintText = "Search for apps, settings, and documents",
    this.onChanged,
    this.controller,
  });

  @override
  State<MinimalSearchBar> createState() => _MinimalSearchBarState();
}

class _MinimalSearchBarState extends State<MinimalSearchBar> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  static const Color _baseColor = Color(0xFF1E1E1E);
  static const Color _unfocusedBorderColor = Color(0xFF3C3C3C);
  static const Color _focusedBorderColor = Color(0xFF0078D4); 
  static const Duration _animationDuration = Duration(milliseconds: 250);

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color currentBorderColor = _isFocused ? _focusedBorderColor : _unfocusedBorderColor;
    final double currentElevation = _isFocused ? 8.0 : 4.0;

    return AnimatedContainer(
      duration: _animationDuration,
      width: MediaQuery.of(context).size.width * 0.85, 
      height: 50,
      decoration: BoxDecoration(
        color: _baseColor,
        borderRadius: BorderRadius.circular(25.0), 
        border: Border.all(
          color: currentBorderColor,
          width: _isFocused ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: currentBorderColor.withValues(alpha:_isFocused ? 0.3 : 0.0), 
            blurRadius: currentElevation,
            spreadRadius: 1.0,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: Icon(
                Icons.search,
                color: _isFocused ? _focusedBorderColor : Colors.grey.shade400,
                size: 20,
              ),
            ),
            
            Expanded(
              child: TextField(
                controller: widget.controller,
                onChanged: widget.onChanged,
                focusNode: _focusNode,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: TextStyle(color: Colors.grey.shade600),
                  border: InputBorder.none, 
                  contentPadding: EdgeInsets.zero, 
                  isDense: true,
                ),
                cursorColor: _focusedBorderColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}