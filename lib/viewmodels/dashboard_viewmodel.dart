import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/complaint_model.dart';
import '../models/user_model.dart';
import '../services/complaint_service.dart';
import '../services/auth_service.dart';
import '../core/enums/complaint_status.dart';

class DashboardViewModel extends ChangeNotifier {
  final ComplaintService _complaintService = ComplaintService();
  final AuthService _authService = AuthService();

  StreamSubscription? _complaintsSubscription;

  List<ComplaintModel> _recentComplaints = [];
  List<UserModel> _agents = [];
  String _organizationName = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<ComplaintModel> get recentComplaints => _recentComplaints;
  List<UserModel> get agents => _agents;
  List<UserModel> get teamMembers => _agents;
  String get organizationName => _organizationName;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalComplaints => _recentComplaints.length;
  int get openCount => _recentComplaints
      .where((c) => c.status == ComplaintStatus.open)
      .length;
  int get inProgressCount => _recentComplaints
      .where((c) => c.status == ComplaintStatus.inProgress)
      .length;
  int get resolvedCount => _recentComplaints
      .where((c) => c.status == ComplaintStatus.resolved)
      .length;
  int get escalatedCount => _recentComplaints
      .where((c) => c.status == ComplaintStatus.escalated)
      .length;
  int get overdueCount =>
      _recentComplaints.where((c) => c.isOverdue).length;

  double get resolutionRate {
    if (totalComplaints == 0) return 0;
    return (resolvedCount / totalComplaints) * 100;
  }

  double get slaComplianceRate {
    if (totalComplaints == 0) return 0;
    final compliant =
        _recentComplaints.where((c) => !c.isOverdue).length;
    return (compliant / totalComplaints) * 100;
  }

  Future<void> loadDashboard(String organizationId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await _complaintsSubscription?.cancel();

    try {
      final org = await _authService
          .getOrganizationById(organizationId);
      if (org != null) {
        _organizationName = org['name'] ?? '';
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Org name error: $e');
    }

    _complaintsSubscription = _complaintService
        .getComplaintsByOrg(organizationId)
        .listen(
          (complaints) {
        _recentComplaints = complaints;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Dashboard error: $e');
        _errorMessage = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );

    try {
      final allUsers = await _authService
          .getUsersByOrganization(organizationId);
      _agents = allUsers
          .where((u) =>
      u.role.toShortString() == 'agent' ||
          u.role.toShortString() == 'manager')
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Team error: $e');
    }
  }

  @override
  void dispose() {
    _complaintsSubscription?.cancel();
    super.dispose();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}