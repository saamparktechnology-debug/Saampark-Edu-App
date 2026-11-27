import 'package:material_ui/material_ui.dart';

import '../../shared/screens/student_screen_catalog.dart';
import '../../shared/screens/student_feature_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onThemeModeChanged});

  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final definition = StudentScreenCatalog.byRoute('/profile')!;
    return StudentFeatureScreen(
      definition: definition,
      onThemeModeChanged: onThemeModeChanged,
    );
  }
}
