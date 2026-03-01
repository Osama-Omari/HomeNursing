import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';
import 'package:home_nursing_app/core/widgets/primary_button.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // ── Password Strength ─────────────────────────────────────
  int get _strength {
    final p = _newPassController.text;
    if (p.isEmpty) return 0;
    int score = 0;
    if (p.length >= 8) score++;
    if (p.contains(RegExp(r'[A-Z]'))) score++;
    if (p.contains(RegExp(r'[0-9]'))) score++;
    if (p.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) score++;
    return score;
  }

  String get _strengthLabel {
    switch (_strength) {
      case 0:
      case 1:
        return 'ضعيفة';
      case 2:
        return 'متوسطة';
      case 3:
        return 'جيدة';
      case 4:
        return 'قوية جداً';
      default:
        return '';
    }
  }

  Color get _strengthColor {
    switch (_strength) {
      case 0:
      case 1:
        return AppColors.error;
      case 2:
        return AppColors.warning;
      case 3:
        return const Color(0xFF10B981);
      case 4:
        return AppColors.accent;
      default:
        return AppColors.textHint;
    }
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
    _newPassController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _animController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // TODO: call AuthService.changePassword(
    //   current: _currentPassController.text,
    //   newPass: _newPassController.text,
    // )
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);

    if (!mounted) return;
    _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated checkmark container
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_open_rounded,
                  color: AppColors.accent,
                  size: 38,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'تم تغيير كلمة المرور ✓',
              style: GoogleFonts.cairo(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'يمكنك الآن تسجيل الدخول\nبكلمة المرور الجديدة.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // back to profile
            },
            child: Text(
              'حسناً',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ],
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
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(height: 28),

                  // ── Lock icon hero ───────────────────────
                  _buildHero(),
                  const SizedBox(height: 32),

                  // ── Current password ─────────────────────
                  _buildSectionLabel('كلمة المرور الحالية'),
                  const SizedBox(height: 12),
                  _buildPasswordField(
                    id: 'current',
                    controller: _currentPassController,
                    label: 'كلمة المرور الحالية',
                    hint: '••••••••',
                    show: _showCurrent,
                    onToggle: () =>
                        setState(() => _showCurrent = !_showCurrent),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'يرجى إدخال كلمة المرور الحالية';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // ── New password ─────────────────────────
                  _buildSectionLabel('كلمة المرور الجديدة'),
                  const SizedBox(height: 12),
                  _buildPasswordField(
                    id: 'new',
                    controller: _newPassController,
                    label: 'كلمة المرور الجديدة',
                    hint: '••••••••',
                    show: _showNew,
                    onToggle: () => setState(() => _showNew = !_showNew),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'يرجى إدخال كلمة المرور الجديدة';
                      }
                      if (v.length < 8) {
                        return 'يجب أن تكون 8 أحرف على الأقل';
                      }
                      if (v == _currentPassController.text) {
                        return 'يجب أن تختلف عن كلمة المرور الحالية';
                      }
                      return null;
                    },
                  ),

                  // ── Strength bar ─────────────────────────
                  if (_newPassController.text.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildStrengthBar(),
                  ],
                  const SizedBox(height: 16),

                  // ── Password rules ───────────────────────
                  _buildPasswordRules(),
                  const SizedBox(height: 24),

                  // ── Confirm password ─────────────────────
                  _buildSectionLabel('تأكيد كلمة المرور الجديدة'),
                  const SizedBox(height: 12),
                  _buildPasswordField(
                    id: 'confirm',
                    controller: _confirmPassController,
                    label: 'تأكيد كلمة المرور',
                    hint: '••••••••',
                    show: _showConfirm,
                    onToggle: () =>
                        setState(() => _showConfirm = !_showConfirm),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'يرجى تأكيد كلمة المرور';
                      }
                      if (v != _newPassController.text) {
                        return 'كلمتا المرور غير متطابقتين';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 36),

                  // ── Submit button ────────────────────────
                  PrimaryButton(
                    label: 'تغيير كلمة المرور',
                    onTap: _submit,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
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
        'تغيير كلمة المرور',
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Hero ──────────────────────────────────────────────
  Widget _buildHero() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(Icons.lock_rounded, color: Colors.white, size: 44),
      ),
    );
  }

  // ── Section label ─────────────────────────────────────
  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.cairo(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // ── Password field ────────────────────────────────────
  Widget _buildPasswordField({
    required String id,
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool show,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      key: ValueKey(id),
      controller: controller,
      obscureText: !show,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      style: GoogleFonts.cairo(
        color: AppColors.textPrimary,
        fontSize: 15,
        letterSpacing: show ? 0 : 2,
      ),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(
          color: AppColors.textHint,
          letterSpacing: 2,
          fontSize: 14,
        ),
        labelText: label,
        labelStyle: GoogleFonts.cairo(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
        floatingLabelStyle: GoogleFonts.cairo(
          color: AppColors.primary,
          fontSize: 13,
        ),
        prefixIcon: GestureDetector(
          onTap: onToggle,
          child: Icon(
            show ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
        suffixIcon: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Icon(
            Icons.lock_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
        filled: true,
        fillColor: AppColors.surface,
        errorStyle: GoogleFonts.cairo(fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF1E2E4A), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF1E2E4A), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
    );
  }

  // ── Strength Bar ──────────────────────────────────────
  Widget _buildStrengthBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: GoogleFonts.cairo(
                color: _strengthColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              child: Text(_strengthLabel),
            ),
            Text(
              'قوة كلمة المرور',
              style: GoogleFonts.cairo(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(4, (i) {
            final filled = i < _strength;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
                height: 5,
                decoration: BoxDecoration(
                  color: filled ? _strengthColor : const Color(0xFF1E2E4A),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ── Password Rules ───────────────────────────────────
  Widget _buildPasswordRules() {
    final p = _newPassController.text;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'متطلبات كلمة المرور',
            style: GoogleFonts.cairo(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _buildRule('8 أحرف على الأقل', p.length >= 8),
          _buildRule(
            'حرف كبير واحد على الأقل (A-Z)',
            p.contains(RegExp(r'[A-Z]')),
          ),
          _buildRule('رقم واحد على الأقل (0-9)', p.contains(RegExp(r'[0-9]'))),
          _buildRule(
            'رمز خاص (!@#\$%...)',
            p.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]')),
          ),
        ],
      ),
    );
  }

  Widget _buildRule(String text, bool met) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            text,
            style: GoogleFonts.cairo(
              color: met ? AppColors.textPrimary : AppColors.textHint,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: met
                  ? AppColors.accent.withValues(alpha: 0.15)
                  : const Color(0xFF1E2E4A),
              shape: BoxShape.circle,
            ),
            child: Icon(
              met ? Icons.check_rounded : Icons.close_rounded,
              size: 12,
              color: met ? AppColors.accent : AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}
