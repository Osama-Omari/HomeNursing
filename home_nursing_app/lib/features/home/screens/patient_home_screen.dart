import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';
import 'package:home_nursing_app/features/appointments/screens/my_appointments_screen.dart';
import 'package:home_nursing_app/features/directory/screens/directory_screen.dart';
import 'package:home_nursing_app/features/notifications/screens/notifications_screen.dart';
import 'package:home_nursing_app/features/nurses/screens/nurses_screen.dart';
import 'package:home_nursing_app/features/orders/screens/my_orders_screen.dart';
import 'package:home_nursing_app/features/profile/screens/patient_profile_screen.dart';
import 'package:home_nursing_app/features/services/screens/service_details_screen.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentTab = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // ── Care Services ─────────────────────────────────────────
  static const List<Map<String, dynamic>> _careServices = [
    {
      'title': 'رعاية ما بعد العمليات',
      'icon': Icons.healing_rounded,
      'color1': Color(0xFF1A73C5),
      'color2': Color(0xFF00C6AE),
    },
    {
      'title': 'رعاية مرضى السكري',
      'icon': Icons.monitor_heart_rounded,
      'color1': Color(0xFF7C3AED),
      'color2': Color(0xFFDB2777),
    },
    {
      'title': 'رعاية كبار السن',
      'icon': Icons.elderly_rounded,
      'color1': Color(0xFF0891B2),
      'color2': Color(0xFF0D9488),
    },
    {
      'title': 'العلاج الطبيعي',
      'icon': Icons.self_improvement_rounded,
      'color1': Color(0xFFD97706),
      'color2': Color(0xFFB45309),
    },
    {
      'title': 'رعاية الجروح',
      'icon': Icons.medical_services_rounded,
      'color1': Color(0xFF059669),
      'color2': Color(0xFF047857),
    },
  ];

  // ── Additional Suggestions ────────────────────────────────
  static const List<Map<String, dynamic>> _suggestions = [
    {'title': 'الأطباء', 'icon': Icons.person_4_rounded},
    {'title': 'الصيدليات', 'icon': Icons.medication_rounded},
    {'title': 'معامل تحاليل', 'icon': Icons.science_rounded},
    {'title': 'التمريض', 'icon': Icons.medical_services_rounded},
  ];

  // ── Individual Services ───────────────────────────────────
  static const List<Map<String, dynamic>> _individualServices = [
    {'title': 'حقن وريدية', 'icon': Icons.vaccines_rounded},
    {'title': 'قياس ضغط الدم', 'icon': Icons.monitor_heart_rounded},
    {'title': 'تغيير ضمادات', 'icon': Icons.healing_rounded},
    {'title': 'متابعة الأدوية', 'icon': Icons.medication_liquid_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: false,
      appBar: _currentTab == 4 ? null : _buildAppBar(),
      body: IndexedStack(
        index: _currentTab,
        children: [
          // 0 - Home
          FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildHeaderBanner(),
                  const SizedBox(height: 28),
                  _buildSectionHeader('خدمات الرعاية', null),
                  const SizedBox(height: 14),
                  _buildCareServices(),
                  const SizedBox(height: 28),
                  _buildSectionHeader('إقتراحات إضافية', null),
                  const SizedBox(height: 14),
                  _buildSuggestionsGrid(),
                  const SizedBox(height: 28),
                  _buildSectionHeader('خدمات فردية', 'اطلب المزيد'),
                  const SizedBox(height: 14),
                  _buildIndividualServices(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          // 1 - Orders
          const MyOrdersScreen(),
          // 2 - Appointments
          const MyAppointmentsScreen(),
          // 3 - Nurses
          const NursesScreen(),
          // 4 - Profile
          const PatientProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── AppBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      centerTitle: true,
      title: Text(
        'الصفحة الرئيسية',
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notifications_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Header Banner ─────────────────────────────────────────
  Widget _buildHeaderBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Profile icon
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          // Greeting text
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'أهلاً مجدداً 👋',
                style: GoogleFonts.cairo(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
              Text(
                'كيف حالك اليوم؟',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Section Header ────────────────────────────────────────
  Widget _buildSectionHeader(String title, String? action) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (action != null)
            GestureDetector(
              onTap: () {},
              child: Text(
                action,
                style: GoogleFonts.cairo(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            const SizedBox(),
          Text(
            title,
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ── Care Services (horizontal scroll) ────────────────────
  Widget _buildCareServices() {
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: _careServices.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final s = _careServices[i];
          return _ServiceCard(
            title: s['title'] as String,
            icon: s['icon'] as IconData,
            color1: s['color1'] as Color,
            color2: s['color2'] as Color,
          );
        },
      ),
    );
  }

  // ── Suggestions Grid ──────────────────────────────────────
  Widget _buildSuggestionsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: _suggestions.length,
        itemBuilder: (context, i) {
          final s = _suggestions[i];
          VoidCallback? onTap;
          if (s['title'] == 'الأطباء') {
            onTap = () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const DirectoryScreen(type: DirectoryType.doctors),
              ),
            );
          } else if (s['title'] == 'الصيدليات') {
            onTap = () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const DirectoryScreen(type: DirectoryType.pharmacies),
              ),
            );
          }
          return _SuggestionTile(
            title: s['title'] as String,
            icon: s['icon'] as IconData,
            onTap: onTap,
          );
        },
      ),
    );
  }

  // ── Individual Services ───────────────────────────────────
  Widget _buildIndividualServices() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.5,
        ),
        itemCount: _individualServices.length,
        itemBuilder: (context, i) {
          final s = _individualServices[i];
          return _IndividualServiceCard(
            title: s['title'] as String,
            icon: s['icon'] as IconData,
          );
        },
      ),
    );
  }

  // ── Bottom Navigation ─────────────────────────────────────
  Widget _buildBottomNav() {
    const items = [
      {'icon': Icons.home_rounded, 'label': 'الرئيسية'},
      {'icon': Icons.shopping_bag_rounded, 'label': 'طلباتي'},
      {'icon': Icons.calendar_today_rounded, 'label': 'مواعيدي'},
      {'icon': Icons.medical_services_rounded, 'label': 'الممرضون'},
      {'icon': Icons.person_rounded, 'label': 'حسابي'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final item = items[i];
              final active = _currentTab == i;
              return GestureDetector(
                onTap: () => setState(() => _currentTab = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: active ? AppColors.primaryGradient : null,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 22,
                        color: active ? Colors.white : AppColors.textHint,
                      ),
                      if (active) ...[
                        const SizedBox(height: 3),
                        Text(
                          item['label'] as String,
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

// ── Service Card Widget ───────────────────────────────────────
class _ServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color1;
  final Color color2;

  const _ServiceCard({
    required this.title,
    required this.icon,
    required this.color1,
    required this.color2,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ServiceDetailsScreen(
            service: ServiceModel(
              id: title.hashCode.abs().toString().substring(0, 2),
              name: title,
              category: 'خدمات رعاية',
              subCategory: 'الرعاية المنزلية',
              description:
                  'خدمة تمريض متخصصة تشمل متابعة دورية للمريض وتقديم الرعاية اللازمة. '
                  'يتملك فريق متخصص بالخبرة والكفاءة اللازمة لتقديم أفضل رعاية طبية في '
                  'المنزل. يرجى تجهيز التجهيزات الطبية اللازمة قبل وصول الممرض.',
              pricePerDay: 45,
              isAvailable: true,
              icon: icon,
              color: color1,
            ),
          ),
        ),
      ),
      child: Container(
        width: 136,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.card,
          border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image area
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color1, color2],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 44),
              ),
            ),
            // Label
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Suggestion Tile Widget ────────────────────────────────────
class _SuggestionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  const _SuggestionTile({required this.title, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Individual Service Card Widget ────────────────────────────
class _IndividualServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;

  const _IndividualServiceCard({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ServiceDetailsScreen(
            service: ServiceModel(
              id: title.hashCode.abs().toString().substring(0, 2),
              name: title,
              category: 'خدمات فردية',
              subCategory: 'الرعاية المنزلية',
              description:
                  'خدمة فردية متخصصة هادفة إلى تقديم أفضل رعاية صحية منزلية سريعة '
                  'وفعالة. يقدم الممرض المتخصص الخدمة بشكل احترافي مع مراعاة '
                  'جميع احتياجات المريض بدقة وأمان.',
              pricePerDay: 35,
              isAvailable: true,
              icon: icon,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              width: 48,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(17),
                  bottomRight: Radius.circular(17),
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
