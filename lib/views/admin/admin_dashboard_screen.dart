import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../../core/enums/complaint_status.dart';
import '../../core/enums/priority_level.dart';
import '../../models/complaint_model.dart';
import '../shared/widgets.dart';
import '../shared/complaint_detail_screen.dart';
import 'invite_member_screen.dart';
import '../../services/auth_service.dart';
import '../../core/enums/user_role.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;
  ComplaintStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final dashboardViewModel =
    Provider.of<DashboardViewModel>(context, listen: false);

    if (authViewModel.currentUser != null) {
      await dashboardViewModel.loadDashboard(
        authViewModel.currentUser!.organizationId,
      );
    }
  }

  void _goToFilteredComplaints(ComplaintStatus status) {
    setState(() {
      _statusFilter = status;
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          setState(() {
            _currentIndex = 0;
            _statusFilter = null;
          });
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _DashboardTab(onStatCardTap: _goToFilteredComplaints),
            _ComplaintsTab(statusFilter: _statusFilter),
            const _TeamTab(),
            const _ProfileTab(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
              if (index != 1) _statusFilter = null;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_rounded),
              label: 'Complaints',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_rounded),
              label: 'Team',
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

// ── Dashboard Tab ─────────────────────────────────────────────────
class _DashboardTab extends StatelessWidget {
  final Function(ComplaintStatus) onStatCardTap;

  const _DashboardTab({required this.onStatCardTap});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final dashboard = Provider.of<DashboardViewModel>(context);
    final user = auth.currentUser;

    return RefreshIndicator(
      onRefresh: () async {
        if (user != null) {
          await dashboard.loadDashboard(user.organizationId);
        }
      },
      child: CustomScrollView(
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
                            'Welcome back,',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            user?.fullName.split(' ').first ?? 'Admin',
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
                // ── Org Code Card ──────────────────────
                if (user != null)
                  OrgCodeCard(
                    orgCode: user.organizationCode,
                    orgName: dashboard.organizationName.isEmpty
                        ? 'Your Organization'
                        : dashboard.organizationName,
                  ),
                const SizedBox(height: 24),

                // ── Stats Grid ─────────────────────────
                const Text('Overview', style: AppTheme.headingSmall),
                const SizedBox(height: 12),

                if (dashboard.isLoading)
                  const LoadingWidget(message: 'Loading stats...')
                else
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                    children: [
                      StatCard(
                        title: 'Total',
                        count: dashboard.totalComplaints,
                        icon: Icons.inbox_rounded,
                        color: AppColors.primary,
                        onTap: () => onStatCardTap(ComplaintStatus.open),
                      ),
                      StatCard(
                        title: 'Open',
                        count: dashboard.openCount,
                        icon: Icons.fiber_new_rounded,
                        color: Colors.blue,
                        onTap: () => onStatCardTap(ComplaintStatus.open),
                      ),
                      StatCard(
                        title: 'In Progress',
                        count: dashboard.inProgressCount,
                        icon: Icons.pending_rounded,
                        color: Colors.orange,
                        onTap: () => onStatCardTap(ComplaintStatus.inProgress),
                      ),
                      StatCard(
                        title: 'Resolved',
                        count: dashboard.resolvedCount,
                        icon: Icons.check_circle_rounded,
                        color: Colors.green,
                        onTap: () => onStatCardTap(ComplaintStatus.resolved),
                      ),
                      StatCard(
                        title: 'Escalated',
                        count: dashboard.escalatedCount,
                        icon: Icons.warning_rounded,
                        color: Colors.red,
                        onTap: () => onStatCardTap(ComplaintStatus.escalated),
                      ),
                      StatCard(
                        title: 'Overdue',
                        count: dashboard.overdueCount,
                        icon: Icons.timer_off_rounded,
                        color: Colors.deepOrange,
                        onTap: () => onStatCardTap(ComplaintStatus.open),
                      ),
                    ],
                  ),

                const SizedBox(height: 24),

                // ── Performance ────────────────────────
                const Text('Performance', style: AppTheme.headingSmall),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _PerformanceCard(
                        title: 'Resolution Rate',
                        value:
                        '${dashboard.resolutionRate.toStringAsFixed(1)}%',
                        icon: Icons.check_circle_outline_rounded,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PerformanceCard(
                        title: 'SLA Compliance',
                        value:
                        '${dashboard.slaComplianceRate.toStringAsFixed(1)}%',
                        icon: Icons.timer_outlined,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Recent Complaints ──────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent Complaints',
                        style: AppTheme.headingSmall),
                    TextButton(
                      onPressed: () => onStatCardTap(ComplaintStatus.open),
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (dashboard.recentComplaints.isEmpty && !dashboard.isLoading)
                  const EmptyStateWidget(
                    icon: Icons.inbox_rounded,
                    title: 'No Complaints Yet',
                    subtitle:
                    'Share your org code with residents to start receiving complaints',
                    buttonText: null,
                  )
                else
                  ...dashboard.recentComplaints
                      .take(5)
                      .map((complaint) => ComplaintCard(
                    complaint: complaint,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ComplaintDetailScreen(
                          complaint: complaint,
                        ),
                      ),
                    ),
                  )),

                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Performance Card ──────────────────────────────────────────────
class _PerformanceCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _PerformanceCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Complaints Tab ────────────────────────────────────────────────
class _ComplaintsTab extends StatefulWidget {
  final ComplaintStatus? statusFilter;

  const _ComplaintsTab({this.statusFilter});

  @override
  State<_ComplaintsTab> createState() => _ComplaintsTabState();
}

class _ComplaintsTabState extends State<_ComplaintsTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  ComplaintStatus? _statusFilter;
  PriorityLevel? _priorityFilter;

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.statusFilter;
  }

  @override
  void didUpdateWidget(_ComplaintsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.statusFilter != oldWidget.statusFilter) {
      setState(() => _statusFilter = widget.statusFilter);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ComplaintModel> _filterComplaints(List<ComplaintModel> complaints) {
    return complaints.where((c) {
      // Search filter
      final matchesSearch = _searchQuery.isEmpty ||
          c.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.ticketNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.submitterName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.category.toLowerCase().contains(_searchQuery.toLowerCase());

      // Status filter
      final matchesStatus = _statusFilter == null || c.status == _statusFilter;

      // Priority filter
      final matchesPriority =
          _priorityFilter == null || c.priority == _priorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = Provider.of<DashboardViewModel>(context);
    final filtered = _filterComplaints(dashboard.recentComplaints);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _statusFilter != null
              ? '${_statusFilter!.displayName} Complaints'
              : 'All Complaints',
        ),
      ),
      body: Column(
        children: [
          // ── Search + Filter ───────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.background,
            child: Column(
              children: [
                ComplaintSearchBar(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  onClear: () => setState(() => _searchQuery = ''),
                ),
                const SizedBox(height: 12),
                ComplaintFilterChips(
                  selectedStatus: _statusFilter,
                  selectedPriority: _priorityFilter,
                  onStatusChanged: (status) =>
                      setState(() => _statusFilter = status),
                  onPriorityChanged: (priority) =>
                      setState(() => _priorityFilter = priority),
                ),
              ],
            ),
          ),

          // ── Results Count ─────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${filtered.length} complaint${filtered.length != 1 ? 's' : ''} found',
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ),

          // ── Complaints List ───────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateWidget(
              icon: Icons.search_off_rounded,
              title: _searchQuery.isNotEmpty
                  ? 'No Results Found'
                  : 'No Complaints',
              subtitle: _searchQuery.isNotEmpty
                  ? 'Try a different search term'
                  : 'No complaints match the selected filters',
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final complaint = filtered[index];
                return ComplaintCard(
                  complaint: complaint,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ComplaintDetailScreen(
                        complaint: complaint,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Team Tab ──────────────────────────────────────────────────────
class _TeamTab extends StatelessWidget {
  const _TeamTab();

  @override
  Widget build(BuildContext context) {
    final dashboard = Provider.of<DashboardViewModel>(context);
    final auth = Provider.of<AuthViewModel>(context);
    final authService = AuthService();

    final isCurrentUserAdmin =
        auth.currentUser?.role == UserRole.admin; // UI-level permission

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Team Members'),
        actions: [
          if (isCurrentUserAdmin)
            IconButton(
              icon: const Icon(Icons.person_add_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const InviteMemberScreen(),
                ),
              ),
            ),
        ],
      ),
      body: dashboard.agents.isEmpty
          ? const EmptyStateWidget(
        icon: Icons.people_rounded,
        title: 'No Team Members',
        subtitle: 'Invite agents to help manage complaints',
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dashboard.agents.length,
        itemBuilder: (context, index) {
          final agent = dashboard.agents[index];
          final isSelf = auth.currentUser?.id == agent.id;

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
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    agent.initials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(agent.fullName, style: AppTheme.labelBold),
                      Text(agent.email, style: AppTheme.bodySmall),
                      Text(
                        agent.role.displayName,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Deactivate button (only for admins and not for self)
                if (isCurrentUserAdmin)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded,
                        color: AppColors.textSecondary),
                    onSelected: (value) async {
                      if (value == 'deactivate') {
                        // Prevent self-deactivation at UI level
                        if (isSelf) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                Text('You cannot deactivate your own account.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                          return;
                        }

                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Deactivate Member?'),
                            content: Text(
                                'Are you sure you want to deactivate ${agent.fullName}?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text('Deactivate'),
                              ),
                            ],
                          ),
                        );
                        if (confirm != true) return;

                        // Show loading indicator
                        if (context.mounted) {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        try {
                          await authService.deactivateUser(agent.id);

                          // Refresh dashboard data (reload agents)
                          final orgId = auth.currentUser?.organizationId;
                          if (orgId != null) {
                            await dashboard.loadDashboard(orgId);
                          }

                          if (context.mounted) {
                            Navigator.pop(context); // dismiss loading
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${agent.fullName} deactivated!'),
                                backgroundColor: Colors.orange,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            Navigator.pop(context); // dismiss loading
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'deactivate',
                        enabled: !isSelf,
                        child: Row(
                          children: [
                            Icon(Icons.person_off_rounded,
                                color: isSelf ? Colors.grey : Colors.red,
                                size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Deactivate',
                              style: TextStyle(
                                color: isSelf ? Colors.grey : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profile')),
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
            const SizedBox(height: 32),
            _InfoTile(
              icon: Icons.email_outlined,
              label: 'Email',
              value: user?.email ?? '',
            ),
            _InfoTile(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: user?.phoneNumber ?? 'Not set',
            ),
            _InfoTile(
              icon: Icons.vpn_key_outlined,
              label: 'Organization Code',
              value: user?.organizationCode ?? '',
              valueColor: AppColors.primary,
              isBold: true,
            ),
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small helper widget: Info Tile ───────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = isBold
        ? AppTheme.labelBold.copyWith(color: valueColor ?? Colors.black)
        : AppTheme.bodySmall.copyWith(color: valueColor ?? Colors.black);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTheme.bodySmall),
                const SizedBox(height: 4),
                Text(value, style: textStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
