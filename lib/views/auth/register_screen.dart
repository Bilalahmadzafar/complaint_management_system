import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // ── Controllers ───────────────────────────────────────────────
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  // Resident only
  final _houseNumberController = TextEditingController();
  final _streetNumberController = TextEditingController();
  final _orgCodeController = TextEditingController();

  // Admin only
  final _organizationNameController = TextEditingController();

  bool _obscurePassword = true;
  bool _isResident = true; // true = Resident, false = Admin

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _houseNumberController.dispose();
    _streetNumberController.dispose();
    _orgCodeController.dispose();
    _organizationNameController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {

    final authViewModel =
    Provider.of<AuthViewModel>(context, listen: false);

    bool success = false;

    if (_isResident) {
      success = await authViewModel.registerResident(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameController.text.trim(),
        organizationCode: _orgCodeController.text.trim(),
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        houseNumber: _houseNumberController.text.trim().isEmpty
            ? null
            : _houseNumberController.text.trim(),
        streetNumber: _streetNumberController.text.trim().isEmpty
            ? null
            : _streetNumberController.text.trim(),
      );
    } else {
      success = await authViewModel.registerAdmin(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameController.text.trim(),
        organizationName: _organizationNameController.text.trim(),
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
      );
    }

    if (!mounted) return;

    if (success) {
      final user = authViewModel.currentUser!;

      // Show org code to admin before navigating
      if (!_isResident) {
        await _showOrgCodeDialog(user.organizationCode);
      }

      if (!mounted) return;

      switch (user.role.toShortString()) {
        case 'superAdmin':
        case 'admin':
          Navigator.pushReplacementNamed(
              context, '/admin-dashboard');
          break;
        case 'manager':
        case 'agent':
          Navigator.pushReplacementNamed(
              context, '/agent-dashboard');
          break;
        default:
          Navigator.pushReplacementNamed(
              context, '/customer-dashboard');
      }
    }
  }

  // ── Show Org Code Dialog ──────────────────────────────────────
  Future<void> _showOrgCodeDialog(String orgCode) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.celebration_rounded,
                color: AppColors.primary),
            SizedBox(width: 8),
            Text('Organization Created!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Your organization has been created successfully. Share this code with your residents so they can join:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                orgCode,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '⚠️ Save this code! Share it via WhatsApp or notice board.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it, Let\'s Go!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Create Account',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Role Selector ─────────────────────────────
              Text('I am a...', style: AppTheme.headingSmall),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildRoleCard(
                      isSelected: _isResident,
                      icon: Icons.home_rounded,
                      title: 'Resident',
                      subtitle: 'Submit & track complaints',
                      onTap: () =>
                          setState(() => _isResident = true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildRoleCard(
                      isSelected: !_isResident,
                      icon: Icons.admin_panel_settings_rounded,
                      title: 'Administrator',
                      subtitle: 'Manage complaints & team',
                      onTap: () =>
                          setState(() => _isResident = false),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Form ──────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full Name
                    TextFormField(
                      controller: _fullNameController,
                      validator: Validators.validateFullName,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'Enter your full name',
                        prefixIcon:
                        Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        hintText: 'Enter your email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Password
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      validator: Validators.validatePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'Min 8 chars, 1 uppercase, 1 number',
                        prefixIcon: const Icon(
                            Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() =>
                          _obscurePassword = !_obscurePassword),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Resident Fields ───────────────────────
                    if (_isResident) ...[
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: Validators.validatePhone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          hintText: 'Optional',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _houseNumberController,
                              decoration: const InputDecoration(
                                labelText: 'House No.',
                                hintText: 'e.g. 42',
                                prefixIcon: Icon(
                                    Icons.house_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _streetNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Street No.',
                                hintText: 'e.g. 7',
                                prefixIcon: Icon(
                                    Icons.streetview_outlined),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Org Code
                      TextFormField(
                        controller: _orgCodeController,
                        textCapitalization:
                        TextCapitalization.characters,
                        validator: (value) =>
                            Validators.validateRequired(
                                value, 'Organization code'),
                        decoration: const InputDecoration(
                          labelText: 'Organization Code',
                          hintText: 'e.g. GVS-2847',
                          prefixIcon:
                          Icon(Icons.vpn_key_outlined),
                          helperText:
                          'Get this code from your society admin',
                        ),
                      ),
                    ],

                    // ── Admin Fields ──────────────────────────
                    if (!_isResident) ...[
                      TextFormField(
                        controller: _organizationNameController,
                        textCapitalization: TextCapitalization.words,
                        validator: (value) =>
                            Validators.validateRequired(
                                value, 'Organization name'),
                        decoration: const InputDecoration(
                          labelText: 'Organization / Society Name',
                          hintText: 'e.g. Green Valley Society',
                          prefixIcon:
                          Icon(Icons.business_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: Validators.validatePhone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          hintText: 'Optional',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                    ],

                    const SizedBox(height: 28),

                    // ── Error Message ─────────────────────────
                    Consumer<AuthViewModel>(
                      builder: (context, auth, _) {
                        if (auth.errorMessage != null) {
                          return Container(
                            width: double.infinity,
                            margin:
                            const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                              Colors.red.withOpacity(0.1),
                              borderRadius:
                              BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    auth.errorMessage!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),

                    // ── Register Button ───────────────────────
                    Consumer<AuthViewModel>(
                      builder: (context, auth, _) {
                        return SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: auth.isLoading
                                ? null
                                : _handleRegister,
                            child: auth.isLoading
                                ? const SizedBox(
                              width: 24,
                              height: 24,
                              child:
                              CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
                              _isResident
                                  ? 'Join Society'
                                  : 'Create Organization',
                              style: const TextStyle(
                                  fontSize: 16),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // Login Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: AppTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Sign In',
                            style: TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Role Card Widget ──────────────────────────────────────────
  Widget _buildRoleCard({
    required bool isSelected,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 36,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color:
                isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isSelected
                    ? Colors.white70
                    : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}