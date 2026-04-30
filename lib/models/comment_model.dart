class CommentModel {
  final String id;
  final String complaintId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String body;
  final CommentType commentType;
  final bool isEdited;
  final DateTime? editedAt;
  final String? parentId;
  final DateTime createdAt;

  CommentModel({
    required this.id,
    required this.complaintId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.body,
    required this.commentType,
    this.isEdited = false,
    this.editedAt,
    this.parentId,
    required this.createdAt,
  });

  factory CommentModel.fromMap(Map<String, dynamic> map, String id) {
    return CommentModel(
      id: id,
      complaintId: map['complaintId'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorAvatar: map['authorAvatar'],
      body: map['body'] ?? '',
      commentType: CommentType.fromString(map['commentType'] ?? 'publicReply'),
      isEdited: map['isEdited'] ?? false,
      editedAt: map['editedAt'] != null
          ? DateTime.parse(map['editedAt'])
          : null,
      parentId: map['parentId'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'complaintId': complaintId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'body': body,
      'commentType': commentType.toShortString(),
      'isEdited': isEdited,
      'editedAt': editedAt?.toIso8601String(),
      'parentId': parentId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  CommentModel copyWith({
    String? body,
    bool? isEdited,
    DateTime? editedAt,
  }) {
    return CommentModel(
      id: id,
      complaintId: complaintId,
      authorId: authorId,
      authorName: authorName,
      authorAvatar: authorAvatar,
      body: body ?? this.body,
      commentType: commentType,
      isEdited: isEdited ?? this.isEdited,
      editedAt: editedAt ?? this.editedAt,
      parentId: parentId,
      createdAt: createdAt,
    );
  }

  bool get isInternal => commentType == CommentType.internalNote;
  bool get isSystemEvent => commentType == CommentType.systemEvent;
  bool get isPublic => commentType == CommentType.publicReply;

  @override
  String toString() =>
      'CommentModel(id: $id, type: $commentType, author: $authorName)';
}

// ── Comment Type Enum ─────────────────────────────────────────
enum CommentType {
  publicReply,
  internalNote,
  systemEvent,
  resolution;

  static CommentType fromString(String type) {
    switch (type) {
      case 'publicReply':
        return CommentType.publicReply;
      case 'internalNote':
        return CommentType.internalNote;
      case 'systemEvent':
        return CommentType.systemEvent;
      case 'resolution':
        return CommentType.resolution;
      default:
        return CommentType.publicReply;
    }
  }

  String toShortString() {
    switch (this) {
      case CommentType.publicReply:
        return 'publicReply';
      case CommentType.internalNote:
        return 'internalNote';
      case CommentType.systemEvent:
        return 'systemEvent';
      case CommentType.resolution:
        return 'resolution';
    }
  }

  String get displayName {
    switch (this) {
      case CommentType.publicReply:
        return 'Public Reply';
      case CommentType.internalNote:
        return 'Internal Note';
      case CommentType.systemEvent:
        return 'System Event';
      case CommentType.resolution:
        return 'Resolution';
    }
  }
}