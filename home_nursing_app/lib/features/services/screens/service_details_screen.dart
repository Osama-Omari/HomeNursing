import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';
import 'package:home_nursing_app/features/services/screens/request_service_screen.dart';

// ── Service Model ─────────────────────────────────────────────
class ServiceModel {
  final String id;
  final String name;
  final String category;
  final String subCategory;
  final String description;
  final double pricePerDay;
  final bool isAvailable;
  final IconData icon;
  final Color color;

  const ServiceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.pricePerDay,
    required this.isAvailable,
    required this.icon,
    required this.color,
  });
}

// ── Service Details Screen ────────────────────────────────────
class ServiceDetailsScreen extends StatefulWidget {
  final ServiceModel service;

  const ServiceDetailsScreen({super.key, required this.service});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showStickyTitle = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final show = _scrollController.offset > 200;
      if (show != _showStickyTitle) setState(() => _showStickyTitle = show);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: false,
      appBar: _buildAppBar(s.name),
      body: Stack(
        children: [
          // ── Scrollable content ─────────────────────────
          SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Location banner
                _buildLocationBanner(),

                // Hero image
                _buildHeroImage(s),

                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // ── Title ─────────────────────────
                      Text(
                        s.name,
                        style: GoogleFonts.cairo(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // ── Category badge ────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: s.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: s.color.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          s.category,
                          style: GoogleFonts.cairo(
                            color: s.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Description ───────────────────
                      Text(
                        s.description,
                        textAlign: TextAlign.right,
                        style: GoogleFonts.cairo(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.8,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Info rows ─────────────────────
                      _buildInfoCard(s),
                      const SizedBox(height: 20),

                      // ── Extra info section ────────────
                      _buildExtraInfo(s),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Sticky bottom button ───────────────────────
          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomBar(s)),
        ],
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(String title) {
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
      title: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        child: Text(_showStickyTitle ? title : title),
      ),
    );
  }

  // ── Location Banner ────────────────────────────────────
  Widget _buildLocationBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.location_on_rounded,
            color: AppColors.primary,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            'أنت داخل نطاق خدمة عمّان الكبرى',
            style: GoogleFonts.cairo(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero Image ─────────────────────────────────────────
  Widget _buildHeroImage(ServiceModel s) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      height: 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            s.color.withValues(alpha: 0.5),
            AppColors.primary.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: s.color.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background pattern
            Positioned.fill(
              child: CustomPaint(painter: _CirclePatternPainter()),
            ),
            // Big icon
            Icon(
              s.icon,
              color: Colors.white.withValues(alpha: 0.25),
              size: 160,
            ),
            // Centered icon
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Icon(s.icon, color: Colors.white, size: 46),
            ),
          ],
        ),
      ),
    );
  }

  // ── Info Card ──────────────────────────────────────────
  Widget _buildInfoCard(ServiceModel s) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
      ),
      child: Column(
        children: [
          _infoRow(
            icon: Icons.category_rounded,
            label: 'الفئة: ${s.subCategory}',
            color: AppColors.primary,
            isFirst: true,
          ),
          const Divider(
            color: Color(0xFF1E2E4A),
            height: 1,
            indent: 18,
            endIndent: 18,
          ),
          _infoRow(
            icon: Icons.payments_rounded,
            label: 'السعر: ${s.pricePerDay.toStringAsFixed(0)} د.أ / يوم',
            color: const Color(0xFF10B981),
          ),
          const Divider(
            color: Color(0xFF1E2E4A),
            height: 1,
            indent: 18,
            endIndent: 18,
          ),
          _infoRow(
            icon: Icons.location_on_rounded,
            label: 'الموقع: داخل نطاق عمّان الكبرى',
            color: AppColors.accent,
            isLast: true,
            isBadge: true,
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required Color color,
    bool isFirst = false,
    bool isLast = false,
    bool isBadge = false,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18, isFirst ? 16 : 12, 18, isLast ? 16 : 12),
      child: isBadge
          ? Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: color.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: color, size: 13),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
    );
  }

  // ── Extra Info ─────────────────────────────────────────
  Widget _buildExtraInfo(ServiceModel s) {
    final rows = [
      ('#${s.id}', 'رقم الخدمة'),
      (s.category, 'النوع'),
      (s.subCategory, 'الفئة'),
      (s.isAvailable ? 'متاحة' : 'غير متاحة', 'الحالة'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Text(
              'معلومات إضافية',
              style: GoogleFonts.cairo(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Divider(color: Color(0xFF1E2E4A), height: 1),
          ...rows.asMap().entries.map((e) {
            final isLast = e.key == rows.length - 1;
            final row = e.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        row.$1,
                        style: GoogleFonts.cairo(
                          color: row.$2 == 'الحالة'
                              ? (s.isAvailable
                                    ? const Color(0xFF10B981)
                                    : AppColors.error)
                              : AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        row.$2,
                        style: GoogleFonts.cairo(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  const Divider(
                    color: Color(0xFF1E2E4A),
                    height: 1,
                    indent: 18,
                    endIndent: 18,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ── Bottom bar ─────────────────────────────────────────
  Widget _buildBottomBar(ServiceModel s) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: s.isAvailable
              ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RequestServiceScreen(service: s),
                  ),
                )
              : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: s.isAvailable ? AppColors.primaryGradient : null,
              color: s.isAvailable ? null : AppColors.card,
              borderRadius: BorderRadius.circular(18),
              boxShadow: s.isAvailable
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_checkout_rounded,
                  color: s.isAvailable ? Colors.white : AppColors.textHint,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'اطلب هذه الخدمة',
                  style: GoogleFonts.cairo(
                    color: s.isAvailable ? Colors.white : AppColors.textHint,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Circle pattern painter ─────────────────────────────────────
class _CirclePatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.8, size.height * 0.2),
        60.0 + i * 40,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
