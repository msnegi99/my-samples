import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 

class CodeLanguage {
  final String key;
  final String name;
  final IconData icon;
  final Color color;

  CodeLanguage({required this.key, required this.name, required this.icon, required this.color});
}

class CodeSnippetViewer extends StatefulWidget {
  final String code;
  final Map<String, String> languageSnippets; // {'dart': '...', 'c#': '...'}
  final String initialLanguageKey;
  final Color backgroundColor;
  final Color lineNumberColor;
  final double fontSize;

  const CodeSnippetViewer({
    super.key,
    required this.code,
    this.languageSnippets = const {},
    this.initialLanguageKey = 'dart',
    this.backgroundColor = const Color(0xFF1E1E1E),
    this.lineNumberColor = const Color(0xFF555555),
    this.fontSize = 14.0,
  });

  @override
  State<CodeSnippetViewer> createState() => _CodeSnippetViewerState();
}

class _CodeSnippetViewerState extends State<CodeSnippetViewer> {
  String _currentLanguageKey = 'dart';
  double _copiedMessageOpacity = 0.0;
  
  final List<CodeLanguage> _supportedLanguages = [
    CodeLanguage(key: 'dart', name: 'Dart/Flutter', icon: Icons.flutter_dash, color: const Color(0xFF0175C2)),
    CodeLanguage(key: 'csharp', name: 'C#', icon: Icons.code, color: const Color(0xFF9400FF)),
    CodeLanguage(key: 'c_lang', name: 'C/C++', icon: Icons.settings_applications, color: const Color(0xFF00599C)),
  ];

  @override
  void initState() {
    super.initState();
    _currentLanguageKey = widget.initialLanguageKey;
  }
  
  void _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    setState(() {
      _copiedMessageOpacity = 1.0;
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _copiedMessageOpacity = 0.0;
        });
      }
    });
  }
  
  void _setLanguage(String key) {
    setState(() {
      _currentLanguageKey = key;
    });
  }

  String _getDisplayCode() {
    if (widget.languageSnippets.containsKey(_currentLanguageKey)) {
      return widget.languageSnippets[_currentLanguageKey]!;
    }
    return widget.code; 
  }

  List<String> _getCodeLines(String code) => code.split('\n');
  List<String> _getLineNumbers(int count) => List<String>.generate(count, (i) => (i + 1).toString());

  @override
  Widget build(BuildContext context) {
    final displayCode = _getDisplayCode();
    final codeLines = _getCodeLines(displayCode);
    final lineNumbers = _getLineNumbers(codeLines.length);
    final currentLang = _supportedLanguages.firstWhere((lang) => lang.key == _currentLanguageKey);

    return Container(
      margin: const EdgeInsets.all(16.0),
      constraints: const BoxConstraints(maxWidth: 800),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.white12),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(currentLang, displayCode),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        padding: const EdgeInsets.only(left: 16.0, right: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: lineNumbers.map((number) {
                            return Text(
                              number,
                              style: TextStyle(
                                color: widget.lineNumberColor,
                                fontSize: widget.fontSize,
                                fontFamily: 'monospace',
                                height: 1.5,
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: codeLines.map((line) {
                            return SelectableText(
                              line,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: widget.fontSize,
                                fontFamily: 'monospace',
                                height: 1.5,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          Center(
            child: AnimatedOpacity(
              opacity: _copiedMessageOpacity,
              duration: const Duration(milliseconds: 300),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: const Text(
                  'Copied!',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHeader(CodeLanguage currentLang, String displayCode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: widget.backgroundColor.withValues(alpha:0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12.0)),
        border: Border(bottom: BorderSide(color: Colors.white12, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(currentLang.icon, color: currentLang.color, size: 18),
              const SizedBox(width: 8),
              Text(
                '// ${currentLang.name} Snippet',
                style: TextStyle(
                  color: widget.lineNumberColor,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          
          Row(
            children: [
              ..._supportedLanguages.map((lang) {
                final isSelected = lang.key == _currentLanguageKey;
                return GestureDetector(
                  onTap: () => _setLanguage(lang.key),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Icon(
                      lang.icon,
                      color: isSelected ? lang.color : Colors.white30,
                      size: isSelected ? 22 : 18,
                    ),
                  ),
                );
              }),
              
              const SizedBox(width: 12),
              
              IconButton(
                icon: const Icon(Icons.copy, color: Colors.white),
                iconSize: 18,
                onPressed: () => _copyToClipboard(displayCode),
                tooltip: 'Copy Code',
              ),
            ],
          ),
        ],
      ),
    );
  }
}