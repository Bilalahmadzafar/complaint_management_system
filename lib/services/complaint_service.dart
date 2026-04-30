import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/complaint_model.dart';
import '../core/enums/complaint_status.dart';
import '../core/enums/priority_level.dart';

class ComplaintService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'complaints';

  Future<ComplaintModel> submitComplaint({
    required String title,
    required String description,
    required String category,
    required String submitterId,
    required String submitterName,
    required String organizationId,
    required String organizationCode,
    PriorityLevel priority = PriorityLevel.medium,
  }) async {
    final String ticketNumber =
        'TKT-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final now = DateTime.now();
    final Map<String, dynamic> data = {
      'ticketNumber': ticketNumber,
      'title': title,
      'description': description,
      'category': category,
      'submitterId': submitterId,
      'submitterName': submitterName,
      'organizationId': organizationId,
      'organizationCode': organizationCode,
      'status': ComplaintStatus.open.toShortString(),
      'priority': priority.toShortString(),
      'source': 'mobile',
      'attachmentUrls': [],
      'tags': [],
      'isSlaBreached': false,
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
      'dueAt': now
          .add(const Duration(hours: 24))
          .toIso8601String(),
    };
    final docRef =
    await _firestore.collection(_collection).add(data);
    return ComplaintModel.fromMap(data, docRef.id);
  }

  Stream<List<ComplaintModel>> getComplaintsByOrg(
      String organizationId) {
    return _firestore
        .collection(_collection)
        .where('organizationId', isEqualTo: organizationId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        ComplaintModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Stream<List<ComplaintModel>> getComplaintsByResident(
      String submitterId) {
    return _firestore
        .collection(_collection)
        .where('submitterId', isEqualTo: submitterId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        ComplaintModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Stream<List<ComplaintModel>> getComplaintsByAgent(
      String agentId) {
    return _firestore
        .collection(_collection)
        .where('assignedAgentId', isEqualTo: agentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        ComplaintModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Future<void> updateStatus({
    required String complaintId,
    required ComplaintStatus status,
  }) async {
    final Map<String, dynamic> updates = {
      'status': status.toShortString(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (status == ComplaintStatus.resolved) {
      updates['resolvedAt'] = DateTime.now().toIso8601String();
    }
    if (status == ComplaintStatus.closed) {
      updates['closedAt'] = DateTime.now().toIso8601String();
    }
    await _firestore
        .collection(_collection)
        .doc(complaintId)
        .update(updates);
  }

  Future<void> assignAgent({
    required String complaintId,
    required String agentId,
  }) async {
    await _firestore
        .collection(_collection)
        .doc(complaintId)
        .update({
      'assignedAgentId': agentId,
      'status': ComplaintStatus.inProgress.toShortString(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> unassignAgent({
    required String complaintId,
  }) async {
    await _firestore
        .collection(_collection)
        .doc(complaintId)
        .update({
      'assignedAgentId': null,
      'status': ComplaintStatus.open.toShortString(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> addComment({
    required String complaintId,
    required String authorId,
    required String authorName,
    required String content,
    required bool isInternal,
  }) async {
    await _firestore
        .collection(_collection)
        .doc(complaintId)
        .collection('comments')
        .add({
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'isInternal': isInternal,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await _firestore
        .collection(_collection)
        .doc(complaintId)
        .update({
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<List<Map<String, dynamic>>> getComments(
      String complaintId) {
    return _firestore
        .collection(_collection)
        .doc(complaintId)
        .collection('comments')
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList());
  }

  Future<void> submitRating({
    required String complaintId,
    required int rating,
    String? comment,
  }) async {
    await _firestore
        .collection(_collection)
        .doc(complaintId)
        .update({
      'satisfactionRating': rating,
      'satisfactionComment': comment,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}