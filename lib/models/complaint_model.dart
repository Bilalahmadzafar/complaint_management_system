import '../core/enums/complaint_status.dart';
import '../core/enums/priority_level.dart';

class ComplaintModel {
  final String id;
  final String ticketNumber;
  final String organizationId;
  final String submitterId;
  final String submitterName;
  final String? assignedAgentId;
  final String category;
  final String title;
  final String description;
  final ComplaintStatus status;
  final PriorityLevel priority;
  final String source;
  final List<String> attachmentUrls;
  final List<String> tags;

  // ── AI Fields ─────────────────────────────────────────────────
  final String? aiCategorySuggestion;
  final String? aiPrioritySuggestion;
  final double? aiSentimentScore;
  final String? aiSummary;

  // ── SLA Fields ────────────────────────────────────────────────
  final DateTime? firstResponseAt;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final DateTime? dueAt;
  final DateTime? escalatedAt;
  final bool isSlaBreached;

  // ── Feedback Fields ───────────────────────────────────────────
  final int? satisfactionRating;
  final String? satisfactionComment;

  // ── Timestamps ────────────────────────────────────────────────
  final DateTime createdAt;
  final DateTime updatedAt;

  ComplaintModel({
    required this.id,
    required this.ticketNumber,
    required this.organizationId,
    required this.submitterId,
    required this.submitterName,
    this.assignedAgentId,
    required this.category,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.source,
    required this.attachmentUrls,
    required this.tags,
    this.aiCategorySuggestion,
    this.aiPrioritySuggestion,
    this.aiSentimentScore,
    this.aiSummary,
    this.firstResponseAt,
    this.resolvedAt,
    this.closedAt,
    this.dueAt,
    this.escalatedAt,
    this.isSlaBreached = false,
    this.satisfactionRating,
    this.satisfactionComment,
    required this.createdAt,
    required this.updatedAt,
  });

  // ── From Firebase to Dart ─────────────────────────────────────
  factory ComplaintModel.fromMap(
      Map<String, dynamic> map, String id) {
    return ComplaintModel(
      id: id,
      ticketNumber: map['ticketNumber'] ?? '',
      organizationId: map['organizationId'] ?? '',
      submitterId: map['submitterId'] ?? '',
      submitterName: map['submitterName'] ?? '',
      assignedAgentId: map['assignedAgentId'],
      category: map['category'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: ComplaintStatus.fromString(
          map['status'] ?? 'open'),
      priority: PriorityLevel.fromString(
          map['priority'] ?? 'medium'),
      source: map['source'] ?? 'mobile',
      attachmentUrls:
      List<String>.from(map['attachmentUrls'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      aiCategorySuggestion: map['aiCategorySuggestion'],
      aiPrioritySuggestion: map['aiPrioritySuggestion'],
      aiSentimentScore:
      map['aiSentimentScore']?.toDouble(),
      aiSummary: map['aiSummary'],
      firstResponseAt: map['firstResponseAt'] != null
          ? DateTime.parse(map['firstResponseAt'])
          : null,
      resolvedAt: map['resolvedAt'] != null
          ? DateTime.parse(map['resolvedAt'])
          : null,
      closedAt: map['closedAt'] != null
          ? DateTime.parse(map['closedAt'])
          : null,
      dueAt: map['dueAt'] != null
          ? DateTime.parse(map['dueAt'])
          : null,
      escalatedAt: map['escalatedAt'] != null
          ? DateTime.parse(map['escalatedAt'])
          : null,
      isSlaBreached: map['isSlaBreached'] ?? false,
      satisfactionRating: map['satisfactionRating'],
      satisfactionComment: map['satisfactionComment'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // ── From Dart to Firebase ─────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'ticketNumber': ticketNumber,
      'organizationId': organizationId,
      'submitterId': submitterId,
      'submitterName': submitterName,
      'assignedAgentId': assignedAgentId,
      'category': category,
      'title': title,
      'description': description,
      'status': status.toShortString(),
      'priority': priority.toShortString(),
      'source': source,
      'attachmentUrls': attachmentUrls,
      'tags': tags,
      'aiCategorySuggestion': aiCategorySuggestion,
      'aiPrioritySuggestion': aiPrioritySuggestion,
      'aiSentimentScore': aiSentimentScore,
      'aiSummary': aiSummary,
      'firstResponseAt': firstResponseAt?.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
      'dueAt': dueAt?.toIso8601String(),
      'escalatedAt': escalatedAt?.toIso8601String(),
      'isSlaBreached': isSlaBreached,
      'satisfactionRating': satisfactionRating,
      'satisfactionComment': satisfactionComment,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // ── copyWith ──────────────────────────────────────────────────
  ComplaintModel copyWith({
    String? id,
    String? submitterName,
    String? assignedAgentId,
    String? category,
    String? title,
    String? description,
    ComplaintStatus? status,
    PriorityLevel? priority,
    List<String>? attachmentUrls,
    List<String>? tags,
    String? aiCategorySuggestion,
    String? aiPrioritySuggestion,
    double? aiSentimentScore,
    String? aiSummary,
    DateTime? firstResponseAt,
    DateTime? resolvedAt,
    DateTime? closedAt,
    DateTime? dueAt,
    DateTime? escalatedAt,
    bool? isSlaBreached,
    int? satisfactionRating,
    String? satisfactionComment,
  }) {
    return ComplaintModel(
      id: id ?? this.id,
      ticketNumber: ticketNumber,
      organizationId: organizationId,
      submitterId: submitterId,
      submitterName: submitterName ?? this.submitterName,
      assignedAgentId: assignedAgentId,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      source: source,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      tags: tags ?? this.tags,
      aiCategorySuggestion:
      aiCategorySuggestion ?? this.aiCategorySuggestion,
      aiPrioritySuggestion:
      aiPrioritySuggestion ?? this.aiPrioritySuggestion,
      aiSentimentScore:
      aiSentimentScore ?? this.aiSentimentScore,
      aiSummary: aiSummary ?? this.aiSummary,
      firstResponseAt:
      firstResponseAt ?? this.firstResponseAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      closedAt: closedAt ?? this.closedAt,
      dueAt: dueAt ?? this.dueAt,
      escalatedAt: escalatedAt ?? this.escalatedAt,
      isSlaBreached: isSlaBreached ?? this.isSlaBreached,
      satisfactionRating:
      satisfactionRating ?? this.satisfactionRating,
      satisfactionComment:
      satisfactionComment ?? this.satisfactionComment,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // ── Smart Getters ─────────────────────────────────────────────
  bool get isOverdue =>
      dueAt != null &&
          DateTime.now().isAfter(dueAt!) &&
          !status.isTerminal;

  bool get isAssigned => assignedAgentId != null;

  bool get hasAiAnalysis => aiSummary != null;

  Duration? get resolutionTime =>
      resolvedAt?.difference(createdAt);

  String get resolutionTimeDisplay {
    if (resolutionTime == null) return 'Not resolved yet';
    final hours = resolutionTime!.inHours;
    if (hours < 24) return '${hours}h';
    final days = resolutionTime!.inDays;
    return '${days}d ${hours % 24}h';
  }

  bool get needsAttention =>
      status == ComplaintStatus.open && isOverdue ||
          status == ComplaintStatus.escalated;

  @override
  String toString() =>
      'ComplaintModel(id: $id, ticket: $ticketNumber, status: $status)';
}