import 'package:material_ui/material_ui.dart';

import '../../shared/screens/student_screen_catalog.dart';
import '../../shared/screens/student_feature_screen.dart';

class MaterialsScreen extends StatelessWidget {
  const MaterialsScreen({super.key, this.onThemeModeChanged});

  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final definition = StudentScreenCatalog.byRoute('/materials')!;
    return StudentFeatureScreen(
      definition: definition,
      onThemeModeChanged: onThemeModeChanged,
    );
  }
}
