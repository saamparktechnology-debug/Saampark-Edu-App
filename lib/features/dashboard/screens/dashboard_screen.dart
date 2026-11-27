import 'package:material_ui/material_ui.dart';

import '../../../app/app_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/storage/token_storage.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/saampark_graphics.dart';
import '../../auth/services/auth_service.dart';
import '../services/dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.onThemeModeChanged});

  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  int _selectedTab = 0;
  String _searchQuery = '';
  Map<String, dynamic>? _summaryData;
  String? _offlineUserName;

  @override
  void initState() {
    super.initState();
    _loadOfflineProfile();
    _loadSummary();
  }

  Future<void> _loadOfflineProfile() async {
    final savedName = await TokenStorage.getSavedUserName();
    if (!mounted || savedName == null || savedName.isEmpty) return;
    setState(() => _offlineUserName = savedName);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSummary() async {
    try {
      final data = await DashboardService.getStudentSummary();
      if (!mounted) return;
      setState(() => _summaryData = data);
    } catch (_) {
      // Keep UI responsive with graceful defaults if backend is offline.
    }
  }

  String get _studentFirstName {
    final profile = _summaryData?['studentProfile'];
    if (profile is Map && profile['fullName'] is String) {
      final full = (profile['fullName'] as String).trim();
      if (full.isNotEmpty) return full.split(' ').first;
    }
    if (_offlineUserName != null && _offlineUserName!.isNotEmpty) {
      return _offlineUserName!.split(' ').first;
    }
    return 'Gopal';
  }

  String get _studentFullName {
    final profile = _summaryData?['studentProfile'];
    if (profile is Map && profile['fullName'] is String) {
      final full = (profile['fullName'] as String).trim();
      if (full.isNotEmpty) return full;
    }
    if (_offlineUserName != null && _offlineUserName!.isNotEmpty) {
      return _offlineUserName!;
    }
    return 'Gopal Chandra';
  }

  String get _studentCode {
    final profile = _summaryData?['studentProfile'];
    if (profile is Map && profile['studentCode'] is String) {
      final code = (profile['studentCode'] as String).trim();
      if (code.isNotEmpty) return code;
    }
    return 'SP10248';
  }

  String get _walletDisplay {
    final profile = _summaryData?['studentProfile'];
    if (profile is Map && profile['walletAvailableInr'] != null) {
      return '₹ ${profile['walletAvailableInr']}';
    }
    return '₹ 1,250';
  }

  List<Map<String, dynamic>> get _enrolledCourses {
    final raw = _summaryData?['enrolledCourses'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  void _handleBottomNavTap(int index) {
    if (index == 3) {
      Navigator.pushNamed(context, '/notifications');
      return;
    }
    if (index == 4) {
      Navigator.pushNamed(context, '/profile');
      return;
    }
    setState(() => _selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _HomeDashboardTab(
        studentFirstName: _studentFirstName,
        enrolledCourses: _enrolledCourses,
        searchController: _searchController,
        searchQuery: _searchQuery,
        onSearchChanged: (v) => setState(() => _searchQuery = v),
        onMenuTap: _openDrawer,
        onSwitchTab: (idx) => setState(() => _selectedTab = idx),
      ),
      _StudyResourcesTab(
        onMenuTap: _openDrawer,
      ),
      _AllServicesTab(
        onMenuTap: _openDrawer,
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: StudentDrawer(
        onThemeModeChanged: widget.onThemeModeChanged,
        studentName: _studentFullName,
        studentCode: _studentCode,
        walletBalance: _walletDisplay,
        selectedTabIndex: _selectedTab,
        onSelectDashboardTab: (idx) {
          Navigator.pop(context);
          setState(() => _selectedTab = idx);
        },
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.screenBgGradient),
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _selectedTab,
            children: screens,
          ),
        ),
      ),
      bottomNavigationBar: _GlowingBottomNavBar(
        selectedIndex: _selectedTab,
        onTap: _handleBottomNavTap,
      ),
    );
  }
}

class StudentDashboardScreen extends DashboardScreen {
  const StudentDashboardScreen({super.key, super.onThemeModeChanged});
}

// ============================================================================
// SHARED TOP BAR (Matches all 3 reference photos)
// ============================================================================
class _SaamparkTopBar extends StatelessWidget {
  const _SaamparkTopBar({required this.onMenuTap});

  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: onMenuTap,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.menu_rounded, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 12),
          const AppLogo(size: 40, borderRadius: 11, showShadow: true),
          const SizedBox(width: 10),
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
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('portal_subtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/notifications'),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 26),
                Positioned(
                  right: 1,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.accentRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/profile'),
            child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 26),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 1: HOME DASHBOARD (Matches Photo 1)
// ============================================================================
class _HomeDashboardTab extends StatelessWidget {
  const _HomeDashboardTab({
    required this.studentFirstName,
    required this.enrolledCourses,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onMenuTap,
    required this.onSwitchTab,
  });

  final String studentFirstName;
  final List<Map<String, dynamic>> enrolledCourses;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onMenuTap;
  final ValueChanged<int> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final popularCourses = [
      (
        'Python\nProgramming',
        '4.8 (2.3K)',
        const PythonLogo3D(size: 46),
        const [Color(0xFF28559A), Color(0xFF16254A)],
        const Color(0xFF3E6EC2),
      ),
      (
        'Web\nDevelopment',
        '4.7 (1.9K)',
        const WebDevLogo3D(size: 46),
        const [Color(0xFF47318A), Color(0xFF1F1B4A)],
        const Color(0xFF7255C7),
      ),
      (
        'Advanced\nExcel',
        '4.8 (1.5K)',
        const ExcelLogo3D(size: 46),
        const [Color(0xFF1B7349), Color(0xFF0E3828)],
        const Color(0xFF2FA86E),
      ),
      (
        'AI\nMastery',
        '4.9 (3.1K)',
        const AiMasteryLogo3D(size: 46),
        const [Color(0xFF4A257A), Color(0xFF1F1240)],
        const Color(0xFF8348C9),
      ),
    ];

    final filteredPopular = searchQuery.trim().isEmpty
        ? popularCourses
        : popularCourses
            .where((c) => c.$1.toLowerCase().contains(searchQuery.trim().toLowerCase()))
            .toList();

    final firstEnrolled = enrolledCourses.isNotEmpty ? enrolledCourses.first : null;
    final courseTitle = (firstEnrolled?['title'] as String?) ?? 'Python Programming';
    final courseSub = (firstEnrolled?['status'] as String?) ?? context.tr('beginner_to_advanced');
    final progressNum = (firstEnrolled?['progressPercent'] as num?)?.toDouble() ?? 60.0;
    final progressFrac = (progressNum / 100).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SaamparkTopBar(onMenuTap: onMenuTap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    children: [
                      TextSpan(text: context.tr('welcome_back_prefix')),
                      TextSpan(
                        text: '$studentFirstName!',
                        style: const TextStyle(color: AppColors.secondary),
                      ),
                      const TextSpan(text: ' 👋'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('ready_to_learn'),
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1E3D),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF473E80)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: Color(0xFFC5CAE9), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          onChanged: onSearchChanged,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: context.tr('search_hint'),
                            hintStyle: const TextStyle(color: Color(0xFF8C92B8), fontSize: 14),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      if (searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            searchController.clear();
                            onSearchChanged('');
                          },
                          child: const Icon(Icons.close_rounded, color: Color(0xFFC5CAE9), size: 20),
                        )
                      else
                        const Icon(Icons.mic_none_rounded, color: Color(0xFFC5CAE9), size: 22),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Light Lavender Hero Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.lavenderBannerGradient,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0x226839F4),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                context.tr('saampark_learning'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                  color: Color(0xFF5A32D6),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              context.tr('your_learning_journey'),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1B4B),
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.tr('hero_banner_desc'),
                              style: const TextStyle(
                                fontSize: 12.2,
                                color: Color(0xFF424675),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/courses'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF7B4DFF), Color(0xFF5A2CE8)],
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x446332F8),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.play_circle_outline_rounded,
                                        color: Colors.white, size: 17),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        context.tr('explore_courses'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const StudyIllustration3D(scale: 0.92),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 4 Quick Action Square Tiles
                Row(
                  children: [
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.menu_book_rounded,
                        label: context.tr('my_courses'),
                        gradient: const [Color(0xFF8B5CFF), Color(0xFF6332F5)],
                        onTap: () => Navigator.pushNamed(context, '/courses'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.arrow_downward_rounded,
                        label: context.tr('downloads'),
                        gradient: const [Color(0xFF45D68E), Color(0xFF1FA66D)],
                        onTap: () => Navigator.pushNamed(context, '/materials'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.bookmark_border_rounded,
                        label: context.tr('bookmarks'),
                        gradient: const [Color(0xFFFF9A52), Color(0xFFE8642C)],
                        onTap: () => onSwitchTab(1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.bar_chart_rounded,
                        label: context.tr('my_progress'),
                        gradient: const [Color(0xFF4BA2FF), Color(0xFF246BFD)],
                        onTap: () => Navigator.pushNamed(context, '/exam-results'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // My Courses Section
                _SectionHeader(
                  title: context.tr('my_courses'),
                  actionLabel: context.tr('view_all'),
                  onActionTap: () => Navigator.pushNamed(context, '/courses'),
                ),
                const SizedBox(height: 12),

                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/course-details'),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 78,
                          height: 86,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF28559A), Color(0xFF152952)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(child: PythonLogo3D(size: 46)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                courseTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                courseSub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progressFrac,
                                        minHeight: 7,
                                        backgroundColor: const Color(0xFF2D335E),
                                        valueColor: const AlwaysStoppedAnimation(
                                          Color(0xFF9E70FF),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${progressNum.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Color(0xFF9F6BFF), Color(0xFF6B3DF8)],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.play_arrow_rounded,
                                        color: Colors.white, size: 20),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(Icons.play_circle_outline_rounded,
                                      size: 14, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      context.tr('lessons_12'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 6),
                                    child: Text('|', style: TextStyle(color: AppColors.border)),
                                  ),
                                  const Icon(Icons.access_time_rounded,
                                      size: 14, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  const Flexible(
                                    child: Text(
                                      '4h 30m',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),
                _SectionHeader(
                  title: context.tr('popular_courses'),
                  actionLabel: context.tr('view_all'),
                  onActionTap: () => Navigator.pushNamed(context, '/courses'),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Popular Courses Horizontal List
          SizedBox(
            height: 162,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredPopular.length,
              itemBuilder: (context, index) {
                final item = filteredPopular[index];
                return _PopularCourseCard(
                  title: item.$1,
                  rating: item.$2,
                  logo: item.$3,
                  colors: item.$4,
                  borderColor: item.$5,
                  onTap: () => Navigator.pushNamed(context, '/course-details'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 2: STUDY RESOURCES (Matches Photo 2)
// ============================================================================
class _StudyResourcesTab extends StatelessWidget {
  const _StudyResourcesTab({required this.onMenuTap});

  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SaamparkTopBar(onMenuTap: onMenuTap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('study_resources'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr('study_resources_sub'),
                            style: const TextStyle(
                              fontSize: 13.2,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const MiniLaptopBooks3D(),
                  ],
                ),
                const SizedBox(height: 18),

                // 2x2 Gradient Category Grid
                Row(
                  children: [
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.folder_outlined,
                        title: context.tr('study_materials'),
                        subtitle: context.tr('materials_card_sub'),
                        colors: const [Color(0xFF8338F6), Color(0xFF47259E)],
                        borderColor: const Color(0xFFB388FF),
                        onTap: () => Navigator.pushNamed(context, '/materials'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.assignment_outlined,
                        title: context.tr('assignments'),
                        subtitle: context.tr('assignments_card_sub'),
                        colors: const [Color(0xFF1585D6), Color(0xFF0E3D85)],
                        borderColor: const Color(0xFF56B8FF),
                        onTap: () => Navigator.pushNamed(context, '/assignments'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.quiz_outlined,
                        title: context.tr('test_series'),
                        subtitle: context.tr('test_series_sub'),
                        colors: const [Color(0xFF0FA968), Color(0xFF0C523E)],
                        borderColor: const Color(0xFF45E39E),
                        onTap: () => Navigator.pushNamed(context, '/exams'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.workspace_premium_outlined,
                        title: context.tr('certificates'),
                        subtitle: context.tr('certificates_card_sub'),
                        colors: const [Color(0xFFEB7315), Color(0xFF9C370B)],
                        borderColor: const Color(0xFFFFA959),
                        onTap: () => Navigator.pushNamed(context, '/certificates'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Upcoming Classes Header
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        color: AppColors.secondary, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('upcoming_classes'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/calendar'),
                      child: Row(
                        children: [
                          Text(
                            context.tr('view_all'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_rounded,
                              size: 16, color: AppColors.secondary),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Upcoming Classes Card
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _UpcomingClassTile(
                        day: '24',
                        month: 'Nov',
                        title: 'Python Programming',
                        liveLabel: context.tr('live_class'),
                        time: '7:00 PM - 8:00 PM',
                        status: context.tr('live_soon'),
                        isLive: true,
                        onTap: () => Navigator.pushNamed(context, '/class-details'),
                      ),
                      const Divider(color: AppColors.border, height: 1, indent: 14, endIndent: 14),
                      _UpcomingClassTile(
                        day: '26',
                        month: 'Nov',
                        title: 'Data Analysis with Excel',
                        liveLabel: context.tr('live_class'),
                        time: '6:30 PM - 7:30 PM',
                        status: context.tr('scheduled'),
                        isLive: false,
                        onTap: () => Navigator.pushNamed(context, '/class-details'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Quick Access
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppColors.secondary, size: 22),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.tr('quick_access'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.menu_book_rounded,
                        label: context.tr('my_courses'),
                        gradient: const [Color(0xFF8B5CFF), Color(0xFF6332F5)],
                        onTap: () => Navigator.pushNamed(context, '/courses'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.assignment_outlined,
                        label: context.tr('assignments'),
                        gradient: const [Color(0xFFFF9A52), Color(0xFFE8642C)],
                        onTap: () => Navigator.pushNamed(context, '/assignments'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.download_rounded,
                        label: context.tr('downloads'),
                        gradient: const [Color(0xFF4BA2FF), Color(0xFF246BFD)],
                        onTap: () => Navigator.pushNamed(context, '/materials'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickSquareTile(
                        icon: Icons.star_rounded,
                        label: context.tr('bookmarks'),
                        gradient: const [Color(0xFFFFC845), Color(0xFFE59417)],
                        onTap: () => Navigator.pushNamed(context, '/courses'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Bottom Keep Learning Promo Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xFF3E2982), Color(0xFF6942D6)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF7D5CE6)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('keep_learning_title'),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.tr('keep_learning_sub'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFDAD4F7),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/courses'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: Text(
                                  '${context.tr('explore_courses')} →',
                                  style: const TextStyle(
                                    color: Color(0xFF361F82),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const StudentHeadphonesGraphic(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 3: ALL STUDENT SERVICES (Matches Photo 3)
// ============================================================================
class _AllServicesTab extends StatelessWidget {
  const _AllServicesTab({required this.onMenuTap});

  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SaamparkTopBar(onMenuTap: onMenuTap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Purple Gradient Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF422C94), Color(0xFF7B4DFF)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFF8C66FF)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr('all_learning_needs'),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const StudyIllustration3D(scale: 0.92),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Quick Access Header
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppColors.secondary, size: 22),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.tr('quick_access'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 2x2 Quick Access Cards
                Row(
                  children: [
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.menu_book_rounded,
                        title: context.tr('my_courses'),
                        subtitle: context.tr('continue_learning'),
                        colors: const [Color(0xFF5D34C9), Color(0xFF281C66)],
                        borderColor: const Color(0xFF8C66FF),
                        onTap: () => Navigator.pushNamed(context, '/courses'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.assignment_outlined,
                        title: context.tr('assignments'),
                        subtitle: context.tr('your_tasks'),
                        colors: const [Color(0xFF1575C7), Color(0xFF0E2F6B)],
                        borderColor: const Color(0xFF4EB2FF),
                        onTap: () => Navigator.pushNamed(context, '/assignments'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.check_box_outlined,
                        title: context.tr('exams'),
                        subtitle: context.tr('exam_information'),
                        colors: const [Color(0xFF0D8F59), Color(0xFF0B4232)],
                        borderColor: const Color(0xFF39D996),
                        onTap: () => Navigator.pushNamed(context, '/exams'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _GradientFeatureCard(
                        icon: Icons.calendar_today_outlined,
                        title: context.tr('attendance'),
                        subtitle: context.tr('class_records'),
                        colors: const [Color(0xFFD96914), Color(0xFF802C09)],
                        borderColor: const Color(0xFFFFA04D),
                        onTap: () => Navigator.pushNamed(context, '/attendance'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // All Student Services Header
                Row(
                  children: [
                    const Icon(Icons.layers_rounded, color: Color(0xFF56A8FF), size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('all_student_services'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _ServiceListTile(
                  icon: Icons.menu_book_rounded,
                  title: context.tr('my_courses'),
                  subtitle: context.tr('my_courses_sub'),
                  gradient: const [Color(0xFF8C5AFF), Color(0xFF6032F5)],
                  onTap: () => Navigator.pushNamed(context, '/courses'),
                ),
                _ServiceListTile(
                  icon: Icons.auto_stories_rounded,
                  title: context.tr('course_details'),
                  subtitle: context.tr('course_details_sub'),
                  gradient: const [Color(0xFF3DA2FF), Color(0xFF1F63EB)],
                  onTap: () => Navigator.pushNamed(context, '/course-details'),
                ),
                _ServiceListTile(
                  icon: Icons.folder_outlined,
                  title: context.tr('study_materials'),
                  subtitle: context.tr('study_materials_sub'),
                  gradient: const [Color(0xFF2ED684), Color(0xFF139E5E)],
                  onTap: () => Navigator.pushNamed(context, '/materials'),
                ),
                _ServiceListTile(
                  icon: Icons.assignment_outlined,
                  title: context.tr('assignments'),
                  subtitle: context.tr('assignments_sub'),
                  gradient: const [Color(0xFFFF9A3D), Color(0xFFE06118)],
                  onTap: () => Navigator.pushNamed(context, '/assignments'),
                ),
                _ServiceListTile(
                  icon: Icons.check_box_outlined,
                  title: context.tr('exams'),
                  subtitle: context.tr('exams_sub'),
                  gradient: const [Color(0xFFA855F7), Color(0xFF6B21A8)],
                  onTap: () => Navigator.pushNamed(context, '/exams'),
                ),
                _ServiceListTile(
                  icon: Icons.live_tv_rounded,
                  title: context.tr('live_classes'),
                  subtitle: context.tr('live_classes_sub'),
                  gradient: const [Color(0xFFEC4899), Color(0xFFBE185D)],
                  onTap: () => Navigator.pushNamed(context, '/live-classes'),
                ),
                _ServiceListTile(
                  icon: Icons.ondemand_video_rounded,
                  title: context.tr('recorded_classes'),
                  subtitle: context.tr('recorded_classes_sub'),
                  gradient: const [Color(0xFF6366F1), Color(0xFF4338CA)],
                  onTap: () => Navigator.pushNamed(context, '/recorded-classes'),
                ),
                _ServiceListTile(
                  icon: Icons.insights_rounded,
                  title: context.tr('performance_analytics'),
                  subtitle: context.tr('performance_analytics_sub'),
                  gradient: const [Color(0xFF14B8A6), Color(0xFF0F766E)],
                  onTap: () => Navigator.pushNamed(context, '/performance'),
                ),
                _ServiceListTile(
                  icon: Icons.currency_rupee_rounded,
                  title: context.tr('redeem_wallet'),
                  subtitle: context.tr('redeem_wallet_sub'),
                  gradient: const [Color(0xFFF59E0B), Color(0xFFB45309)],
                  onTap: () => Navigator.pushNamed(context, '/redeem-wallet'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// GLOWING BOTTOM NAVIGATION BAR (Matches all 3 photos)
// ============================================================================
class _GlowingBottomNavBar extends StatelessWidget {
  const _GlowingBottomNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_rounded, context.tr('home'), false),
      (Icons.menu_book_rounded, context.tr('learning'), false),
      (Icons.calendar_month_outlined, context.tr('schedule'), false),
      (Icons.notifications_none_rounded, context.tr('updates'), true),
      (Icons.person_outline_rounded, context.tr('profile'), false),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.navBarBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: List.generate(items.length, (i) {
              final active = selectedIndex == i;
              final item = items[i];
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: active
                          ? BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x667B4DFF),
                                  blurRadius: 12,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            )
                          : null,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            item.$1,
                            size: 24,
                            color: active ? Colors.white : const Color(0xFFC5CAE9),
                          ),
                          if (item.$3)
                            Positioned(
                              right: -1,
                              top: -1,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.accentRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active ? const Color(0xFFC6A6FF) : const Color(0xFFB4B9D8),
                      ),
                    ),
                  ],
                ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// REUSABLE UI CARDS
// ============================================================================
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onActionTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                actionLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.secondary),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickSquareTile extends StatelessWidget {
  const _QuickSquareTile({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFFE0E4FF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularCourseCard extends StatelessWidget {
  const _PopularCourseCard({
    required this.title,
    required this.rating,
    required this.logo,
    required this.colors,
    required this.borderColor,
    required this.onTap,
  });

  final String title;
  final String rating;
  final Widget logo;
  final List<Color> colors;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 124,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: logo),
            const Spacer(),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    rating,
                    style: const TextStyle(fontSize: 11, color: Color(0xFFDADFF7)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientFeatureCard extends StatelessWidget {
  const _GradientFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0x2BFFFFFF),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: Colors.white, size: 21),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0x2BFFFFFF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 17),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xDDE8EAFF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingClassTile extends StatelessWidget {
  const _UpcomingClassTile({
    required this.day,
    required this.month,
    required this.title,
    required this.liveLabel,
    required this.time,
    required this.status,
    required this.isLive,
    required this.onTap,
  });

  final String day;
  final String month;
  final String title;
  final String liveLabel;
  final String time;
  final String status;
  final bool isLive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF282659),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    month,
                    style: const TextStyle(fontSize: 11, color: Color(0xFFC5C9E8)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.videocam_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '$liveLabel  |  $time',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isLive ? const Color(0xFF473594) : const Color(0xFF23305C),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isLive ? Icons.sensors_rounded : Icons.event_available_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    status,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceListTile extends StatelessWidget {
  const _ServiceListTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFFC5CAE9), size: 22),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// NAVIGATION DRAWER (Matches Cosmic Purple Drawer Design + 3-Language Switcher)
// ============================================================================
class StudentDrawer extends StatelessWidget {
  const StudentDrawer({
    super.key,
    this.onThemeModeChanged,
    this.studentName = 'Gopal Chandra',
    this.studentCode = 'SP10248',
    this.walletBalance = '₹ 1,250',
    this.selectedTabIndex = 0,
    this.onSelectDashboardTab,
  });

  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final String studentName;
  final String studentCode;
  final String walletBalance;
  final int selectedTabIndex;
  final ValueChanged<int>? onSelectDashboardTab;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currentLang = AppLocaleController.instance.locale.languageCode;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.78,
      backgroundColor: const Color(0xFF131633),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Top Purple Gradient Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6B3DF8), Color(0xFF9152FF)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
            ),
            child: Row(
              children: [
                const AppLogo(size: 48, borderRadius: 13),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('app_name'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr('learning_portal'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: Color(0xFFE0D7FF)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                // Profile Card
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/profile');
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C2043),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8C63FF), Color(0xFF4C7EFF)],
                            ),
                            border: Border.all(color: const Color(0xFF8E7CFF), width: 2),
                          ),
                          child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                studentName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.tr('student'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF332D66),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'ID: $studentCode',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFD2C4FF),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                _sectionHeader(context.tr('main_menu')),
                const SizedBox(height: 10),

                // Active Dashboard Pill
                GestureDetector(
                  onTap: () {
                    if (onSelectDashboardTab != null) {
                      onSelectDashboardTab!(0);
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9761FF), Color(0xFF6A38F5)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x88FFFFFF), width: 1),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x667B4DFF),
                          blurRadius: 14,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.home_rounded, color: Colors.white, size: 22),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            context.tr('dashboard'),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white),
                      ],
                    ),
                  ),
                ),

                _drawerItem(context, Icons.menu_book_rounded, context.tr('my_courses'), '/courses'),
                _drawerItem(context, Icons.live_tv_rounded, context.tr('live_classes'), '/live-classes'),
                _drawerItem(context, Icons.ondemand_video_rounded, context.tr('recorded_classes'), '/recorded-classes'),
                _drawerItem(context, Icons.description_outlined, context.tr('study_materials'), '/materials'),
                _drawerItem(context, Icons.assignment_outlined, context.tr('assignments'), '/assignments'),
                _drawerItem(context, Icons.check_box_outlined, context.tr('exams'), '/exams'),
                _drawerItem(context, Icons.workspace_premium_outlined, context.tr('certificates'), '/certificates'),

                const SizedBox(height: 16),
                _sectionHeader(context.tr('account_support')),
                const SizedBox(height: 8),

                _drawerItem(
                  context,
                  Icons.account_balance_wallet_outlined,
                  context.tr('wallet'),
                  '/wallet',
                  badge: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15383A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF257A67)),
                    ),
                    child: Text(
                      walletBalance,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentGreen,
                      ),
                    ),
                  ),
                ),
                _drawerItem(
                  context,
                  Icons.person_add_alt_1_outlined,
                  context.tr('referral'),
                  '/referrals',
                  badge: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B245A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF5D46B8)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.card_giftcard_rounded,
                            size: 13, color: Color(0xFFC09EFF)),
                        const SizedBox(width: 4),
                        Text(
                          context.tr('refer_earn'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD5C4FF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _drawerItem(context, Icons.headset_mic_outlined, context.tr('help_support'), '/support'),
                _drawerItem(context, Icons.settings_outlined, context.tr('settings'), '/settings'),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: AppColors.border, height: 1),
                ),

                // Quick Language Selector
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.language_rounded, color: Color(0xFFA28BFF), size: 22),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          context.tr('language'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: currentLang,
                          dropdownColor: const Color(0xFF1C2043),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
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

                const SizedBox(height: 6),

                // Dark Mode Switch Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.nightlight_round, color: Color(0xFFA28BFF), size: 22),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          context.tr('dark_mode'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Switch(
                        value: isDarkMode,
                        onChanged: (val) {
                          onThemeModeChanged?.call(val ? ThemeMode.dark : ThemeMode.light);
                        },
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Sign Out Button
                GestureDetector(
                  onTap: () async {
                    try {
                      await AuthService.logout();
                    } catch (_) {
                      await TokenStorage.clearTokens();
                    }
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.login, (_) => false);
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD95B7B), width: 1.2),
                      color: const Color(0x1AE85D75),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        const Icon(Icons.logout_rounded, color: Color(0xFFF0718D), size: 20),
                        const SizedBox(width: 12),
                        Text(
                          context.tr('sign_out'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF0718D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: Color(0xFF9399C6),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(child: Divider(color: AppColors.border, height: 1)),
      ],
    );
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String label,
    String route, {
    Widget? badge,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFD5DAFF), size: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFECEEFF),
                ),
              ),
            ),
            if (badge != null) ...[
              badge,
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF9BA1C9), size: 20),
          ],
        ),
      ),
    );
  }
}
