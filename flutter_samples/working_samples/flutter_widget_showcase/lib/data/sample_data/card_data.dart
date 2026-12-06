import 'package:flutter/material.dart';
import 'package:flutter_widget_showcase/utils/color_palette/color_palette.dart';

List<Map<String,dynamic>> cardData(){

 
    final List<Map<String, dynamic>> cardData = [
      {
        'title': 'Women\'s World Cup',
        'desc':
            'Experience the excitement of the ICC Women\'s Cricket World Cup with Gemini.',
        'icon': Icons.sports_cricket,
        'color': ColorPalette.accentPalette[0],
        'tag': 'New',
      },
      {
        'title': 'Storybook Creator',
        'desc':
            'Create personalized illustrated stories for children or adults based on any topic.',
        'icon': Icons.book,
        'color': ColorPalette.accentPalette[1],
        'tag': 'Popular',
      },
      {
        'title': 'Brainstorming Buddy',
        'desc':
            'Easily get inspired. Generate new ideas for parties, gifts, businesses, and much more.',
        'icon': Icons.lightbulb_outline,
        'color': ColorPalette.accentPalette[2],
        'tag': null,
      },
      {
        'title': 'Career Guide',
        'desc':
            'Unlock your career potential. Develop your skills and advance your professional journey.',
        'icon': Icons.work_outline,
        'color': ColorPalette.accentPalette[3],
        'tag': null,
      },
    ];

    return cardData;

}