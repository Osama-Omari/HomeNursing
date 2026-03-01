import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_nursing_app/core/constants/app_colors.dart';
import 'package:home_nursing_app/core/constants/app_strings.dart';
import 'package:home_nursing_app/core/widgets/auth_text_field.dart';
import 'package:home_nursing_app/core/widgets/primary_button.dart';

class EditProfileScreen extends StatefulWidget {
  // Pass existing data in so fields are pre-filled
  final String initialName;
  final String initialEmail;
  final String initialPhone;
  final String? initialGovernorate;
  final double? initialLat;
  final double? initialLng;

  const EditProfileScreen({
    super.key,
    required this.initialName,
    required this.initialEmail,
    required this.initialPhone,
    this.initialGovernorate,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  String? _selectedGovernorate;
  Position? _userPosition;
  bool _isLocating = false;
  bool _isSaving = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  static const List<String> _governorates = [
    'عمّان',
    'إربد',
    'الزرقاء',
    'البلقاء',
    'مادبا',
    'الكرك',
    'الطفيلة',
    'معان',
    'العقبة',
    'جرش',
    'عجلون',
    'المفرق',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _selectedGovernorate = widget.initialGovernorate;

    // Pre-fill existing location if available
    if (widget.initialLat != null && widget.initialLng != null) {
      // We don't have a real Position object, fake it via a mock display
      // The actual position will be overridden if the user re-detects
    }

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
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ── GPS Detection ─────────────────────────────────────────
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
    } catch (_) {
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGovernorate == null) {
      _showSnack(AppStrings.governorateRequired);
      return;
    }
    setState(() => _isSaving = true);

    // TODO: call AuthService.updateProfile() with:
    // name: _nameController.text
    // email: _emailController.text
    // phone: _phoneController.text
    // governorate: _selectedGovernorate
    // lat: _userPosition?.latitude ?? widget.initialLat
    // lng: _userPosition?.longitude ?? widget.initialLng

    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isSaving = false);

    if (!mounted) return;
    _showSavedSuccessDialog();
  }

  void _showSavedSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.accent,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'تم الحفظ بنجاح ✓',
              style: GoogleFonts.cairo(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'تم تحديث معلوماتك الشخصية.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                color: AppColors.textSecondary,
                fontSize: 13,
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
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
            ),
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to profile
            },
            child: Text(
              'حسناً',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.w700,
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
                  const SizedBox(height: 24),

                  // ── Avatar Edit ──────────────────────────
                  _buildAvatarEditor(),
                  const SizedBox(height: 32),

                  // ── Personal Info Header ─────────────────
                  _sectionLabel('المعلومات الشخصية'),
                  const SizedBox(height: 14),

                  _buildCard(
                    children: [
                      // Full name
                      AuthTextField(
                        label: AppStrings.fullNameLabel,
                        hint: 'محمد أحمد',
                        controller: _nameController,
                        prefixIcon: Icons.person_rounded,
                        validator: (v) => (v == null || v.isEmpty)
                            ? AppStrings.fieldRequired
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Email
                      AuthTextField(
                        label: AppStrings.emailLabel,
                        hint: 'example@mail.com',
                        controller: _emailController,
                        prefixIcon: Icons.email_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return AppStrings.fieldRequired;
                          }
                          if (!v.contains('@')) return AppStrings.invalidEmail;
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Phone
                      AuthTextField(
                        label: AppStrings.phoneLabel,
                        hint: '07XXXXXXXX',
                        controller: _phoneController,
                        prefixIcon: Icons.phone_rounded,
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return AppStrings.fieldRequired;
                          }
                          if (v.length < 7) return AppStrings.invalidPhone;
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Location Header ──────────────────────
                  _sectionLabel('الموقع والمحافظة'),
                  const SizedBox(height: 14),

                  _buildCard(
                    children: [
                      // Governorate dropdown
                      _buildGovernorateDropdown(),
                      const SizedBox(height: 16),

                      // Divider
                      const Divider(color: Color(0xFF1E2E4A), height: 1),
                      const SizedBox(height: 16),

                      // GPS location point
                      _buildLocationPicker(),

                      // Show current saved location if no new one picked
                      if (_userPosition == null &&
                          widget.initialLat != null) ...[
                        const SizedBox(height: 10),
                        _buildSavedLocationBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 32),

                  // ── Save Button ──────────────────────────
                  PrimaryButton(
                    label: 'حفظ التغييرات',
                    onTap: _save,
                    isLoading: _isSaving,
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
        'تعديل الملف الشخصي',
        style: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Avatar Editor ────────────────────────────────────────
  Widget _buildAvatarEditor() {
    return Center(
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 52,
            ),
          ),
          GestureDetector(
            onTap: () {}, // TODO: image picker
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2.5),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section Label ────────────────────────────────────────
  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.cairo(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // ── Card Wrapper ─────────────────────────────────────────
  Widget _buildCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF1E2E4A), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: children,
      ),
    );
  }

  // ── Governorate Dropdown ─────────────────────────────────
  Widget _buildGovernorateDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A3650), width: 1.5),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedGovernorate,
        isExpanded: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          border: InputBorder.none,
          prefixIcon: const Icon(
            Icons.location_city_rounded,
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
              (g) => DropdownMenuItem(
                value: g,
                child: Text(
                  g,
                  style: GoogleFonts.cairo(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: (v) => setState(() => _selectedGovernorate = v),
      ),
    );
  }

  // ── GPS Location Picker ───────────────────────────────────
  Widget _buildLocationPicker() {
    final bool located = _userPosition != null;
    return GestureDetector(
      onTap: _isLocating ? null : _detectLocation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left: action button or spinner
            _isLocating
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2.5,
                    ),
                  )
                : AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: located
                          ? AppColors.accent.withValues(alpha: 0.14)
                          : AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      located
                          ? Icons.location_on_rounded
                          : Icons.my_location_rounded,
                      color: located ? AppColors.accent : AppColors.primary,
                      size: 22,
                    ),
                  ),

            // Right: labels
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppStrings.locationLabel,
                  style: GoogleFonts.cairo(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                if (located)
                  Text(
                    '${_userPosition!.latitude.toStringAsFixed(6)},  '
                    '${_userPosition!.longitude.toStringAsFixed(6)}',
                    style: GoogleFonts.cairo(
                      color: AppColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Text(
                    AppStrings.detectLocation,
                    style: GoogleFonts.cairo(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Saved Location Badge (previous location) ─────────────
  Widget _buildSavedLocationBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'الموقع المحفوظ مسبقاً',
                  style: GoogleFonts.cairo(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  '${widget.initialLat!.toStringAsFixed(6)},  '
                  '${widget.initialLng!.toStringAsFixed(6)}',
                  style: GoogleFonts.cairo(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
