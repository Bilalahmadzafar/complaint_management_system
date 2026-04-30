import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/complaint_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_theme.dart';
import '../shared/widgets.dart';
import '../shared/complaint_detail_screen.dart';
import 'submit_complaint_screen.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthViewModel>(context, listen: false);
      final complaintVM =
          Provider.of<ComplaintViewModel>(context, listen: false);
      if (auth.currentUser != null) {
        complaintVM.listenToMyComplaints(auth.currentUser!.id);
      }
    });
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
            _HomeTab(),
            _MyComplaintsTab(),
            _ProfileTab(),
          ],
        ),
        floatingActionButton: _currentIndex == 0
            ? FloatingActionButton.extended(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubmitComplaintScreen(),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New Complaint'),
              )
            : null,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_rounded),
              label: 'My Complaints',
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

// ── Home Tab ──────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthViewModel>(context);
    final complaintVM = Provider.of<ComplaintViewModel>(context);
    final user = auth.currentUser;

    return CustomScrollView(
      slivers: [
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
                          'Hello,',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          user?.fullName.split(' ').first ?? 'Resident',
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
                      user?.initials ?? 'R',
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
              // ── Stats Row ──────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Total',
                      count: complaintVM.myComplaints.length,
                      icon: Icons.inbox_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Open',
                      count: complaintVM.myComplaints
                          .where((c) => c.status.toShortString() == 'open')
                          .length,
                      icon: Icons.fiber_new_rounded,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Resolved',
                      count: complaintVM.myComplaints
                          .where((c) => c.status.toShortString() == 'resolved')
                          .length,
                      icon: Icons.check_circle_rounded,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Recent ──────────────────────────────
              const Text('Recent Complaints', style: AppTheme.headingSmall),
              const SizedBox(height: 12),

              if (complaintVM.isLoading)
                const LoadingWidget()
              else if (complaintVM.myComplaints.isEmpty)
                EmptyStateWidget(
                  icon: Icons.inbox_rounded,
                  title: 'No Complaints Yet',
                  subtitle:
                      'Tap the button below to submit your first complaint',
                  buttonText: 'Submit Complaint',
                  onButtonTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SubmitComplaintScreen(),
                    ),
                  ),
                )
              else
                ...complaintVM.myComplaints.take(3).map((c) => ComplaintCard(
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
    );
  }
}

// ── My Complaints Tab ─────────────────────────────────────────────
class _MyComplaintsTab extends StatelessWidget {
  const _MyComplaintsTab();

  @override
  Widget build(BuildContext context) {
    final complaintVM = Provider.of<ComplaintViewModel>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Complaints')),
      body: complaintVM.isLoading
          ? const LoadingWidget()
          : complaintVM.myComplaints.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.inbox_rounded,
                  title: 'No Complaints',
                  subtitle: 'You have not submitted any complaints yet',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: complaintVM.myComplaints.length,
                  itemBuilder: (context, index) {
                    final complaint = complaintVM.myComplaints[index];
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
                user?.initials ?? 'R',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(user?.fullName ?? '', style: AppTheme.headingMedium),
            const Text('Resident', style: AppTheme.bodyMedium),
            const SizedBox(height: 32),
            _tile(Icons.email_outlined, 'Email', user?.email ?? ''),
            _tile(
                Icons.phone_outlined, 'Phone', user?.phoneNumber ?? 'Not set'),
            _tile(Icons.house_outlined, 'House No.',
                user?.houseNumber ?? 'Not set'),
            _tile(Icons.streetview_outlined, 'Street No.',
                user?.streetNumber ?? 'Not set'),
            _tile(Icons.vpn_key_outlined, 'Org Code',
                user?.organizationCode ?? ''),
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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not set' : value,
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
