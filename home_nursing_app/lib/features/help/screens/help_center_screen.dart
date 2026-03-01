import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';

// ── Data Models ───────────────────────────────────────────────
class _Faq {
  final String question;
  final String answer;
  bool isExpanded = false;

  _Faq({required this.question, required this.answer});
}

class _FaqCategory {
  final String title;
  final IconData icon;
  final List<_Faq> faqs;

  const _FaqCategory({
    required this.title,
    required this.icon,
    required this.faqs,
  });
}

// ── Help Center Screen ────────────────────────────────────────
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<_FaqCategory> _categories = [
    _FaqCategory(
      title: 'الحجز والمواعيد',
      icon: Icons.calendar_today_rounded,
      faqs: [
        _Faq(
          question: 'كيف أحجز موعد مع ممرض؟',
          answer:
              'من الصفحة الرئيسية، اختر الخدمة التي تريدها ثم اضغط على "احجز الآن". '
              'ستظهر لك قائمة بالممرضين المتاحين في منطقتك، اختر الممرض المناسب وحدد الوقت.',
        ),
        _Faq(
          question: 'هل يمكنني إلغاء موعد محجوز؟',
          answer:
              'نعم، يمكنك إلغاء الموعد قبل 24 ساعة من الموعد المحدد دون أي رسوم. '
              'في حال الإلغاء بعد ذلك قد تُطبَّق رسوم إلغاء بنسبة 20% من قيمة الخدمة.',
        ),
        _Faq(
          question: 'كيف أعرف أن الحجز تم بنجاح؟',
          answer:
              'ستصلك رسالة تأكيد عبر التطبيق والبريد الإلكتروني فور اكتمال الحجز. '
              'يمكنك أيضاً متابعة حجوزاتك من قسم "مواعيدي" في التطبيق.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'الدفع والفواتير',
      icon: Icons.payments_rounded,
      faqs: [
        _Faq(
          question: 'ما هي طرق الدفع المتاحة؟',
          answer:
              'نقبل الدفع عبر بطاقات الائتمان والخصم (Visa, Mastercard)، '
              'كما نقبل المحافظ الإلكترونية مثل CliQ والدفع الإلكتروني عبر البنوك الأردنية.',
        ),
        _Faq(
          question: 'متى يتم خصم المبلغ من حسابي؟',
          answer:
              'يتم خصم المبلغ بعد اكتمال الخدمة والتأكيد من كلا الطرفين. '
              'في بعض الخدمات قد يُطلب دفعة مقدمة لتأكيد الحجز.',
        ),
        _Faq(
          question: 'هل يمكنني استرداد المبلغ؟',
          answer:
              'نعم، في حال إلغاء الخدمة قبل 24 ساعة يتم استرداد المبلغ كاملاً '
              'خلال 3-5 أيام عمل إلى نفس وسيلة الدفع.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'الممرضون والخدمات',
      icon: Icons.medical_services_rounded,
      faqs: [
        _Faq(
          question: 'كيف يتم التحقق من الممرضين؟',
          answer:
              'جميع الممرضين على منصتنا حاصلون على شهادات معتمدة ومسجلون في '
              'نقابة الممرضين الأردنيين. نتحقق من سجلاتهم وتاريخهم المهني قبل قبولهم.',
        ),
        _Faq(
          question: 'ماذا لو لم أكن راضياً عن الخدمة؟',
          answer:
              'نرحب بملاحظاتك! يمكنك تقييم الخدمة وترك تعليق بعد انتهاء الزيارة. '
              'في حال وجود مشكلة جدية، تواصل مع فريق الدعم وسنتدخل لحلها فوراً.',
        ),
        _Faq(
          question: 'هل تتوفر الخدمات على مدار الساعة؟',
          answer:
              'نعم! نوفر بعض الخدمات الطارئة على مدار 24 ساعة. '
              'الخدمات العادية متاحة من الساعة 7 صباحاً حتى 11 مساءً.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'الحساب والخصوصية',
      icon: Icons.security_rounded,
      faqs: [
        _Faq(
          question: 'كيف أغير كلمة المرور؟',
          answer:
              'اذهب إلى "حسابي" ثم "إعدادات الحساب" ثم اضغط على "تغيير كلمة المرور". '
              'ستحتاج إلى إدخال كلمة المرور القديمة ثم الجديدة.',
        ),
        _Faq(
          question: 'كيف يتم التعامل مع بياناتي الشخصية؟',
          answer:
              'نلتزم بأعلى معايير حماية البيانات. معلوماتك الشخصية مشفّرة ولن '
              'نشاركها مع أطراف ثالثة بدون موافقتك. راجع سياسة الخصوصية للتفاصيل.',
        ),
      ],
    ),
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

  // Filter FAQs by search query
  List<_FaqCategory> get _filtered {
    if (_searchQuery.trim().isEmpty) return _categories;
    final q = _searchQuery.toLowerCase();
    return _categories
        .map(
          (cat) => _FaqCategory(
            title: cat.title,
            icon: cat.icon,
            faqs: cat.faqs
                .where(
                  (f) =>
                      f.question.toLowerCase().contains(q) ||
                      f.answer.toLowerCase().contains(q),
                )
                .toList(),
          ),
        )
        .where((cat) => cat.faqs.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 16),

            // ── Hero header ─────────────────────────────────
            _buildHeroHeader(),
            const SizedBox(height: 24),

            // ── Search bar ──────────────────────────────────
            _buildSearchBar(),
            const SizedBox(height: 28),

            // ── Contact options ─────────────────────────────
            _buildSectionTitle('تواصل مع الدعم'),
            const SizedBox(height: 14),
            _buildContactOptions(),
            const SizedBox(height: 28),

            // ── FAQ ─────────────────────────────────────────
            _buildSectionTitle('الأسئلة الشائعة'),
            const SizedBox(height: 14),

            if (_filtered.isEmpty)
              _buildNoResults()
            else
              ..._filtered.map(_buildFaqCategory),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────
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
        'مركز المساعدة',
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Hero Header ───────────────────────────────────────────
  Widget _buildHeroHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'كيف يمكننا مساعدتك؟',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'فريق الدعم متاح على مدار الساعة.',
                style: GoogleFonts.cairo(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Search Bar ────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
      ),
      child: TextField(
        controller: _searchController,
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
        style: GoogleFonts.cairo(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'ابحث عن سؤالك...',
          hintStyle: GoogleFonts.cairo(color: AppColors.textHint, fontSize: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textHint,
          ),
          suffixIcon: _searchQuery.isNotEmpty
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
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // ── Section Title ─────────────────────────────────────────
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      textAlign: TextAlign.right,
      style: GoogleFonts.cairo(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // ── Contact Options ───────────────────────────────────────
  Widget _buildContactOptions() {
    final options = [
      _ContactOption(
        icon: Icons.chat_bubble_rounded,
        label: 'محادثة مباشرة',
        sublabel: 'متاح الآن',
        color: AppColors.accent,
        onTap: () {},
      ),
      _ContactOption(
        icon: Icons.phone_rounded,
        label: 'اتصل بنا',
        sublabel: '110',
        color: const Color(0xFF10B981),
        onTap: () {},
      ),
      _ContactOption(
        icon: Icons.email_rounded,
        label: 'البريد الإلكتروني',
        sublabel: 'support@homenursing.jo',
        color: AppColors.primary,
        onTap: () {},
      ),
      _ContactOption(
        icon: Icons.forum_rounded,
        label: 'واتساب',
        sublabel: '+962 XX XXX XXXX',
        color: const Color(0xFF25D366),
        onTap: () {},
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: options.map((opt) => _buildContactCard(opt)).toList(),
    );
  }

  Widget _buildContactCard(_ContactOption opt) {
    return GestureDetector(
      onTap: opt.onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: opt.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(opt.icon, color: opt.color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              opt.label,
              style: GoogleFonts.cairo(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              opt.sublabel,
              style: GoogleFonts.cairo(color: opt.color, fontSize: 10),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ── FAQ Category ──────────────────────────────────────────
  Widget _buildFaqCategory(_FaqCategory cat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
      ),
      child: Column(
        children: [
          // Category header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  cat.title,
                  style: GoogleFonts.cairo(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(cat.icon, color: AppColors.primary, size: 18),
                ),
              ],
            ),
          ),

          // FAQ items
          ...cat.faqs.asMap().entries.map((entry) {
            final i = entry.key;
            final faq = entry.value;
            final isLast = i == cat.faqs.length - 1;
            return _buildFaqItem(faq, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildFaqItem(_Faq faq, bool isLast) {
    return GestureDetector(
      onTap: () => setState(() => faq.isExpanded = !faq.isExpanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: faq.isExpanded
              ? AppColors.primary.withValues(alpha: 0.05)
              : Colors.transparent,
          border: Border(
            top: const BorderSide(color: Color(0xFF1E2E4A), width: 0.8),
            bottom: isLast ? BorderSide.none : BorderSide.none,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Question row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AnimatedRotation(
                    turns: faq.isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: faq.isExpanded
                          ? AppColors.primary
                          : AppColors.textHint,
                      size: 22,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      faq.question,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.cairo(
                        color: faq.isExpanded
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              // Answer (animated expand)
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      faq.answer,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.cairo(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.7,
                      ),
                    ),
                  ),
                ),
                crossFadeState: faq.isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── No Results ────────────────────────────────────────────
  Widget _buildNoResults() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: AppColors.textHint,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            'لا توجد نتائج لـ "$_searchQuery"',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactOption {
  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;
  final VoidCallback onTap;

  const _ContactOption({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.onTap,
  });
}
