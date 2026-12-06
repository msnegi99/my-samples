import 'package:material_ui/material_ui.dart';

extension UtilWidget on Widget {
  void toNextScreen(BuildContext context, Widget widget) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => widget,
      ),
    );
  }
}
