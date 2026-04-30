import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/complaint_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../../core/enums/priority_level.dart';

class SubmitComplaintScreen extends StatefulWidget {
  const SubmitComplaintScreen({super.key});

  @override
  State<SubmitComplaintScreen> createState() =>
      _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState
    extends State<SubmitComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = 'Water Supply';
  PriorityLevel _selectedPriority = PriorityLevel.medium;

  final List<String> _categories = [
    'Water Supply',
    'Electricity',
    'Garbage Collection',
    'Road Maintenance',
    'Security',
    'Noise Complaint',
    'Parking',
    'Other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth =
    Provider.of<AuthViewModel>(context, listen: false);
    final complaintVM =
    Provider.of<ComplaintViewModel>(context, listen: false);
    final user = auth.currentUser!;

    final success = await complaintVM.submitComplaint(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      submitterId: user.id,
      submitterName: user.fullName,
      organizationId: user.organizationId,
      organizationCode: user.organizationCode,
      priority: _selectedPriority,
    );

    if (!mounted) return;

    if (success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: Colors.green),
              SizedBox(width: 8),
              Text('Submitted!'),
            ],
          ),
          content: const Text(
            'Your complaint has been submitted successfully. You can track its status from your dashboard.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Submit Complaint'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.2),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Describe your issue clearly so we can resolve it quickly.',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Title ─────────────────────────────────────
              Text('Complaint Title',
                  style: AppTheme.labelBold),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                validator: (value) => value == null ||
                    value.trim().isEmpty
                    ? 'Please enter a title'
                    : null,
                decoration: const InputDecoration(
                  hintText: 'e.g. Water pipe leaking on Street 4',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
              ),
              const SizedBox(height: 20),

              // ── Category ──────────────────────────────────
              Text('Category', style: AppTheme.labelBold),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category_outlined),
                    border: InputBorder.none,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 16),
                  ),
                  items: _categories
                      .map((cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(cat),
                  ))
                      .toList(),
                  onChanged: (value) => setState(
                          () => _selectedCategory = value!),
                ),
              ),
              const SizedBox(height: 20),

              // ── Priority ──────────────────────────────────
              Text('Priority', style: AppTheme.labelBold),
              const SizedBox(height: 8),
              Row(
                children: PriorityLevel.values
                    .map((priority) => Expanded(
                  child: GestureDetector(
                    onTap: () => setState(
                            () => _selectedPriority =
                            priority),
                    child: AnimatedContainer(
                      duration:
                      const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(
                          right: 8),
                      padding: const EdgeInsets.symmetric(
                          vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedPriority ==
                            priority
                            ? _getPriorityColor(priority)
                            : Colors.white,
                        borderRadius:
                        BorderRadius.circular(8),
                        border: Border.all(
                          color:
                          _getPriorityColor(priority),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _getPriorityIcon(priority),
                            size: 20,
                            color:
                            _selectedPriority ==
                                priority
                                ? Colors.white
                                : _getPriorityColor(
                                priority),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            priority.displayName,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _selectedPriority ==
                                  priority
                                  ? Colors.white
                                  : _getPriorityColor(
                                  priority),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ))
                    .toList(),
              ),
              const SizedBox(height: 20),

              // ── Description ───────────────────────────────
              Text('Description', style: AppTheme.labelBold),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                validator: (value) => value == null ||
                    value.trim().length < 20
                    ? 'Please describe the issue (min 20 characters)'
                    : null,
                decoration: const InputDecoration(
                  hintText:
                  'Describe the problem in detail...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 80),
                    child: Icon(Icons.description_outlined),
                  ),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // ── Error Message ─────────────────────────────
              Consumer<ComplaintViewModel>(
                builder: (context, vm, _) {
                  if (vm.errorMessage != null) {
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Text(
                        vm.errorMessage!,
                        style: const TextStyle(
                            color: Colors.red, fontSize: 13),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              // ── Submit Button ─────────────────────────────
              Consumer<ComplaintViewModel>(
                builder: (context, vm, _) {
                  return SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed:
                      vm.isSubmitting ? null : _handleSubmit,
                      icon: vm.isSubmitting
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        vm.isSubmitting
                            ? 'Submitting...'
                            : 'Submit Complaint',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(PriorityLevel priority) {
    switch (priority) {
      case PriorityLevel.low:
        return Colors.green;
      case PriorityLevel.medium:
        return Colors.amber;
      case PriorityLevel.high:
        return Colors.orange;
      case PriorityLevel.critical:
        return Colors.red;
    }
  }

  IconData _getPriorityIcon(PriorityLevel priority) {
    switch (priority) {
      case PriorityLevel.low:
        return Icons.arrow_downward_rounded;
      case PriorityLevel.medium:
        return Icons.remove_rounded;
      case PriorityLevel.high:
        return Icons.arrow_upward_rounded;
      case PriorityLevel.critical:
        return Icons.priority_high_rounded;
    }
  }
}