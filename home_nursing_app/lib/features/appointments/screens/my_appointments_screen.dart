import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';

// ── Appointment Status ─────────────────────────────────────────
enum AppointmentStatus { upcoming, completed, cancelled }

extension AppointmentStatusExt on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.upcoming:
        return 'قادم';
      case AppointmentStatus.completed:
        return 'منتهي';
      case AppointmentStatus.cancelled:
        return 'ملغي';
    }
  }

  Color get color {
    switch (this) {
      case AppointmentStatus.upcoming:
        return AppColors.primary;
      case AppointmentStatus.completed:
        return const Color(0xFF10B981);
      case AppointmentStatus.cancelled:
        return AppColors.error;
    }
  }

  IconData get icon {
    switch (this) {
      case AppointmentStatus.upcoming:
        return Icons.event_rounded;
      case AppointmentStatus.completed:
        return Icons.task_alt_rounded;
      case AppointmentStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }
}

// ── Appointment Model ──────────────────────────────────────────
class AppointmentModel {
  final String id;
  final String nurseName;
  final String service;
  final DateTime dateTime;
  final int durationMinutes;
  final AppointmentStatus status;
  final String governorate;
  final String address;

  const AppointmentModel({
    required this.id,
    required this.nurseName,
    required this.service,
    required this.dateTime,
    required this.durationMinutes,
    required this.status,
    required this.governorate,
    required this.address,
  });
}

// ── Filter Tab ─────────────────────────────────────────────────
enum AppointmentFilter { all, upcoming, completed, cancelled }

extension AppointmentFilterExt on AppointmentFilter {
  String get label {
    switch (this) {
      case AppointmentFilter.all:
        return 'الكل';
      case AppointmentFilter.upcoming:
        return 'قادمة';
      case AppointmentFilter.completed:
        return 'منتهية';
      case AppointmentFilter.cancelled:
        return 'ملغية';
    }
  }
}

// ── My Appointments Screen ─────────────────────────────────────
class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  AppointmentFilter _filter = AppointmentFilter.all;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // Week calendar state
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  static final _now = DateTime(2026, 3, 1);

  static final List<AppointmentModel> _appointments = [
    AppointmentModel(
      id: 'A1001',
      nurseName: 'أحمد محمد الخالدي',
      service: 'رعاية ما بعد العمليات',
      dateTime: DateTime(2026, 3, 5, 10, 0),
      durationMinutes: 120,
      status: AppointmentStatus.upcoming,
      governorate: 'عمّان',
      address: 'الجبيهة، شارع الجامعة',
    ),
    AppointmentModel(
      id: 'A1002',
      nurseName: 'سامي عمر الزيدي',
      service: 'رعاية مرضى السكري',
      dateTime: DateTime(2026, 3, 8, 9, 0),
      durationMinutes: 60,
      status: AppointmentStatus.upcoming,
      governorate: 'عمّان',
      address: 'الشميساني، شارع الملكة نور',
    ),
    AppointmentModel(
      id: 'A1003',
      nurseName: 'خالد يوسف النابلسي',
      service: 'رعاية كبار السن',
      dateTime: DateTime(2026, 3, 12, 14, 0),
      durationMinutes: 180,
      status: AppointmentStatus.upcoming,
      governorate: 'عمّان',
      address: 'تلاع العلي، شارع ٤',
    ),
    AppointmentModel(
      id: 'A1000',
      nurseName: 'عمر سعيد العمري',
      service: 'العلاج الطبيعي',
      dateTime: DateTime(2026, 2, 25, 11, 30),
      durationMinutes: 90,
      status: AppointmentStatus.completed,
      governorate: 'عمّان',
      address: 'وسط البلد، شارع الملك الحسين',
    ),
    AppointmentModel(
      id: 'A0999',
      nurseName: 'محمد رائد الحسن',
      service: 'حقن وريدية',
      dateTime: DateTime(2026, 2, 20, 8, 0),
      durationMinutes: 45,
      status: AppointmentStatus.completed,
      governorate: 'عمّان',
      address: 'مرج الحمام',
    ),
    AppointmentModel(
      id: 'A0998',
      nurseName: 'يوسف أحمد البدر',
      service: 'قياس ضغط الدم',
      dateTime: DateTime(2026, 2, 18, 16, 0),
      durationMinutes: 30,
      status: AppointmentStatus.cancelled,
      governorate: 'إربد',
      address: 'وسط إربد، مقابل البريد',
    ),
  ];

  List<AppointmentModel> get _filtered {
    switch (_filter) {
      case AppointmentFilter.all:
        return _appointments;
      case AppointmentFilter.upcoming:
        return _appointments
            .where((a) => a.status == AppointmentStatus.upcoming)
            .toList();
      case AppointmentFilter.completed:
        return _appointments
            .where((a) => a.status == AppointmentStatus.completed)
            .toList();
      case AppointmentFilter.cancelled:
        return _appointments
            .where((a) => a.status == AppointmentStatus.cancelled)
            .toList();
    }
  }

  List<AppointmentModel> _forDay(DateTime day) {
    return _appointments.where((a) {
      return a.dateTime.year == day.year &&
          a.dateTime.month == day.month &&
          a.dateTime.day == day.day;
    }).toList();
  }

  bool _hasAppointment(DateTime day) => _forDay(day).isNotEmpty;

  @override
  void initState() {
    super.initState();
    _focusedDay = _now;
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

  void _refreshAnim() {
    _animController
      ..reset()
      ..forward();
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
            // ── Mini calendar ─────────────────────────
            _buildWeekCalendar(),

            // ── Filter tabs ───────────────────────────
            _buildFilterTabs(),

            // ── Appointment list ──────────────────────
            Expanded(
              child: _filtered.isEmpty ? _buildEmptyState() : _buildList(),
            ),
          ],
        ),
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    final upcoming = _appointments
        .where((a) => a.status == AppointmentStatus.upcoming)
        .length;
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (upcoming > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$upcoming',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            'مواعيدي',
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ── Week Calendar ───────────────────────────────────────
  Widget _buildWeekCalendar() {
    // Show 7 days starting from Monday of week containing _focusedDay
    final weekStart = _focusedDay.subtract(
      Duration(days: _focusedDay.weekday - 1),
    );

    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    final dayNames = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          // Month + nav
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _focusedDay = _focusedDay.add(const Duration(days: 7));
                }),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF1E2E4A),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
              Text(
                _monthName(_focusedDay),
                style: GoogleFonts.cairo(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() {
                  _focusedDay = _focusedDay.subtract(const Duration(days: 7));
                }),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF1E2E4A),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Days — LayoutBuilder to fit any screen width
          LayoutBuilder(
            builder: (context, constraints) {
              // Each cell has margin: horizontal:1 → 2px per cell × 7 = 14px
              final cellWidth = (constraints.maxWidth - 14) / 7;
              return Row(
                children: List.generate(7, (i) {
                  final day = weekDays[i];
                  final isSelected =
                      _selectedDay != null &&
                      _selectedDay!.year == day.year &&
                      _selectedDay!.month == day.month &&
                      _selectedDay!.day == day.day;
                  final isToday =
                      day.year == _now.year &&
                      day.month == _now.month &&
                      day.day == _now.day;
                  final hasAppt = _hasAppointment(day);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDay = isSelected ? null : day;
                        _filter = AppointmentFilter.all;
                      });
                      _refreshAnim();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: cellWidth,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : isToday
                            ? AppColors.primary.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: isToday && !isSelected
                            ? Border.all(
                                color: AppColors.primary.withValues(alpha: 0.4),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Column(
                        children: [
                          Text(
                            dayNames[i].substring(0, 2),
                            style: GoogleFonts.cairo(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textHint,
                              fontSize: 9,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${day.day}',
                            style: GoogleFonts.cairo(
                              color: isSelected
                                  ? Colors.white
                                  : isToday
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: hasAppt
                                  ? (isSelected
                                        ? Colors.white
                                        : AppColors.accent)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Filter Tabs ─────────────────────────────────────────
  Widget _buildFilterTabs() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: AppointmentFilter.values.map((f) {
            final isActive = _filter == f && _selectedDay == null;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _filter = f;
                  _selectedDay = null;
                });
                _refreshAnim();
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
                child: Text(
                  f.label,
                  style: GoogleFonts.cairo(
                    color: isActive ? Colors.white : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── List ────────────────────────────────────────────────
  Widget _buildList() {
    final source = _selectedDay != null ? _forDay(_selectedDay!) : _filtered;
    if (source.isEmpty) return _buildEmptyState();
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: source.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => _buildCard(source[i]),
    );
  }

  // ── Appointment Card ────────────────────────────────────
  Widget _buildCard(AppointmentModel appt) {
    final status = appt.status;
    final isUpcoming = status == AppointmentStatus.upcoming;

    // Format date
    final weekDay = _weekDayName(appt.dateTime.weekday);
    final dateStr =
        '$weekDay، ${appt.dateTime.day} ${_monthNameShort(appt.dateTime.month)} ${appt.dateTime.year}';
    final timeStr =
        '${appt.dateTime.hour.toString().padLeft(2, '0')}:${appt.dateTime.minute.toString().padLeft(2, '0')}';
    final isPM = appt.dateTime.hour >= 12;
    final timeLabel = '$timeStr ${isPM ? "مساءً" : "صباحاً"}';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: status.color.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(
              color: status.color.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(21),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: status.color.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(status.icon, color: status.color, size: 13),
                      const SizedBox(width: 4),
                      Text(
                        status.label,
                        style: GoogleFonts.cairo(
                          color: status.color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                // Title + ID
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        appt.service,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: GoogleFonts.cairo(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'موعد #${appt.id}',
                        style: GoogleFonts.cairo(
                          color: AppColors.textHint,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Body ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              children: [
                // Nurse
                _infoRow(
                  icon: Icons.person_rounded,
                  label: appt.nurseName,
                  sublabel: 'الممرض',
                ),
                const SizedBox(height: 10),

                // Date + Time
                Row(
                  children: [
                    Expanded(
                      child: _infoRow(
                        icon: Icons.access_time_rounded,
                        label: timeLabel,
                        sublabel: 'الوقت',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _infoRow(
                        icon: Icons.calendar_today_rounded,
                        label: dateStr,
                        sublabel: 'التاريخ',
                        small: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Duration + Address
                Row(
                  children: [
                    Expanded(
                      child: _infoRow(
                        icon: Icons.timer_rounded,
                        label: '${appt.durationMinutes} دقيقة',
                        sublabel: 'المدة',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _infoRow(
                        icon: Icons.location_on_rounded,
                        label: appt.address,
                        sublabel: appt.governorate,
                        small: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(color: Color(0xFF1E2E4A), height: 1),
                const SizedBox(height: 14),

                // Actions
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (isUpcoming) ...[
                      _actionBtn(
                        label: 'إلغاء',
                        icon: Icons.close_rounded,
                        color: AppColors.error,
                        onTap: () => _confirmCancel(appt),
                      ),
                      _actionBtn(
                        label: 'تأجيل',
                        icon: Icons.schedule_rounded,
                        color: AppColors.accent,
                        onTap: () {},
                      ),
                      _buildCountdown(appt.dateTime),
                    ] else if (status == AppointmentStatus.completed)
                      _actionBtn(
                        label: 'إعادة الحجز',
                        icon: Icons.refresh_rounded,
                        color: AppColors.primary,
                        onTap: () {},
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

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String sublabel,
    bool small = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: GoogleFonts.cairo(
                  color: AppColors.textPrimary,
                  fontSize: small ? 11 : 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                sublabel,
                style: GoogleFonts.cairo(
                  color: AppColors.textHint,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: AppColors.primary, size: 14),
        ),
      ],
    );
  }

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.cairo(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountdown(DateTime dt) {
    final diff = dt.difference(_now);
    String text;
    if (diff.inDays > 0) {
      text = 'بعد ${diff.inDays} يوم';
    } else if (diff.inHours > 0) {
      text = 'بعد ${diff.inHours} ساعة';
    } else {
      text = 'اليوم';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _confirmCancel(AppointmentModel appt) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          MediaQuery.of(context).viewInsets.bottom + 40,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textHint,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_busy_rounded,
                color: AppColors.error,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'إلغاء الموعد',
              style: GoogleFonts.cairo(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'هل أنت متأكد من إلغاء موعد "${appt.service}"؟\nلا يمكن التراجع عن هذا الإجراء.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF1E2E4A),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'تراجع',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.error.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        'إلغاء الموعد',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1E2E4A)),
            ),
            child: const Icon(
              Icons.event_busy_rounded,
              color: AppColors.textHint,
              size: 40,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'لا توجد مواعيد',
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _selectedDay != null
                ? 'لا توجد مواعيد في هذا اليوم.'
                : 'لا توجد مواعيد في هذه الفئة.',
            style: GoogleFonts.cairo(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────
  String _monthName(DateTime d) {
    const months = [
      '',
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '${months[d.month]} ${d.year}';
  }

  String _monthNameShort(int m) {
    const months = [
      '',
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return months[m];
  }

  String _weekDayName(int w) {
    const days = [
      '',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    return days[w];
  }
}
