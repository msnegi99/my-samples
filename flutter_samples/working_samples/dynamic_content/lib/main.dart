import 'package:dynamic_content/flutter_dynamic_widget_library.dart';
import 'package:flutter/material.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  static const page = <String, dynamic>{
    'type': 'column',
    'children': [
      {'type': 'text', 'text': 'Dynamic content demo', 'fontSize': 24, 'bold': true},
      {'type': 'spacer', 'height': 12},
      {
        'type': 'card',
        'padding': 16,
        'radius': 12,
        'children': [
          {'type': 'text', 'text': 'Welcome!', 'fontSize': 20, 'bold': true},
          {'type': 'text', 'text': 'This screen is created from a JSON map.', 'color': '#555555'},
          {'type': 'spacer', 'height': 8},
          {'type': 'button', 'text': 'Continue', 'action': 'continue', 'data': {'page': 'home'}},
          {
            "type": "row",
            "mainAxisAlignment": "spaceBetween",
            "children": [
              {
                "type": "text",
                "text": "Location: India",
                "fontSize": 12
              },
              {
                "type": "text",
                "text": "Availability: Freelance",
                "fontSize": 12,
                "color": "#15803D",
                "bold": true
              }
            ]
          },
          {
            "type": "image",
            "url": "https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=900",
            "height": 180,
            "width": 320,
            "fit": "cover"
          },
          {
            "type": "row",
            "mainAxisAlignment": "spaceAround",
            "children": [
              {
                "type": "button",
                "text": "Save",
                "action": "save_profile",
                "data": {
                  "userId": 101,
                  "source": "sample"
                }
              },
              {
                "type": "button",
                "text": "Cancel",
                "action": "cancel_edit",
                "data": {
                  "returnTo": "profile"
                }
              }
            ]
          },
          {
            "type": "container",
            "padding": 14,
            "margin": [
              0,
              4,
              0,
              4
            ],
            "backgroundColor": "#EFF6FF",
            "borderColor": "#93C5FD",
            "radius": 10,
            "alignment": "center",
            "children": [
              {
                "type": "text",
                "text": "Centered information panel",
                "fontSize": 16,
                "bold": true,
                "color": "#1D4ED8"
              },
              {
                "type": "text",
                "text": "Container with padding, margin, background, border and rounded corners.",
                "fontSize": 12,
                "color": "#1E40AF",
                "align": "center"
              }
            ]
          },
          {
            "type": "row",
            "mainAxisAlignment": "spaceBetween",
            "crossAxisAlignment": "center",
            "children": [
              {
                "type": "text",
                "text": "Left item"
              },
              {
                "type": "text",
                "text": "Right item",
                "bold": true
              }
            ]
          },
          {
            "type": "textField",
            "label": "Full name",
            "hint": "Enter your full name"
          },
          {
            "type": "list",
            "children": [
              {
                "type": "row",
                "crossAxisAlignment": "center",
                "children": [
                  {
                    "type": "icon",
                    "name": "check",
                    "color": "#16A34A"
                  },
                  {
                    "type": "text",
                    "text": "Native Android development"
                  }
                ]
              },
              {
                "type": "row",
                "crossAxisAlignment": "center",
                "children": [
                  {
                    "type": "icon",
                    "name": "check",
                    "color": "#16A34A"
                  },
                  {
                    "type": "text",
                    "text": "Flutter cross-platform development"
                  }
                ]
              },
              {
                "type": "row",
                "crossAxisAlignment": "center",
                "children": [
                  {
                    "type": "icon",
                    "name": "check",
                    "color": "#16A34A"
                  },
                  {
                    "type": "text",
                    "text": "REST API integration"
                  }
                ]
              },
              {
                "type": "row",
                "crossAxisAlignment": "center",
                "children": [
                  {
                    "type": "icon",
                    "name": "check",
                    "color": "#16A34A"
                  },
                  {
                    "type": "text",
                    "text": "Bug fixing and app maintenance"
                  }
                ]
              }
            ]
          },

        ]
      },
      {'type': 'divider'},
      {'type': 'row', 'children': [
        {'type': 'icon', 'name': 'star', 'color': '#F5A623', 'size': 28},
        {'type': 'text', 'text': 'Reusable widgets from configuration', 'fontSize': 16}
      ]}
    ]
  };

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dynamic Widget Demo',
        home: Scaffold(
          appBar: AppBar(title: const Text('Widget Library')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: DynamicWidgetRenderer(
              content: page,
              onAction: (action, data) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Action: $action | Data: $data')),
                );
              },
            ),
          ),
        ),
      );
}
