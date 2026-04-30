import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../services/complaint_service.dart';
import '../../models/complaint_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../../core/enums/complaint_status.dart';
import '../../core/enums/priority_level.dart';
import '../shared/widgets.dart';
import '../shared/complaint_detail_screen.dart';

class ManagerDashboardScreen extends StatefulWidget {
  const ManagerDashboardScreen({super.key});

  @override
  State<ManagerDashboardScreen> createState() => _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final auth = Provider.of<AuthViewModel>(context, listen: false);
    final dashboard = Provider.of<DashboardViewModel>(context, listen: false);
    if (auth.currentUser != null) {
      await dashboard.loadDashboard(auth.currentUser!.organizationId);
    }
  }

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
            _OverviewTab(),
            _AllComplaintsTab(),
            _TeamPerformanceTab(),
            _ManagerProfileTab(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Overview',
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

// ── Overview Tab ──────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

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
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            snap: true,
            backgroundColor: Colors.purple,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple, Colors.deepPurple],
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
                            'Manager Overview',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            user?.fullName.split(' ').first ?? 'Manager',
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
                        user?.initials ?? 'M',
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
                // ── Stats ──────────────────────────────
                const Text('Team Stats', style: AppTheme.headingSmall),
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
                        color: Colors.purple,
                      ),
                      StatCard(
                        title: 'Open',
                        count: dashboard.openCount,
                        icon: Icons.fiber_new_rounded,
                        color: Colors.blue,
                      ),
                      StatCard(
                        title: 'In Progress',
                        count: dashboard.inProgressCount,
                        icon: Icons.pending_rounded,
                        color: Colors.orange,
                      ),
                      StatCard(
                        title: 'Resolved',
                        count: dashboard.resolvedCount,
                        icon: Icons.check_circle_rounded,
                        color: Colors.green,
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
                      child: _PerfCard(
                        title: 'Resolution Rate',
                        value:
                            '${dashboard.resolutionRate.toStringAsFixed(1)}%',
                        icon: Icons.trending_up_rounded,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PerfCard(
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
                const Text('Recent Complaints', style: AppTheme.headingSmall),
                const SizedBox(height: 12),

                if (dashboard.recentComplaints.isEmpty)
                  const EmptyStateWidget(
                    icon: Icons.inbox_rounded,
                    title: 'No Complaints',
                    subtitle: 'No complaints yet',
                  )
                else
                  ...dashboard.recentComplaints
                      .take(5)
                      .map((c) => ComplaintCard(
                            complaint: c,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ComplaintDetailScreen(
                                  complaint: c,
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

// ── All Complaints Tab ────────────────────────────────────────────
class _AllComplaintsTab extends StatefulWidget {
  const _AllComplaintsTab();

  @override
  State<_AllComplaintsTab> createState() => _AllComplaintsTabState();
}

class _AllComplaintsTabState extends State<_AllComplaintsTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  ComplaintStatus? _statusFilter;
  PriorityLevel? _priorityFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ComplaintModel> _filter(List<ComplaintModel> complaints) {
    return complaints.where((c) {
      final matchesSearch = _searchQuery.isEmpty ||
          c.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.ticketNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.submitterName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == null || c.status == _statusFilter;
      final matchesPriority =
          _priorityFilter == null || c.priority == _priorityFilter;
      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = Provider.of<DashboardViewModel>(context);
    final filtered = _filter(dashboard.recentComplaints);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('All Complaints')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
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
                  onStatusChanged: (s) => setState(() => _statusFilter = s),
                  onPriorityChanged: (p) => setState(() => _priorityFilter = p),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${filtered.length} complaints found',
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.search_off_rounded,
                    title: 'No Results',
                    subtitle: 'Try a different search term',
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

// ── Team Performance Tab ──────────────────────────────────────────
class _TeamPerformanceTab extends StatelessWidget {
  const _TeamPerformanceTab();

  @override
  Widget build(BuildContext context) {
    final dashboard = Provider.of<DashboardViewModel>(context);
    final complaintService = ComplaintService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Team Performance')),
      body: dashboard.agents.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.people_rounded,
              title: 'No Team Members',
              subtitle: 'No agents or managers in your team',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dashboard.agents.length,
              itemBuilder: (context, index) {
                final agent = dashboard.agents[index];
                return StreamBuilder<List<ComplaintModel>>(
                  stream: complaintService.getComplaintsByAgent(agent.id),
                  builder: (context, snapshot) {
                    final complaints = snapshot.data ?? [];
                    final resolved = complaints
                        .where((c) => c.status == ComplaintStatus.resolved)
                        .length;
                    final active =
                        complaints.where((c) => !c.status.isTerminal).length;
                    final rate = complaints.isEmpty
                        ? 0.0
                        : (resolved / complaints.length) * 100;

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
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.purple.withOpacity(0.1),
                                child: Text(
                                  agent.initials,
                                  style: const TextStyle(
                                    color: Colors.purple,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(agent.fullName,
                                        style: AppTheme.labelBold),
                                    Text(agent.role.displayName,
                                        style: AppTheme.bodySmall),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${rate.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _statBadge(
                                  'Total', complaints.length, Colors.purple),
                              const SizedBox(width: 8),
                              _statBadge('Active', active, Colors.orange),
                              const SizedBox(width: 8),
                              _statBadge('Resolved', resolved, Colors.green),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: rate / 100,
                              backgroundColor: Colors.grey[200],
                              color: Colors.green,
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _statBadge(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Manager Profile Tab ───────────────────────────────────────────
class _ManagerProfileTab extends StatelessWidget {
  const _ManagerProfileTab();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final user = auth.currentUser;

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
              backgroundColor: Colors.purple,
              child: Text(
                user?.initials ?? 'M',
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
          Icon(icon, color: Colors.purple, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Performance Card ──────────────────────────────────────────────
class _PerfCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _PerfCard({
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: AppTheme.bodySmall),
        ],
      ),
    );
  }
}
