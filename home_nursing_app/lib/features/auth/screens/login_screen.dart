import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';
import 'package:home_nursing_app/core/constants/app_strings.dart';
import 'package:home_nursing_app/core/widgets/auth_text_field.dart';
import 'package:home_nursing_app/core/widgets/primary_button.dart';
import 'package:home_nursing_app/features/auth/screens/register_screen.dart';
import 'package:home_nursing_app/features/home/screens/patient_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(); // email OR phone
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // Detect whether the user is typing an email or phone
  bool get _isEmail => _identifierController.text.contains('@');

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();

    // Rebuild icon when input changes
    _identifierController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _animController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    // TODO: call AuthService.login() with email or phone
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PatientHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 50),
                    _buildHeader(),
                    const SizedBox(height: 48),
                    _buildFormCard(),
                    const SizedBox(height: 32),
                    _buildSignUpRow(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.medical_services_rounded,
            color: Colors.white,
            size: 32,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          AppStrings.loginTitle,
          style: GoogleFonts.cairo(
            color: AppColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.loginSubtitle,
          style: GoogleFonts.cairo(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // ── Email OR Phone toggle hint ─────────────────────
            _buildIdentifierHintRow(),
            const SizedBox(height: 12),

            // ── Smart identifier field ─────────────────────────
            AuthTextField(
              label: AppStrings.emailOrPhoneLabel,
              hint: AppStrings.emailOrPhoneHint,
              controller: _identifierController,
              prefixIcon: _isEmail ? Icons.email_rounded : Icons.phone_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return AppStrings.fieldRequired;
                }
                if (v.contains('@') && !v.contains('.')) {
                  return AppStrings.invalidEmail;
                }
                if (!v.contains('@') && v.trim().length < 7) {
                  return AppStrings.invalidPhone;
                }
                return null;
              },
            ),
            const SizedBox(height: 18),

            // ── Password ───────────────────────────────────────
            AuthTextField(
              label: AppStrings.passwordLabel,
              hint: '••••••••',
              controller: _passwordController,
              prefixIcon: Icons.lock_rounded,
              isPassword: true,
              validator: (v) {
                if (v == null || v.isEmpty) return AppStrings.fieldRequired;
                if (v.length < 6) return AppStrings.invalidPassword;
                return null;
              },
            ),
            const SizedBox(height: 14),

            // ── Forgot password ────────────────────────────────
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () {},
                child: Text(
                  AppStrings.forgotPassword,
                  style: GoogleFonts.cairo(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ── Login button ───────────────────────────────────
            PrimaryButton(
              label: AppStrings.loginButton,
              onTap: _submit,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }

  /// Small animated chip row showing which mode is active
  Widget _buildIdentifierHintRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _modeChip(
          label: AppStrings.loginWithPhone,
          icon: Icons.phone_rounded,
          active: !_isEmail,
        ),
        const SizedBox(width: 8),
        _modeChip(
          label: AppStrings.loginWithEmail,
          icon: Icons.email_rounded,
          active: _isEmail,
        ),
      ],
    );
  }

  Widget _modeChip({
    required String label,
    required IconData icon,
    required bool active,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? AppColors.primary.withValues(alpha: 0.15)
            : AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active ? AppColors.primary : const Color(0xFF2A3650),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: active ? AppColors.primary : AppColors.textHint,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: active ? AppColors.primary : AppColors.textHint,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpRow() {
    return Center(
      child: RichText(
        text: TextSpan(
          text: AppStrings.noAccount,
          style: GoogleFonts.cairo(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
          children: [
            WidgetSpan(
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                child: Text(
                  AppStrings.signUp,
                  style: GoogleFonts.cairo(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
