import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../services/complaint_service.dart';
import '../../models/complaint_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../../core/enums/complaint_status.dart';
import '../shared/widgets.dart';
import '../shared/complaint_detail_screen.dart';

class AgentDashboardScreen extends StatefulWidget {
  const AgentDashboardScreen({super.key});

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: _currentIndex,
          children: const [
            _MyWorkTab(),
            _OpenQueueTab(),
            _ProfileTab(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_rounded),
              label: 'My Work',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inbox_rounded),
              label: 'Open Queue',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ── My Work Tab ───────────────────────────────────────────────────
class _MyWorkTab extends StatelessWidget {
  const _MyWorkTab();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final user = auth.currentUser;
    final complaintService = ComplaintService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ───────────────────────────────────
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            snap: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryLight,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'My Work',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            user?.fullName.split(' ').first ?? 'Agent',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: Text(
                        user?.initials ?? 'A',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                StreamBuilder<List<ComplaintModel>>(
                  stream: complaintService.getComplaintsByAgent(user?.id ?? ''),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const LoadingWidget();
                    }

                    final complaints = snapshot.data ?? [];
                    final active =
                        complaints.where((c) => !c.status.isTerminal).toList();
                    final resolved =
                        complaints.where((c) => c.status.isTerminal).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Stats Row ──────────────────
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                title: 'Assigned',
                                count: complaints.length,
                                icon: Icons.assignment_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                title: 'Active',
                                count: active.length,
                                icon: Icons.pending_rounded,
                                color: Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                title: 'Resolved',
                                count: resolved.length,
                                icon: Icons.check_circle_rounded,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Active Complaints ──────────
                        const Text('Active Complaints', style: AppTheme.headingSmall),
                        const SizedBox(height: 12),

                        if (active.isEmpty)
                          const EmptyStateWidget(
                            icon: Icons.check_circle_rounded,
                            title: 'All Clear!',
                            subtitle: 'No active complaints assigned to you',
                          )
                        else
                          ...active.map(
                            (c) => ComplaintCard(
                              complaint: c,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ComplaintDetailScreen(
                                    complaint: c,
                                  ),
                                ),
                              ),
                            ),
                          ),

                        if (resolved.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          const Text('Recently Resolved',
                              style: AppTheme.headingSmall),
                          const SizedBox(height: 12),
                          ...resolved.take(3).map(
                                (c) => ComplaintCard(
                                  complaint: c,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ComplaintDetailScreen(
                                        complaint: c,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                        ],

                        const SizedBox(height: 80),
                      ],
                    );
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Open Queue Tab ────────────────────────────────────────────────
class _OpenQueueTab extends StatelessWidget {
  const _OpenQueueTab();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final user = auth.currentUser;
    final complaintService = ComplaintService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Open Queue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<List<ComplaintModel>>(
        stream: complaintService.getComplaintsByOrg(user?.organizationId ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget();
          }

          final all = snapshot.data ?? [];
          final unassigned = all
              .where((c) =>
                  c.assignedAgentId == null && c.status == ComplaintStatus.open)
              .toList();

          if (unassigned.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.inbox_rounded,
              title: 'Queue is Empty',
              subtitle: 'No unassigned complaints right now',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: unassigned.length,
            itemBuilder: (context, index) {
              final complaint = unassigned[index];
              return _UnassignedComplaintCard(
                complaint: complaint,
                agentId: user?.id ?? '',
              );
            },
          );
        },
      ),
    );
  }
}

// ── Unassigned Complaint Card ─────────────────────────────────────
class _UnassignedComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final String agentId;

  const _UnassignedComplaintCard({
    required this.complaint,
    required this.agentId,
  });

  @override
  Widget build(BuildContext context) {
    final complaintService = ComplaintService();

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                complaint.ticketNumber,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              StatusBadge(status: complaint.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            complaint.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(complaint.category, style: AppTheme.bodySmall),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ComplaintDetailScreen(
                      complaint: complaint,
                    ),
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('View'),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () async {
                  await complaintService.assignAgent(
                    complaintId: complaint.id,
                    agentId: agentId,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Complaint assigned to you!'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.assignment_ind_rounded, size: 16),
                label: const Text('Assign to Me'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Profile Tab ───────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final user = auth.currentUser;
    final complaintService = ComplaintService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary,
              child: Text(
                user?.initials ?? 'A',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(user?.fullName ?? '', style: AppTheme.headingMedium),
            Text(user?.role.displayName ?? '', style: AppTheme.bodyMedium),
            const SizedBox(height: 24),

            // ── Performance Stats ─────────────────────
            StreamBuilder<List<ComplaintModel>>(
              stream: complaintService.getComplaintsByAgent(user?.id ?? ''),
              builder: (context, snapshot) {
                final complaints = snapshot.data ?? [];
                final resolved = complaints
                    .where((c) => c.status == ComplaintStatus.resolved)
                    .length;
                final active =
                    complaints.where((c) => !c.status.isTerminal).length;
                final total = complaints.length;
                final rate = total == 0 ? 0.0 : (resolved / total) * 100;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Total',
                            count: total,
                            icon: Icons.assignment_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Active',
                            count: active,
                            icon: Icons.pending_rounded,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Resolved',
                            count: resolved,
                            icon: Icons.check_circle_rounded,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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
                          Row(
                            children: [
                              const Icon(
                                Icons.trending_up_rounded,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 8),
                              const Text('Resolution Rate',
                                  style: AppTheme.labelBold),
                              const Spacer(),
                              Text(
                                '${rate.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: rate / 100,
                              backgroundColor: Colors.grey[200],
                              color: Colors.green,
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            _tile(Icons.email_outlined, 'Email', user?.email ?? ''),
            _tile(
                Icons.phone_outlined, 'Phone', user?.phoneNumber ?? 'Not set'),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await auth.logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label:
                    const Text('Logout', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String label, String value) {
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
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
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
