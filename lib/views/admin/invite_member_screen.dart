import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../services/auth_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/validators.dart';

class InviteMemberScreen extends StatefulWidget {
  const InviteMemberScreen({super.key});

  @override
  State<InviteMemberScreen> createState() =>
      _InviteMemberScreenState();
}

class _InviteMemberScreenState
    extends State<InviteMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _adminPasswordController = TextEditingController();
  final AuthService _authService = AuthService();

  String _selectedRole = 'agent';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureAdminPassword = true;
  String? _errorMessage;
  bool _success = false;

  final List<Map<String, dynamic>> _roles = [
    {
      'value': 'manager',
      'label': 'Manager',
      'description': 'Can manage agents and view all complaints',
      'icon': Icons.manage_accounts_rounded,
      'color': Colors.purple,
    },
    {
      'value': 'agent',
      'label': 'Support Agent',
      'description': 'Can handle and resolve complaints',
      'icon': Icons.support_agent_rounded,
      'color': Colors.blue,
    },
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _adminPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleInvite() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final auth =
    Provider.of<AuthViewModel>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _success = false;
    });

    // Pause auth listener during invite
    auth.setInviting(true);

    try {
      await _authService.inviteTeamMember(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _nameController.text.trim(),
        organizationId: user.organizationId,
        organizationCode: user.organizationCode,
        role: _selectedRole,
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        adminEmail: user.email,
        adminPassword: _adminPasswordController.text,
      );

      // Resume auth listener BEFORE setState
      auth.setInviting(false);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _success = true;
      });

      // Wait 1 second then pop
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      // Always resume auth listener
      auth.setInviting(false);

      if (!mounted) return;

      setState(() {
        _errorMessage =
            e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Invite Team Member'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: _success
            ? _buildSuccessView()
            : SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                // ── Role Selector ─────────────────
                Text('Select Role',
                    style: AppTheme.headingSmall),
                const SizedBox(height: 12),
                ..._roles.map((role) {
                  final isSelected =
                      _selectedRole == role['value'];
                  return GestureDetector(
                    onTap: () => setState(() =>
                    _selectedRole = role['value']),
                    child: AnimatedContainer(
                      duration: const Duration(
                          milliseconds: 200),
                      margin: const EdgeInsets.only(
                          bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (role['color'] as Color)
                            .withOpacity(0.1)
                            : Colors.white,
                        borderRadius:
                        BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? role['color'] as Color
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding:
                            const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color:
                              (role['color'] as Color)
                                  .withOpacity(0.1),
                              borderRadius:
                              BorderRadius.circular(
                                  10),
                            ),
                            child: Icon(
                              role['icon'] as IconData,
                              color:
                              role['color'] as Color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                              children: [
                                Text(
                                  role['label'] as String,
                                  style: TextStyle(
                                    fontWeight:
                                    FontWeight.bold,
                                    color: isSelected
                                        ? role['color']
                                    as Color
                                        : AppColors
                                        .textPrimary,
                                  ),
                                ),
                                Text(
                                  role['description']
                                  as String,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors
                                        .textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                                Icons.check_circle_rounded,
                                color:
                                role['color'] as Color),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 24),

                // ── Member Details ─────────────────
                Text('Member Details',
                    style: AppTheme.headingSmall),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _nameController,
                  validator: Validators.validateFullName,
                  textCapitalization:
                  TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon:
                    Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailController,
                  keyboardType:
                  TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon:
                    Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  validator: Validators.validatePassword,
                  decoration: InputDecoration(
                    labelText: 'Temporary Password',
                    prefixIcon: const Icon(
                        Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_outlined
                          : Icons
                          .visibility_off_outlined),
                      onPressed: () => setState(() =>
                      _obscurePassword =
                      !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number (Optional)',
                    prefixIcon:
                    Icon(Icons.phone_outlined),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Admin Confirmation ─────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color:
                    Colors.amber.withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.amber
                            .withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Colors.amber),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Enter your admin password to confirm this action',
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.amber),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _adminPasswordController,
                  obscureText: _obscureAdminPassword,
                  validator: (value) =>
                      Validators.validateRequired(
                          value, 'Your password'),
                  decoration: InputDecoration(
                    labelText: 'Your Admin Password',
                    prefixIcon: const Icon(Icons
                        .admin_panel_settings_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureAdminPassword
                          ? Icons.visibility_outlined
                          : Icons
                          .visibility_off_outlined),
                      onPressed: () => setState(() =>
                      _obscureAdminPassword =
                      !_obscureAdminPassword),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── Error ──────────────────────────
                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    margin:
                    const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius:
                      BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.red
                              .withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                                color: Colors.red,
                                fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ── Invite Button ──────────────────
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : _handleInvite,
                    icon: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                      CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(
                        Icons.person_add_rounded),
                    label: Text(
                      _isLoading
                          ? 'Inviting...'
                          : 'Send Invitation',
                      style: const TextStyle(
                          fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Success View ──────────────────────────────────────────────
  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Colors.green,
                size: 60,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Invitation Sent!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${_selectedRole == 'manager' ? 'Manager' : 'Agent'} account created successfully!\n\nA password setup email has been sent to:\n${_emailController.text.trim()}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Returning to dashboard...',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 