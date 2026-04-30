enum PriorityLevel {
  low,
  medium,
  high,
  critical;

  static PriorityLevel fromString(String priority) {
    switch (priority) {
      case 'low':
        return PriorityLevel.low;
      case 'medium':
        return PriorityLevel.medium;
      case 'high':
        return PriorityLevel.high;
      case 'critical':
        return PriorityLevel.critical;
      default:
        return PriorityLevel.medium;
    }
  }

  String toShortString() {
    switch (this) {
      case PriorityLevel.low:
        return 'low';
      case PriorityLevel.medium:
        return 'medium';
      case PriorityLevel.high:
        return 'high';
      case PriorityLevel.critical:
        return 'critical';
    }
  }

  String get displayName {
    switch (this) {
      case PriorityLevel.low:
        return 'Low';
      case PriorityLevel.medium:
        return 'Medium';
      case PriorityLevel.high:
        return 'High';
      case PriorityLevel.critical:
        return 'Critical';
    }
  }

  // SLA hours for each priority
  int get slaHours {
    switch (this) {
      case PriorityLevel.low:
        return 72;      // 3 days
      case PriorityLevel.medium:
        return 24;      // 1 day
      case PriorityLevel.high:
        return 8;       // 8 hours
      case PriorityLevel.critical:
        return 2;       // 2 hours
    }
  }

  // Priority numeric value for sorting
  int get value {
    switch (this) {
      case PriorityLevel.low:
        return 1;
      case PriorityLevel.medium:
        return 2;
      case PriorityLevel.high:
        return 3;
      case PriorityLevel.critical:
        return 4;
    }
  }
}
