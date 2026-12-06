  import 'package:flutter_widget_showcase/widgets/table/rubric_table.dart';

List<List<RubricCellData>> getSampleData() {
    return [
      // ROW 1 (Header Row)
      [
        RubricCellData(content: 'Criteria', isHeader: true),
        RubricCellData(content: 'A', isHeader: true),
        RubricCellData(content: 'B', isHeader: true),
        RubricCellData(content: 'C', isHeader: true),
        RubricCellData(content: 'D/F', isHeader: true),
        RubricCellData(content: 'Weight', isHeader: true),
      ],
      // ROW 2 (Neighborhood Problem Modeling)
      [
        RubricCellData(content: 'Neighborhood\nProblem Modeling', isHeader: true),
        RubricCellData(content: 'Regions modeled correctly (circle/polygon); flexible.'),
        RubricCellData(content: 'Works but minor issues.'),
        RubricCellData(content: 'Simplified only.'),
        RubricCellData(content: 'Missing.'),
        RubricCellData(content: '25%'),
      ],
      // ROW 3 (Solver Adaptation)
      [
        RubricCellData(content: 'Solver Adaptation\n(Three Approaches)', isHeader: true),
        RubricCellData(content: 'All three approaches adapted to neighborhoods.'),
        RubricCellData(content: 'Two adapted.'),
        RubricCellData(content: 'One adapted.'),
        RubricCellData(content: 'None adapted.'),
        RubricCellData(content: '30%'),
      ],
      // ROW 4 (Visualization)
      [
        RubricCellData(content: 'Visualization\n(leaflet/folium)', isHeader: true),
        RubricCellData(content: 'Clear map showing regions & chosen points.'),
        RubricCellData(content: 'Basic visualization.'),
        RubricCellData(content: 'Minimal static plot.'),
        RubricCellData(content: 'No visualization.'),
        RubricCellData(content: '25%'),
      ],
      // ROW 5 (Comparison & Final Report)
      [
        RubricCellData(content: 'Comparison &\nFinal Report', isHeader: true),
        RubricCellData(content: 'Comprehensive 2–3 page report with metrics & discussion.'),
        RubricCellData(content: 'Good but less depth.'),
        RubricCellData(content: 'Minimal.'),
        RubricCellData(content: 'Missing.'),
        RubricCellData(content: '20%'),
      ],
    ];
  }