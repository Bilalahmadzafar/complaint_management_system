import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/complaint_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/enums/complaint_status.dart';
import '../../services/complaint_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../shared/widgets.dart';

class ComplaintDetailScreen extends StatefulWidget {
  final ComplaintModel complaint;

  const ComplaintDetailScreen({
    super.key,
    required this.complaint,
  });

  @override
  State<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
}

class _ComplaintDetailScreenState extends State<ComplaintDetailScreen> {
  final ComplaintService _complaintService = ComplaintService();
  final _commentController = TextEditingController();
  bool _isInternal = false;
  bool _isSubmittingComment = false;
  late ComplaintModel _complaint;

  @override
  void initState() {
    super.initState();
    _complaint = widget.complaint;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // ── Change Status Bottom Sheet ────────────────────────────────
  void _showStatusSheet() {
    final auth = Provider.of<AuthViewModel>(context, listen: false);
    final user = auth.currentUser;

    if (user == null || user.isCustomer) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Handle bar ────────────────────────────
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Text('Change Status', style: AppTheme.headingSmall),
                const SizedBox(height: 16),
                ...ComplaintStatus.values.map((status) {
                  final isSelected = _complaint.status == status;
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 8,
                      backgroundColor: _getStatusColor(status),
                    ),
                    title: Text(
                      status.displayName,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected
                            ? _getStatusColor(status)
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_rounded,
                            color: _getStatusColor(status))
                        : null,
                    onTap: () async {
                      Navigator.pop(context);
                      await _updateStatus(status);
                    },
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _updateStatus(ComplaintStatus status) async {
    try {
      await _complaintService.updateStatus(
        complaintId: _complaint.id,
        status: status,
      );
      setState(() {
        _complaint = _complaint.copyWith(status: status);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to ${status.displayName}'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _submitComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final auth = Provider.of<AuthViewModel>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) return;

    setState(() => _isSubmittingComment = true);

    try {
      await _complaintService.addComment(
        complaintId: _complaint.id,
        authorId: user.id,
        authorName: user.fullName,
        content: _commentController.text.trim(),
        isInternal: _isInternal,
      );
      _commentController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add comment: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => _isSubmittingComment = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final user = auth.currentUser;
    final canChangeStatus = user != null && !user.isCustomer;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_complaint.ticketNumber),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (canChangeStatus)
            TextButton.icon(
              onPressed: _showStatusSheet,
              icon:
                  const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
              label: const Text(
                'Status',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header Card ───────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _complaint.title,
                          style: AppTheme.headingSmall,
                        ),
                      ),
                      StatusBadge(status: _complaint.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildChip(
                        _complaint.priority.displayName,
                        _getPriorityColor(_complaint.priority.toShortString()),
                        Icons.flag_rounded,
                      ),
                      const SizedBox(width: 8),
                      if (_complaint.category.isNotEmpty)
                        _buildChip(
                          _complaint.category,
                          AppColors.primary,
                          Icons.category_outlined,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Info Tiles ────────────────────────────────
            _infoTile(
              'Submitted By',
              _complaint.submitterName,
              Icons.person_outline_rounded,
            ),
            _infoTile(
              'Category',
              _complaint.category,
              Icons.category_outlined,
            ),
            _infoTile(
              'Submitted',
              DateFormatter.formatDateTime(_complaint.createdAt),
              Icons.access_time_rounded,
            ),
            if (_complaint.dueAt != null)
              _infoTile(
                'Due By',
                DateFormatter.formatDateTime(_complaint.dueAt!),
                Icons.timer_outlined,
                valueColor:
                    _complaint.isOverdue ? Colors.red : AppColors.textPrimary,
              ),
            if (_complaint.assignedAgentId != null)
              _infoTile(
                'Assigned To',
                _complaint.assignedAgentId!,
                Icons.support_agent_rounded,
              ),

            const SizedBox(height: 16),

            // ── Description ───────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Description', style: AppTheme.labelBold),
                  const SizedBox(height: 12),
                  Text(
                    _complaint.description,
                    style: AppTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Comments Section ──────────────────────────
            const Text('Comments & Updates', style: AppTheme.headingSmall),
            const SizedBox(height: 12),

            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _complaintService.getComments(_complaint.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget();
                }
                final comments = snapshot.data ?? [];
                if (comments.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'No comments yet',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }
                return Column(
                  children: comments
                      .map((comment) => _buildComment(comment))
                      .toList(),
                );
              },
            ),

            const SizedBox(height: 16),

            // ── Add Comment ───────────────────────────────
            if (canChangeStatus) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Add Response', style: AppTheme.labelBold),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _commentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Type your response here...',
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 48),
                          child: Icon(Icons.comment_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Switch(
                          value: _isInternal,
                          onChanged: (val) => setState(() => _isInternal = val),
                          activeColor: AppColors.primary,
                        ),
                        const Text('Internal note'),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed:
                              _isSubmittingComment ? null : _submitComment,
                          icon: _isSubmittingComment
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.send_rounded,
                                  size: 16,
                                ),
                          label: const Text('Send'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildComment(Map<String, dynamic> comment) {
    final isInternal = comment['isInternal'] ?? false;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isInternal ? Colors.amber.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isInternal
            ? Border.all(color: Colors.amber.withOpacity(0.3))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  (comment['authorName'] as String? ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  comment['authorName'] ?? 'Unknown',
                  style: AppTheme.labelBold,
                ),
              ),
              if (isInternal)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Internal',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(comment['content'] ?? '', style: AppTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            comment['createdAt'] != null
                ? DateFormatter.formatRelative(
                    DateTime.parse(comment['createdAt']))
                : '',
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.open:
        return Colors.blue;
      case ComplaintStatus.inProgress:
        return Colors.orange;
      case ComplaintStatus.pendingCustomer:
        return Colors.amber;
      case ComplaintStatus.escalated:
        return Colors.red;
      case ComplaintStatus.resolved:
        return Colors.green;
      case ComplaintStatus.closed:
        return Colors.grey;
      case ComplaintStatus.rejected:
        return Colors.red;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.amber;
      case 'high':
        return Colors.orange;
      case 'critical':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
