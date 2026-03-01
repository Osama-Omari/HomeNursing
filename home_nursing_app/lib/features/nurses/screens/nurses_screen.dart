import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';

// ── Nurse Model ───────────────────────────────────────────────
class NurseModel {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final bool isAvailable;
  final double pricePerVisit;
  final int yearsExp;
  final List<String> skills;

  const NurseModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.isAvailable,
    required this.pricePerVisit,
    required this.yearsExp,
    required this.skills,
  });
}

// ── Filter Mode ───────────────────────────────────────────────
enum NurseFilter { all, nearest, topRated, available }

extension NurseFilterExt on NurseFilter {
  String get label {
    switch (this) {
      case NurseFilter.all:
        return 'الكل';
      case NurseFilter.nearest:
        return 'الأقرب';
      case NurseFilter.topRated:
        return 'الأعلى تقييماً';
      case NurseFilter.available:
        return 'المتاحين';
    }
  }
}

// ── Nurses Screen ─────────────────────────────────────────────
class NursesScreen extends StatefulWidget {
  const NursesScreen({super.key});

  @override
  State<NursesScreen> createState() => _NursesScreenState();
}

class _NursesScreenState extends State<NursesScreen>
    with SingleTickerProviderStateMixin {
  NurseFilter _filter = NurseFilter.nearest;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  static const List<NurseModel> _allNurses = [
    NurseModel(
      id: '1',
      name: 'أحمد محمد الخالدي',
      specialty: 'رعاية ما بعد العمليات',
      rating: 4.9,
      reviewCount: 128,
      distanceKm: 1.2,
      isAvailable: true,
      pricePerVisit: 45,
      yearsExp: 8,
      skills: ['حقن وريدية', 'تغيير ضمادات', 'متابعة الأدوية'],
    ),
    NurseModel(
      id: '2',
      name: 'سامي عمر الزيدي',
      specialty: 'رعاية مرضى السكري',
      rating: 4.7,
      reviewCount: 96,
      distanceKm: 2.5,
      isAvailable: true,
      pricePerVisit: 35,
      yearsExp: 5,
      skills: ['قياس السكر', 'الحمية الغذائية', 'حقن الأنسولين'],
    ),
    NurseModel(
      id: '3',
      name: 'خالد يوسف النابلسي',
      specialty: 'رعاية كبار السن',
      rating: 4.8,
      reviewCount: 74,
      distanceKm: 3.8,
      isAvailable: false,
      pricePerVisit: 55,
      yearsExp: 12,
      skills: ['العلاج الطبيعي', 'الرعاية المنزلية', 'متابعة الصحة'],
    ),
    NurseModel(
      id: '4',
      name: 'عمر سعيد العمري',
      specialty: 'العلاج الطبيعي',
      rating: 4.6,
      reviewCount: 55,
      distanceKm: 4.1,
      isAvailable: true,
      pricePerVisit: 60,
      yearsExp: 7,
      skills: ['تمارين إعادة التأهيل', 'التدليك العلاجي', 'الكهرباء الطبية'],
    ),
    NurseModel(
      id: '5',
      name: 'يوسف أحمد البدر',
      specialty: 'رعاية الجروح',
      rating: 4.5,
      reviewCount: 41,
      distanceKm: 6.3,
      isAvailable: false,
      pricePerVisit: 40,
      yearsExp: 4,
      skills: ['تغيير الضمادات', 'الجروح الجراحية', 'قياس ضغط الدم'],
    ),
    NurseModel(
      id: '6',
      name: 'محمد رائد الحسن',
      specialty: 'رعاية ما بعد العمليات',
      rating: 4.9,
      reviewCount: 182,
      distanceKm: 8.0,
      isAvailable: true,
      pricePerVisit: 50,
      yearsExp: 10,
      skills: ['العناية المركزة', 'حقن وريدية', 'مراقبة العلامات الحيوية'],
    ),
  ];

  List<NurseModel> get _filtered {
    var list = List<NurseModel>.from(_allNurses);

    // Search
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (n) =>
                n.name.toLowerCase().contains(q) ||
                n.specialty.toLowerCase().contains(q),
          )
          .toList();
    }

    // Filter
    switch (_filter) {
      case NurseFilter.all:
        break;
      case NurseFilter.nearest:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case NurseFilter.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case NurseFilter.available:
        list = list.where((n) => n.isAvailable).toList();
    }

    return list;
  }

  int get _totalCount => _allNurses.length;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    _searchController.addListener(
      () => setState(() => _searchQuery = _searchController.text),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _refreshFilter() {
    _animController
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ── Search bar ────────────────────────────────
          _buildSearchBar(),

          // ── Filter tabs ───────────────────────────────
          _buildFilterTabs(),

          // ── Location banner ───────────────────────────
          _buildLocationBanner(),

          const SizedBox(height: 4),

          // ── Nurse list ────────────────────────────────
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: _filtered.isEmpty ? _buildEmptyState() : _buildNurseList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      title: Text(
        'الممرضون',
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Search Bar ──────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        ),
        child: TextField(
          controller: _searchController,
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          style: GoogleFonts.cairo(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'ابحث عن الممرض...',
            hintStyle: GoogleFonts.cairo(
              color: AppColors.textHint,
              fontSize: 14,
            ),
            prefixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textHint,
                      size: 18,
                    ),
                  )
                : const Icon(
                    Icons.search_rounded,
                    color: AppColors.textHint,
                    size: 22,
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  // ── Filter Tabs ─────────────────────────────────────────
  Widget _buildFilterTabs() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: NurseFilter.values.map((f) {
            final isActive = _filter == f;
            return GestureDetector(
              onTap: () {
                setState(() => _filter = f);
                _refreshFilter();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : AppColors.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isActive
                        ? AppColors.primary
                        : const Color(0xFF1E2E4A),
                    width: 1,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Show total count badge on "الكل"
                    if (f == NurseFilter.all && !isActive) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+$_totalCount',
                          style: GoogleFonts.cairo(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      f.label,
                      style: GoogleFonts.cairo(
                        color: isActive
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Location Banner ─────────────────────────────────────
  Widget _buildLocationBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF10B981).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _refreshFilter,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: Color(0xFF10B981),
                size: 18,
              ),
            ),
          ),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'سيتم عرض الممرضين ضمن 25 كم',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF10B981),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.location_on_rounded,
                  color: Color(0xFF10B981),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  'الموقع مفعّل –',
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF10B981),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Nurse List ──────────────────────────────────────────
  Widget _buildNurseList() {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => _buildNurseCard(_filtered[i]),
    );
  }

  Widget _buildNurseCard(NurseModel nurse) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // ── Top row: avatar + info + availability ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Availability badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: nurse.isAvailable
                        ? const Color(0xFF10B981).withValues(alpha: 0.12)
                        : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: nurse.isAvailable
                          ? const Color(0xFF10B981).withValues(alpha: 0.4)
                          : AppColors.error.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: nurse.isAvailable
                              ? const Color(0xFF10B981)
                              : AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        nurse.isAvailable ? 'متاح' : 'غير متاح',
                        style: GoogleFonts.cairo(
                          color: nurse.isAvailable
                              ? const Color(0xFF10B981)
                              : AppColors.error,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Name + specialty
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        nurse.name,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        nurse.specialty,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Avatar
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ── Stats row (wrap so it never overflows) ──────
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 6,
              children: [
                _statChip(
                  icon: Icons.work_rounded,
                  value: '${nurse.yearsExp} سنوات',
                  color: AppColors.primary,
                ),
                _statChip(
                  icon: Icons.location_on_rounded,
                  value: '${nurse.distanceKm} كم',
                  color: const Color(0xFF10B981),
                ),
                _statChip(
                  icon: Icons.star_rounded,
                  value: '${nurse.rating} (${nurse.reviewCount})',
                  color: const Color(0xFFF59E0B),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Skills row ──────────────────────────────
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 6,
              runSpacing: 6,
              children: nurse.skills
                  .map(
                    (s) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF1E2E4A),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        s,
                        style: GoogleFonts.cairo(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 14),
            const Divider(color: Color(0xFF1E2E4A), height: 1),
            const SizedBox(height: 14),

            // ── Price + Book ────────────────────────────
            Row(
              children: [
                // Book button
                GestureDetector(
                  onTap: nurse.isAvailable ? () {} : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: nurse.isAvailable
                          ? AppColors.primaryGradient
                          : null,
                      color: nurse.isAvailable ? null : AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: nurse.isAvailable
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Text(
                      nurse.isAvailable ? 'احجز الآن' : 'غير متاح',
                      style: GoogleFonts.cairo(
                        color: nurse.isAvailable
                            ? Colors.white
                            : AppColors.textHint,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'سعر الزيارة',
                      style: GoogleFonts.cairo(
                        color: AppColors.textHint,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '${nurse.pricePerVisit.toStringAsFixed(0)} د.أ',
                      style: GoogleFonts.cairo(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.cairo(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Icon(icon, color: color, size: 13),
        ],
      ),
    );
  }

  // ── Empty State ─────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1E2E4A)),
            ),
            child: const Icon(
              Icons.person_search_rounded,
              color: AppColors.textHint,
              size: 40,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'لا يوجد ممرضون',
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _searchQuery.isNotEmpty
                ? 'لا توجد نتائج لـ "$_searchQuery"'
                : 'لا يوجد ممرضون متاحون في منطقتك حالياً.',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
