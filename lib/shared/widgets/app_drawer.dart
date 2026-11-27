import 'package:material_ui/material_ui.dart';
import '../../app/app_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localization.dart';
import 'app_logo.dart';

class AppDrawer extends StatefulWidget {
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  const AppDrawer({super.key, this.onThemeModeChanged});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currentLang = AppLocaleController.instance.locale.languageCode;

    return Drawer(
      backgroundColor: const Color(0xFF0E112A),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  const AppLogo(size: 46, borderRadius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('app_name'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          context.tr('learning_portal'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Profile Card
            Padding(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/profile');
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primaryPurple,
                        child: Icon(Icons.person, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('student_name'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              context.tr('student'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'ID: SP10248',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: Color(0xFFC4B5FD)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
            ),

            // Menu List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _sectionLabel(context.tr('main_menu')),
                  _drawerItem(0, Icons.home, context.tr('dashboard'), AppRouter.dashboard),
                  _drawerItem(1, Icons.menu_book, context.tr('my_courses'), '/courses'),
                  _drawerItem(2, Icons.description_outlined, context.tr('study_materials'), '/materials'),
                  _drawerItem(3, Icons.assignment_outlined, context.tr('assignments'), '/assignments'),
                  _drawerItem(4, Icons.fact_check_outlined, context.tr('exams'), '/exams'),
                  _drawerItem(5, Icons.workspace_premium_outlined, context.tr('certificates'), '/certificates'),
                  const SizedBox(height: 16),
                  _sectionLabel(context.tr('account_support')),
                  _drawerItem(
                    6,
                    Icons.account_balance_wallet_outlined,
                    context.tr('wallet'),
                    '/wallet',
                    badgeText: '₹ 1,250',
                    badgeColor: AppColors.accentGreen,
                  ),
                  _drawerItem(
                    7,
                    Icons.person_add_alt_1_outlined,
                    context.tr('referral'),
                    '/referrals',
                    badgeText: context.tr('refer_earn'),
                    badgeColor: AppColors.lightPurple,
                  ),
                  _drawerItem(8, Icons.headset_mic_outlined, context.tr('help_support'), '/support'),
                  _drawerItem(9, Icons.settings_outlined, context.tr('settings'), '/settings'),
                ],
              ),
            ),

            // Footer: Language, Dark Mode & Sign Out
            const Divider(color: AppColors.cardBorder),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.language_rounded, color: AppColors.lightPurple, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr('language'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: currentLang,
                      dropdownColor: const Color(0xFF1A1D3D),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('EN')),
                        DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                        DropdownMenuItem(value: 'bn', child: Text('বাংলা')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          AppLocaleController.instance.setLanguage(val);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.dark_mode, color: AppColors.lightPurple, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr('dark_mode'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ),
                  Switch(
                    value: isDarkMode,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primaryPurple,
                    onChanged: (val) {
                      widget.onThemeModeChanged?.call(
                        val ? ThemeMode.dark : ThemeMode.light,
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, AppRouter.login, (route) => false);
                  },
                  icon: const Icon(Icons.logout, color: AppColors.accentRed, size: 18),
                  label: Text(context.tr('sign_out'), style: const TextStyle(color: AppColors.accentRed)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.accentRed.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8, top: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _drawerItem(
    int index,
    IconData icon,
    String title,
    String routeName, {
    String? badgeText,
    Color? badgeColor,
  }) {
    final bool isSelected = selectedIndex == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        gradient: isSelected ? AppColors.primaryGradient : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: isSelected ? Colors.white : AppColors.textSecondary, size: 20),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.85),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badgeText != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: (badgeColor ?? AppColors.primaryPurple).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(color: badgeColor ?? Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            Icon(Icons.chevron_right, size: 18, color: isSelected ? Colors.white : AppColors.textSecondary),
          ],
        ),
        onTap: () {
          setState(() => selectedIndex = index);
          Navigator.pop(context);
          if (routeName != AppRouter.dashboard) {
            Navigator.pushNamed(context, routeName);
          }
        },
      ),
    );
  }
}
