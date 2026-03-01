import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';

// ── Directory Type ─────────────────────────────────────────────
enum DirectoryType { doctors, pharmacies }

// ── Directory Entry Model ──────────────────────────────────────
class DirectoryEntry {
  final String id;
  final String name;
  final String specialty; // doctor specialty OR "" for pharmacy
  final String address;
  final String area;
  final String governorate;
  final String phone;
  final String? hours; // pharmacies only
  final bool? hasDelivery; // pharmacies only

  const DirectoryEntry({
    required this.id,
    required this.name,
    required this.specialty,
    required this.address,
    required this.area,
    required this.governorate,
    required this.phone,
    this.hours,
    this.hasDelivery,
  });
}

// ── Mock Data ──────────────────────────────────────────────────
const List<DirectoryEntry> _mockDoctors = [
  DirectoryEntry(
    id: '1',
    name: 'د/ مصطفى أبو زيد',
    specialty: 'أطفال وحديثي الولادة',
    address: 'شارع الجامعة الأردنية',
    area: 'الجبيهة',
    governorate: 'عمّان',
    phone: '0791234567',
  ),
  DirectoryEntry(
    id: '2',
    name: 'د/ علي أحمد السلامة',
    specialty: 'جراحة المخ والأعصاب والعمود الفقري',
    address: 'بجوار مستشفى الأردن',
    area: 'شميساني',
    governorate: 'عمّان',
    phone: '0771234567',
  ),
  DirectoryEntry(
    id: '3',
    name: 'د/ إيمان مجدي محمود',
    specialty: 'جراحة التجميل وإصلاح الحروق',
    address: 'بجوار مسجد الحصن',
    area: 'رابية',
    governorate: 'عمّان',
    phone: '0795441507',
  ),
  DirectoryEntry(
    id: '4',
    name: 'د/ مصطفى رجب',
    specialty: 'أنف وأذن وحنجرة',
    address: 'شارع عبدالمتوالي، متفرع من شارع الملك الحسين',
    area: 'وسط البلد',
    governorate: 'عمّان',
    phone: '0782802813',
  ),
  DirectoryEntry(
    id: '5',
    name: 'د/ خالد الزيدي',
    specialty: 'أمراض القلب والشرايين',
    address: 'شارع الستين، مقابل دوار السابع',
    area: 'السابع',
    governorate: 'عمّان',
    phone: '0791112233',
  ),
  DirectoryEntry(
    id: '6',
    name: 'د/ سامر الخالدي',
    specialty: 'طب العيون والليزك',
    address: 'شارع الأمير شاكر',
    area: 'الهاشمي',
    governorate: 'إربد',
    phone: '0777654321',
  ),
  DirectoryEntry(
    id: '7',
    name: 'د/ رنا الحسن',
    specialty: 'طب الأسنان والتقويم',
    address: 'مقابل المستشفى الحكومي',
    area: 'وسط إربد',
    governorate: 'إربد',
    phone: '0799887766',
  ),
];

const List<DirectoryEntry> _mockPharmacies = [
  DirectoryEntry(
    id: '1',
    name: 'صيدلية الشفاء',
    specialty: '',
    address: 'شارع الجامعة الأردنية مقابل البوابة الرئيسية',
    area: 'الجبيهة',
    governorate: 'عمّان',
    phone: '0791414578',
    hours: '24 ساعة',
    hasDelivery: true,
  ),
  DirectoryEntry(
    id: '2',
    name: 'صيدلية الأمل',
    specialty: '',
    address: 'خلف مجلس النواب',
    area: 'عبدون',
    governorate: 'عمّان',
    phone: '0777993757',
    hours: 'من 8 صباحاً حتى 12 منتصف الليل',
    hasDelivery: true,
  ),
  DirectoryEntry(
    id: '3',
    name: 'صيدلية الرازي',
    specialty: '',
    address: 'شارع التقوى مقابل المدرسة',
    area: 'السابع',
    governorate: 'عمّان',
    phone: '0788884125',
    hours: '24 ساعة',
    hasDelivery: false,
  ),
  DirectoryEntry(
    id: '4',
    name: 'صيدلية الحياة',
    specialty: '',
    address: 'مجمع الحمر التجاري',
    area: 'الشميساني',
    governorate: 'عمّان',
    phone: '0796543210',
    hours: 'من 9 صباحاً حتى 11 مساءً',
    hasDelivery: true,
  ),
  DirectoryEntry(
    id: '5',
    name: 'صيدلية الزهراء',
    specialty: '',
    address: 'شارع الملكة نور',
    area: 'وسط إربد',
    governorate: 'إربد',
    phone: '0771122334',
    hours: '24 ساعة',
    hasDelivery: true,
  ),
  DirectoryEntry(
    id: '6',
    name: 'صيدلية الوفاء',
    specialty: '',
    address: 'مقابل مستشفى الحكومي',
    area: 'حي النهضة',
    governorate: 'الزرقاء',
    phone: '0797654321',
    hours: 'من 8 صباحاً حتى 12 منتصف الليل',
    hasDelivery: false,
  ),
];

// ── Directory Screen ───────────────────────────────────────────
class DirectoryScreen extends StatefulWidget {
  final DirectoryType type;

  const DirectoryScreen({super.key, required this.type});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedGovernorate;
  String? _selectedArea;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  static const List<String> _governorates = [
    'جميع المحافظات',
    'عمّان',
    'إربد',
    'الزرقاء',
    'البلقاء',
    'مادبا',
    'الكرك',
    'عجلون',
    'جرش',
    'المفرق',
  ];

  List<DirectoryEntry> get _allEntries =>
      widget.type == DirectoryType.doctors ? _mockDoctors : _mockPharmacies;

  List<String> get _areas {
    final source =
        _selectedGovernorate == null || _selectedGovernorate == 'جميع المحافظات'
        ? _allEntries
        : _allEntries
              .where((e) => e.governorate == _selectedGovernorate)
              .toList();
    final areas = source.map((e) => e.area).toSet().toList();
    return ['جميع المراكز', ...areas];
  }

  List<DirectoryEntry> get _filtered {
    var list = List<DirectoryEntry>.from(_allEntries);
    if (_selectedGovernorate != null &&
        _selectedGovernorate != 'جميع المحافظات') {
      list = list.where((e) => e.governorate == _selectedGovernorate).toList();
    }
    if (_selectedArea != null && _selectedArea != 'جميع المراكز') {
      list = list.where((e) => e.area == _selectedArea).toList();
    }
    return list;
  }

  String get _title => widget.type == DirectoryType.doctors
      ? 'الأطباء المقترحون'
      : 'الصيدليات المقترحة';

  @override
  void initState() {
    super.initState();
    _selectedGovernorate = 'جميع المحافظات';
    _selectedArea = 'جميع المراكز';
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _copyPhone(String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'تم نسخ $phone',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.copy_rounded, color: Colors.white, size: 16),
          ],
        ),
        backgroundColor: AppColors.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            // ── Filters ───────────────────────────────
            _buildFilters(),

            // ── List ──────────────────────────────────
            Expanded(
              child: _filtered.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) =>
                          widget.type == DirectoryType.doctors
                          ? _buildDoctorCard(_filtered[i])
                          : _buildPharmacyCard(_filtered[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      centerTitle: true,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.textPrimary,
            size: 16,
          ),
        ),
      ),
      title: Text(
        _title,
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Filters ─────────────────────────────────────────────
  Widget _buildFilters() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          // Governorate
          _buildDropdown(
            value: _selectedGovernorate ?? 'جميع المحافظات',
            items: _governorates,
            onChanged: (v) {
              setState(() {
                _selectedGovernorate = v;
                _selectedArea = 'جميع المراكز';
              });
            },
          ),
          const SizedBox(height: 10),
          // Area
          _buildDropdown(
            value: _selectedArea ?? 'جميع المراكز',
            items: _areas,
            onChanged: (v) => setState(() => _selectedArea = v),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        dropdownColor: AppColors.card,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textSecondary,
        ),
        style: GoogleFonts.cairo(color: AppColors.textPrimary, fontSize: 14),
        items: items
            .map(
              (g) => DropdownMenuItem(
                value: g,
                child: Text(
                  g,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.cairo(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ── Doctor Card ─────────────────────────────────────────
  Widget _buildDoctorCard(DirectoryEntry e) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.textHint,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  e.name,
                  style: GoogleFonts.cairo(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),

                // Phone — tap to copy
                GestureDetector(
                  onTap: () => _copyPhone(e.phone),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.copy_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        e.phone,
                        style: GoogleFonts.cairo(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.phone_rounded,
                        color: AppColors.primary,
                        size: 14,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  e.specialty,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.cairo(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        '${e.address} — ${e.area}',
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: AppColors.textHint,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.textHint,
                      size: 13,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Pharmacy Card ───────────────────────────────────────
  Widget _buildPharmacyCard(DirectoryEntry e) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Pharmacy emblem icon
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.local_pharmacy_rounded,
              color: AppColors.accent,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  e.name,
                  style: GoogleFonts.cairo(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),

                // Address
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        e.address,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.textHint,
                      size: 13,
                    ),
                  ],
                ),

                // Hours
                if (e.hours != null) ...[
                  const SizedBox(height: 3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          e.hours!,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.access_time_rounded,
                        color: AppColors.textHint,
                        size: 13,
                      ),
                    ],
                  ),
                ],

                // Delivery badge
                if (e.hasDelivery == true) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF10B981).withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'خدمة التوصيل متاحة',
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF10B981),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.delivery_dining_rounded,
                            color: Color(0xFF10B981),
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Area
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        e.area,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: AppColors.textHint,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.grid_view_rounded,
                      color: AppColors.textHint,
                      size: 12,
                    ),
                  ],
                ),

                // Phone — tap to copy
                const SizedBox(height: 5),
                GestureDetector(
                  onTap: () => _copyPhone(e.phone),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.copy_rounded,
                        color: AppColors.primary,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        e.phone,
                        style: GoogleFonts.cairo(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.phone_rounded,
                        color: AppColors.primary,
                        size: 14,
                      ),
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

  // ── Empty State ─────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1E2E4A)),
            ),
            child: Icon(
              widget.type == DirectoryType.doctors
                  ? Icons.person_search_rounded
                  : Icons.local_pharmacy_rounded,
              color: AppColors.textHint,
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.type == DirectoryType.doctors
                ? 'لا يوجد أطباء في هذه المنطقة'
                : 'لا توجد صيدليات في هذه المنطقة',
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
