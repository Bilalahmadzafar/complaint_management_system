import 'package:flutter/foundation.dart';
import '../models/complaint_model.dart';
import '../services/complaint_service.dart';
import '../core/enums/priority_level.dart';

class ComplaintViewModel extends ChangeNotifier {
  final ComplaintService _service = ComplaintService();

  List<ComplaintModel> _myComplaints = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  List<ComplaintModel> get myComplaints => _myComplaints;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void listenToMyComplaints(String submitterId) {
    _isLoading = true;
    notifyListeners();

    _service.getComplaintsByResident(submitterId).listen(
          (complaints) {
        _myComplaints = complaints;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> submitComplaint({
    required String title,
    required String description,
    required String category,
    required String submitterId,
    required String submitterName,
    required String organizationId,
    required String organizationCode,
    PriorityLevel priority = PriorityLevel.medium,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await _service.submitComplaint(
        title: title,
        description: description,
        category: category,
        submitterId: submitterId,
        submitterName: submitterName,
        organizationId: organizationId,
        organizationCode: organizationCode,
        priority: priority,
      );
      _successMessage = 'Complaint submitted successfully!';
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}