import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';
import 'package:home_nursing_app/core/constants/app_strings.dart';
import 'package:home_nursing_app/core/widgets/auth_text_field.dart';
import 'package:home_nursing_app/core/widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _isLocating = false;
  int _selectedRole = 0; // 0 = Patient, 1 = Nurse
  String? _selectedCountry;
  Position? _userPosition;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // \u2500\u2500 Jordanian Governorates \u2500\u2500
  static const List<String> _governorates = [
    '\u0639\u0645\u0651\u0627\u0646',
    '\u0625\u0631\u0628\u062f',
    '\u0627\u0644\u0632\u0631\u0642\u0627\u0621',
    '\u0627\u0644\u0628\u0644\u0642\u0627\u0621',
    '\u0645\u0627\u062f\u0628\u0627',
    '\u0627\u0644\u0643\u0631\u0643',
    '\u0627\u0644\u0637\u0641\u064a\u0644\u0629',
    '\u0645\u0639\u0627\u0646',
    '\u0627\u0644\u0639\u0642\u0628\u0629',
    '\u062c\u0631\u0634',
    '\u0639\u062c\u0644\u0648\u0646',
    '\u0627\u0644\u0645\u0641\u0631\u0642',
  ];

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
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── GPS Location Detection ────────────────────────────────
  Future<void> _detectLocation() async {
    setState(() => _isLocating = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack(AppStrings.locationError);
      setState(() => _isLocating = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      _showSnack(AppStrings.locationPermissionDenied);
      setState(() => _isLocating = false);
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        _userPosition = position;
        _isLocating = false;
      });
    } catch (e) {
      _showSnack(AppStrings.locationError);
      setState(() => _isLocating = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.cairo()),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCountry == null) {
      _showSnack(AppStrings.governorateRequired);
      return;
    }
    if (_userPosition == null) {
      _showSnack(AppStrings.locationRequired);
      return;
    }
    setState(() => _isLoading = true);
    // TODO: call AuthService.register() passing:
    // _userPosition!.latitude, _userPosition!.longitude, _selectedCountry
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);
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
                    const SizedBox(height: 24),
                    _buildBackButton(),
                    const SizedBox(height: 28),
                    _buildHeader(),
                    const SizedBox(height: 36),
                    _buildFormCard(),
                    const SizedBox(height: 32),
                    _buildSignInRow(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF2A3650), width: 1),
          ),
          child: const Icon(
            Icons.arrow_forward_ios_rounded, // RTL: forward = back
            color: AppColors.textPrimary,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          AppStrings.registerTitle,
          style: GoogleFonts.cairo(
            color: AppColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.registerSubtitle,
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
            // ── Role selector ──────────────────────────
            _buildRoleSelector(),
            const SizedBox(height: 24),

            // ── Full name ──────────────────────────────
            AuthTextField(
              label: AppStrings.fullNameLabel,
              hint: 'محمد أحمد',
              controller: _nameController,
              prefixIcon: Icons.person_rounded,
              validator: (v) =>
                  (v == null || v.isEmpty) ? AppStrings.fieldRequired : null,
            ),
            const SizedBox(height: 18),

            // ── Email ──────────────────────────────────
            AuthTextField(
              label: AppStrings.emailLabel,
              hint: 'example@example.com',
              controller: _emailController,
              prefixIcon: Icons.email_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.isEmpty) return AppStrings.fieldRequired;
                if (!v.contains('@')) return AppStrings.invalidEmail;
                return null;
              },
            ),
            const SizedBox(height: 18),

            // ── Phone ──────────────────────────────────
            AuthTextField(
              label: AppStrings.phoneLabel,
              hint: '01012345678',
              controller: _phoneController,
              prefixIcon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              validator: (v) {
                if (v == null || v.isEmpty) return AppStrings.fieldRequired;
                if (v.length < 8) return AppStrings.invalidPhone;
                return null;
              },
            ),
            const SizedBox(height: 18),

            // ── Country ────────────────────────────────
            _buildCountryDropdown(),
            const SizedBox(height: 18),

            // ── Password ───────────────────────────────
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
            const SizedBox(height: 18),

            // ── Confirm password ───────────────────────
            AuthTextField(
              label: AppStrings.confirmPasswordLabel,
              hint: '••••••••',
              controller: _confirmPasswordController,
              prefixIcon: Icons.lock_outline_rounded,
              isPassword: true,
              validator: (v) {
                if (v == null || v.isEmpty) return AppStrings.fieldRequired;
                if (v != _passwordController.text) {
                  return AppStrings.passwordMismatch;
                }
                return null;
              },
            ),
            const SizedBox(height: 18),

            // ── GPS Location ───────────────────────────
            _buildLocationPicker(),
            const SizedBox(height: 32),

            // ── Submit ─────────────────────────────────
            PrimaryButton(
              label: AppStrings.registerButton,
              onTap: _submit,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }

  // ── Country Dropdown ─────────────────────────────────────
  Widget _buildCountryDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A3650), width: 1.5),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedCountry,
        isExpanded: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 4,
          ),
          border: InputBorder.none,
          prefixIcon: const Icon(
            Icons.flag_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
          labelText: AppStrings.governorateLabel,
          labelStyle: GoogleFonts.cairo(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        dropdownColor: AppColors.card,
        style: GoogleFonts.cairo(color: AppColors.textPrimary, fontSize: 15),
        hint: Text(
          AppStrings.governorateHint,
          style: GoogleFonts.cairo(color: AppColors.textHint, fontSize: 14),
        ),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textSecondary,
        ),
        items: _governorates
            .map(
              (c) => DropdownMenuItem(
                value: c,
                child: Text(
                  c,
                  style: GoogleFonts.cairo(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: (v) => setState(() => _selectedCountry = v),
      ),
    );
  }

  // ── GPS Picker ───────────────────────────────────────────
  Widget _buildLocationPicker() {
    final bool located = _userPosition != null;
    return GestureDetector(
      onTap: _isLocating ? null : _detectLocation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: located
              ? AppColors.accent.withValues(alpha: 0.1)
              : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: located ? AppColors.accent : const Color(0xFF2A3650),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Right: label + coords
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppStrings.locationLabel,
                    style: GoogleFonts.cairo(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  if (located)
                    Text(
                      '${_userPosition!.latitude.toStringAsFixed(5)}, '
                      '${_userPosition!.longitude.toStringAsFixed(5)}',
                      style: GoogleFonts.cairo(
                        color: AppColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else
                    Text(
                      AppStrings.detectLocation,
                      style: GoogleFonts.cairo(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Left: icon
            _isLocating
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2.5,
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: located
                          ? AppColors.accent.withValues(alpha: 0.15)
                          : AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      located
                          ? Icons.location_on_rounded
                          : Icons.my_location_rounded,
                      color: located ? AppColors.accent : AppColors.primary,
                      size: 20,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  // ── Role Selector ────────────────────────────────────────
  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          AppStrings.registerAs,
          style: GoogleFonts.cairo(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _roleChip(
              index: 1,
              label: 'ممرض',
              icon: Icons.medical_services_rounded,
            ),
            const SizedBox(width: 12),
            _roleChip(
              index: 0,
              label: 'مريض',
              icon: Icons.personal_injury_rounded,
            ),
          ],
        ),
      ],
    );
  }

  Widget _roleChip({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final bool selected = _selectedRole == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            color: selected ? null : AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? Colors.transparent : const Color(0xFF2A3650),
              width: 1.5,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : AppColors.textSecondary,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.cairo(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignInRow() {
    return Center(
      child: RichText(
        text: TextSpan(
          text: AppStrings.hasAccount,
          style: GoogleFonts.cairo(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
          children: [
            WidgetSpan(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  AppStrings.signIn,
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
