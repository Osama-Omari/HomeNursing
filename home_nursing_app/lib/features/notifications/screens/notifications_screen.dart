import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';

// ── Notification Model ────────────────────────────────────────
class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime time;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.time,
    this.isRead = false,
  });
}

enum NotificationType { appointment, service, payment, system, reminder }

// ── Notifications Screen ──────────────────────────────────────
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // Mock notifications — replace with API data later
  late List<AppNotification> _notifications;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();

    final now = DateTime.now();
    _notifications = [
      AppNotification(
        id: '1',
        title: 'تم تأكيد موعدك',
        body: 'موعدك مع الممرض أحمد الخالدي غداً الساعة 10:00 صباحاً.',
        type: NotificationType.appointment,
        time: now.subtract(const Duration(minutes: 15)),
        isRead: false,
      ),
      AppNotification(
        id: '2',
        title: 'الممرض في الطريق',
        body: 'سيصل الممرض سامي العمر خلال 20 دقيقة إلى عنوانك.',
        type: NotificationType.service,
        time: now.subtract(const Duration(hours: 1)),
        isRead: false,
      ),
      AppNotification(
        id: '3',
        title: 'تم إتمام الخدمة',
        body: 'تم إنهاء جلسة العلاج الطبيعي بنجاح. قيّم تجربتك الآن!',
        type: NotificationType.service,
        time: now.subtract(const Duration(hours: 3)),
        isRead: false,
      ),
      AppNotification(
        id: '4',
        title: 'تأكيد الدفع',
        body: 'تم استلام دفعتك بقيمة 35 د.أ. لخدمة رعاية مرضى السكري.',
        type: NotificationType.payment,
        time: now.subtract(const Duration(days: 1, hours: 2)),
        isRead: true,
      ),
      AppNotification(
        id: '5',
        title: 'تذكير بالموعد',
        body: 'لديك موعد غداً الساعة 9:00 صباحاً. لا تنسَ!',
        type: NotificationType.reminder,
        time: now.subtract(const Duration(days: 1, hours: 5)),
        isRead: true,
      ),
      AppNotification(
        id: '6',
        title: 'تحديث التطبيق',
        body: 'إصدار جديد متاح! حدّث التطبيق للحصول على أفضل تجربة.',
        type: NotificationType.system,
        time: now.subtract(const Duration(days: 3)),
        isRead: true,
      ),
      AppNotification(
        id: '7',
        title: 'عرض خاص',
        body: 'احصل على خصم 20% على خدمة رعاية كبار السن هذا الأسبوع فقط!',
        type: NotificationType.system,
        time: now.subtract(const Duration(days: 5)),
        isRead: true,
      ),
    ];
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  void _markAllRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
  }

  void _markRead(AppNotification n) {
    setState(() => n.isRead = true);
  }

  void _dismiss(AppNotification n) {
    setState(() => _notifications.remove(n));
  }

  // Group notifications by "اليوم", "أمس", "هذا الأسبوع", "أقدم"
  Map<String, List<AppNotification>> get _grouped {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));

    final Map<String, List<AppNotification>> groups = {
      'اليوم': [],
      'أمس': [],
      'هذا الأسبوع': [],
      'أقدم': [],
    };

    for (final n in _notifications) {
      final d = DateTime(n.time.year, n.time.month, n.time.day);
      if (d == today) {
        groups['اليوم']!.add(n);
      } else if (d == yesterday) {
        groups['أمس']!.add(n);
      } else if (d.isAfter(weekAgo)) {
        groups['هذا الأسبوع']!.add(n);
      } else {
        groups['أقدم']!.add(n);
      }
    }
    // Remove empty groups
    groups.removeWhere((_, v) => v.isEmpty);
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: _notifications.isEmpty
            ? _buildEmptyState()
            : _buildNotificationList(),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────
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
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_unreadCount > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$_unreadCount',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            'الإشعارات',
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      actions: [
        if (_unreadCount > 0)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: TextButton(
              onPressed: _markAllRead,
              child: Text(
                'قراءة الكل',
                style: GoogleFonts.cairo(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── Grouped List ───────────────────────────────────────────
  Widget _buildNotificationList() {
    final groups = _grouped;
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        for (final entry in groups.entries) ...[
          _buildGroupHeader(entry.key),
          ...entry.value.map((n) => _buildNotificationTile(n)),
        ],
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildGroupHeader(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        label,
        textAlign: TextAlign.right,
        style: GoogleFonts.cairo(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildNotificationTile(AppNotification n) {
    final cfg = _typeConfig(n.type);

    return Dismissible(
      key: Key(n.id),
      direction: DismissDirection.startToEnd,
      onDismissed: (_) => _dismiss(n),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: const BoxDecoration(color: AppColors.error),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 26),
      ),
      child: GestureDetector(
        onTap: () => _markRead(n),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: n.isRead ? AppColors.surface : AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: n.isRead
                  ? const Color(0xFF1E2E4A)
                  : (cfg['color'] as Color).withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: n.isRead
                ? []
                : [
                    BoxShadow(
                      color: (cfg['color'] as Color).withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Unread dot ───────────────────────────────
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: n.isRead
                        ? Colors.transparent
                        : cfg['color'] as Color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // ── Content ──────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Title row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Time
                        Text(
                          _formatTime(n.time),
                          style: GoogleFonts.cairo(
                            color: AppColors.textHint,
                            fontSize: 11,
                          ),
                        ),
                        // Title
                        Text(
                          n.title,
                          style: GoogleFonts.cairo(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: n.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    // Body
                    Text(
                      n.body,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.cairo(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // ── Icon ─────────────────────────────────────
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (cfg['color'] as Color).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  cfg['icon'] as IconData,
                  color: cfg['color'] as Color,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Empty State ────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1E2E4A)),
            ),
            child: const Icon(
              Icons.notifications_off_rounded,
              color: AppColors.textHint,
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'لا توجد إشعارات',
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ستظهر هنا إشعاراتك عند وصولها.',
            style: GoogleFonts.cairo(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────
  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    if (diff.inDays == 1) return 'أمس';
    return 'منذ ${diff.inDays} أيام';
  }

  Map<String, dynamic> _typeConfig(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return {
          'icon': Icons.calendar_today_rounded,
          'color': AppColors.primary,
        };
      case NotificationType.service:
        return {
          'icon': Icons.medical_services_rounded,
          'color': AppColors.accent,
        };
      case NotificationType.payment:
        return {
          'icon': Icons.payments_rounded,
          'color': const Color(0xFF10B981),
        };
      case NotificationType.reminder:
        return {'icon': Icons.alarm_rounded, 'color': const Color(0xFFF59E0B)};
      case NotificationType.system:
        return {'icon': Icons.info_rounded, 'color': AppColors.textSecondary};
    }
  }
}
