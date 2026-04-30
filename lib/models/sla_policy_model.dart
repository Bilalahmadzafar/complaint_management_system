class SlaPolicyModel {
  final String id;
  final String organizationId;
  final String name;
  final String priority;
  final int firstResponseHours;
  final int resolutionHours;
  final int escalationHours;
  final bool businessHoursOnly;
  final bool isActive;
  final DateTime createdAt;

  SlaPolicyModel({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.priority,
    required this.firstResponseHours,
    required this.resolutionHours,
    required this.escalationHours,
    required this.businessHoursOnly,
    required this.isActive,
    required this.createdAt,
  });

  factory SlaPolicyModel.fromMap(Map<String, dynamic> map, String id) {
    return SlaPolicyModel(
      id: id,
      organizationId: map['organizationId'] ?? '',
      name: map['name'] ?? '',
      priority: map['priority'] ?? 'medium',
      firstResponseHours: map['firstResponseHours'] ?? 24,
      resolutionHours: map['resolutionHours'] ?? 72,
      escalationHours: map['escalationHours'] ?? 48,
      businessHoursOnly: map['businessHoursOnly'] ?? false,
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'organizationId': organizationId,
      'name': name,
      'priority': priority,
      'firstResponseHours': firstResponseHours,
      'resolutionHours': resolutionHours,
      'escalationHours': escalationHours,
      'businessHoursOnly': businessHoursOnly,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  SlaPolicyModel copyWith({
    String? name,
    int? firstResponseHours,
    int? resolutionHours,
    int? escalationHours,
    bool? businessHoursOnly,
    bool? isActive,
  }) {
    return SlaPolicyModel(
      id: id,
      organizationId: organizationId,
      name: name ?? this.name,
      priority: priority,
      firstResponseHours: firstResponseHours ?? this.firstResponseHours,
      resolutionHours: resolutionHours ?? this.resolutionHours,
      escalationHours: escalationHours ?? this.escalationHours,
      businessHoursOnly: businessHoursOnly ?? this.businessHoursOnly,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }

  // Calculate due date from complaint creation time
  DateTime calculateDueDate(DateTime createdAt) {
    return createdAt.add(Duration(hours: resolutionHours));
  }

  // Calculate escalation date
  DateTime calculateEscalationDate(DateTime createdAt) {
    return createdAt.add(Duration(hours: escalationHours));
  }

  // Check if SLA is breached
  bool isSlaBreached(DateTime createdAt) {
    return DateTime.now().isAfter(calculateDueDate(createdAt));
  }

  @override
  String toString() =>
      'SlaPolicyModel(id: $id, name: $name, priority: $priority)';
}