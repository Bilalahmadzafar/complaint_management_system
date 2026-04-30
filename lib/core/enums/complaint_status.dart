enum ComplaintStatus {
  open,
  inProgress,
  pendingCustomer,
  escalated,
  resolved,
  closed,
  rejected;

  static ComplaintStatus fromString(String status) {
    switch (status) {
      case 'open':
        return ComplaintStatus.open;
      case 'inProgress':
        return ComplaintStatus.inProgress;
      case 'pendingCustomer':
        return ComplaintStatus.pendingCustomer;
      case 'escalated':
        return ComplaintStatus.escalated;
      case 'resolved':
        return ComplaintStatus.resolved;
      case 'closed':
        return ComplaintStatus.closed;
      case 'rejected':
        return ComplaintStatus.rejected;
      default:
        return ComplaintStatus.open;
    }
  }

  String toShortString() {
    switch (this) {
      case ComplaintStatus.open:
        return 'open';
      case ComplaintStatus.inProgress:
        return 'inProgress';
      case ComplaintStatus.pendingCustomer:
        return 'pendingCustomer';
      case ComplaintStatus.escalated:
        return 'escalated';
      case ComplaintStatus.resolved:
        return 'resolved';
      case ComplaintStatus.closed:
        return 'closed';
      case ComplaintStatus.rejected:
        return 'rejected';
    }
  }

  String get displayName {
    switch (this) {
      case ComplaintStatus.open:
        return 'Open';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.pendingCustomer:
        return 'Pending Customer';
      case ComplaintStatus.escalated:
        return 'Escalated';
      case ComplaintStatus.resolved:
        return 'Resolved';
      case ComplaintStatus.closed:
        return 'Closed';
      case ComplaintStatus.rejected:
        return 'Rejected';
    }
  }

  // Which statuses can transition to which
  List<ComplaintStatus> get allowedTransitions {
    switch (this) {
      case ComplaintStatus.open:
        return [ComplaintStatus.inProgress, ComplaintStatus.rejected];
      case ComplaintStatus.inProgress:
        return [
          ComplaintStatus.pendingCustomer,
          ComplaintStatus.escalated,
          ComplaintStatus.resolved,
        ];
      case ComplaintStatus.pendingCustomer:
        return [ComplaintStatus.inProgress, ComplaintStatus.closed];
      case ComplaintStatus.escalated:
        return [ComplaintStatus.inProgress, ComplaintStatus.resolved];
      case ComplaintStatus.resolved:
        return [ComplaintStatus.closed];
      case ComplaintStatus.closed:
        return []; // Terminal state
      case ComplaintStatus.rejected:
        return []; // Terminal state
    }
  }

  bool get isTerminal =>
      this == ComplaintStatus.closed || this == ComplaintStatus.rejected;
}