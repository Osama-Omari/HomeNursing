import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';

// ── Order Status ──────────────────────────────────────────────
enum OrderStatus { pending, accepted, inProgress, completed, cancelled }

extension OrderStatusExt on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'في الانتظار';
      case OrderStatus.accepted:
        return 'مقبول';
      case OrderStatus.inProgress:
        return 'قيد التنفيذ';
      case OrderStatus.completed:
        return 'مكتمل';
      case OrderStatus.cancelled:
        return 'ملغي';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return const Color(0xFFF59E0B);
      case OrderStatus.accepted:
        return AppColors.primary;
      case OrderStatus.inProgress:
        return AppColors.accent;
      case OrderStatus.completed:
        return const Color(0xFF10B981);
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatus.pending:
        return Icons.hourglass_top_rounded;
      case OrderStatus.accepted:
        return Icons.check_circle_outline_rounded;
      case OrderStatus.inProgress:
        return Icons.directions_run_rounded;
      case OrderStatus.completed:
        return Icons.task_alt_rounded;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }
}

// ── Order Model ───────────────────────────────────────────────
class ServiceOrder {
  final String id;
  final String serviceName;
  final String nurseName;
  final String date;
  final String time;
  final double price;
  final OrderStatus status;

  const ServiceOrder({
    required this.id,
    required this.serviceName,
    required this.nurseName,
    required this.date,
    required this.time,
    required this.price,
    required this.status,
  });
}

// ── My Orders Screen ──────────────────────────────────────────
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen>
    with SingleTickerProviderStateMixin {
  OrderStatus? _selectedFilter; // null = all
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  static const List<ServiceOrder> _mockOrders = [
    ServiceOrder(
      id: '#1042',
      serviceName: 'رعاية ما بعد العمليات',
      nurseName: 'أحمد محمد الخالدي',
      date: '2026/03/05',
      time: '10:00 صباحاً',
      price: 45.0,
      status: OrderStatus.inProgress,
    ),
    ServiceOrder(
      id: '#1041',
      serviceName: 'رعاية مرضى السكري',
      nurseName: 'سامي عمر الزيدي',
      date: '2026/03/03',
      time: '09:00 صباحاً',
      price: 35.0,
      status: OrderStatus.accepted,
    ),
    ServiceOrder(
      id: '#1040',
      serviceName: 'قياس ضغط الدم',
      nurseName: 'عمر سعيد العمري',
      date: '2026/02/28',
      time: '11:30 صباحاً',
      price: 20.0,
      status: OrderStatus.completed,
    ),
    ServiceOrder(
      id: '#1039',
      serviceName: 'رعاية كبار السن',
      nurseName: 'خالد يوسف النابلسي',
      date: '2026/02/25',
      time: '02:00 مساءً',
      price: 55.0,
      status: OrderStatus.completed,
    ),
    ServiceOrder(
      id: '#1038',
      serviceName: 'حقن وريدية',
      nurseName: 'محمد رائد الحسن',
      date: '2026/02/20',
      time: '08:00 صباحاً',
      price: 25.0,
      status: OrderStatus.cancelled,
    ),
    ServiceOrder(
      id: '#1037',
      serviceName: 'العلاج الطبيعي',
      nurseName: 'يوسف أحمد البدر',
      date: '2026/02/18',
      time: '04:00 مساءً',
      price: 60.0,
      status: OrderStatus.pending,
    ),
  ];

  List<ServiceOrder> get _filtered {
    if (_selectedFilter == null) return _mockOrders;
    return _mockOrders.where((o) => o.status == _selectedFilter).toList();
  }

  final _filters = [
    null, // All
    OrderStatus.pending,
    OrderStatus.accepted,
    OrderStatus.inProgress,
    OrderStatus.completed,
    OrderStatus.cancelled,
  ];

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ── Filter tabs ──────────────────────────────────
          _buildFilterTabs(),

          // ── Orders list ──────────────────────────────────
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: _filtered.isEmpty
                  ? _buildEmptyState()
                  : _buildOrdersList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── AppBar ───────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      title: Text(
        'طلباتي',
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Filter Tabs ──────────────────────────────────────────
  Widget _buildFilterTabs() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true, // RTL: start from right
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: _filters.map((f) {
            final isActive = _selectedFilter == f;
            final label = f == null ? 'الكل' : f.label;
            final color = f == null ? AppColors.primary : f.color;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedFilter = f);
                _animController
                  ..reset()
                  ..forward();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive ? color : AppColors.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isActive ? color : const Color(0xFF1E2E4A),
                    width: 1,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isActive) ...[
                      Icon(Icons.check_rounded, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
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

  // ── Orders List ──────────────────────────────────────────
  Widget _buildOrdersList() {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, i) => _buildOrderCard(_filtered[i]),
    );
  }

  Widget _buildOrderCard(ServiceOrder order) {
    final status = order.status;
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
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Card Header ─────────────────────────────────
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
                    color: status.color.withValues(alpha: 0.15),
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

                // Order ID + service name
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        order.serviceName,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: GoogleFonts.cairo(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'طلب ${order.id}',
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

          // ── Card Body ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              children: [
                // Nurse
                _infoRow(
                  icon: Icons.person_rounded,
                  label: order.nurseName,
                  sublabel: 'اسم الممرض',
                ),
                const SizedBox(height: 10),

                // Date & Time
                Row(
                  children: [
                    Expanded(
                      child: _infoRow(
                        icon: Icons.access_time_rounded,
                        label: order.time,
                        sublabel: 'الوقت',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _infoRow(
                        icon: Icons.calendar_today_rounded,
                        label: order.date,
                        sublabel: 'التاريخ',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(color: Color(0xFF1E2E4A), height: 1),
                const SizedBox(height: 14),

                // Price + Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Action buttons
                    if (status == OrderStatus.completed)
                      _actionButton(
                        label: 'إعادة الطلب',
                        icon: Icons.refresh_rounded,
                        color: AppColors.primary,
                        onTap: () {},
                      )
                    else if (status == OrderStatus.pending ||
                        status == OrderStatus.accepted)
                      _actionButton(
                        label: 'إلغاء',
                        icon: Icons.close_rounded,
                        color: AppColors.error,
                        onTap: () {},
                      )
                    else
                      const SizedBox(),

                    // Price
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'المبلغ',
                          style: GoogleFonts.cairo(
                            color: AppColors.textHint,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          '${order.price.toStringAsFixed(0)} د.أ',
                          style: GoogleFonts.cairo(
                            color: AppColors.textPrimary,
                            fontSize: 18,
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
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String sublabel,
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
                style: GoogleFonts.cairo(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                sublabel,
                style: GoogleFonts.cairo(
                  color: AppColors.textHint,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 16),
        ),
      ],
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 5),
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

  // ── Empty State ──────────────────────────────────────────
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
              Icons.inbox_rounded,
              color: AppColors.textHint,
              size: 40,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'لا توجد طلبات بعد',
            style: GoogleFonts.cairo(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _selectedFilter == null
                ? 'لم تقم بأي طلبات حتى الآن.'
                : 'لا توجد طلبات بحالة "${_selectedFilter!.label}".',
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
