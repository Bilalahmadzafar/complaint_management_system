class AppStrings {
  AppStrings._();

  // ── App Info ──────────────────────────────────────────────────
  static const String appName = 'CMS Pro';
  static const String appTagline = 'Enterprise Complaint Management';
  static const String appVersion = '1.0.0';

  // ── Auth Strings ──────────────────────────────────────────────
  static const String login = 'Login';
  static const String register = 'Register';
  static const String logout = 'Logout';
  static const String email = 'Email Address';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String phoneNumber = 'Phone Number';
  static const String forgotPassword = 'Forgot Password?';
  static const String resetPassword = 'Reset Password';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String signUp = 'Sign Up';
  static const String signIn = 'Sign In';

  // ── Dashboard Strings ─────────────────────────────────────────
  static const String dashboard = 'Dashboard';
  static const String totalComplaints = 'Total Complaints';
  static const String openComplaints = 'Open';
  static const String resolvedComplaints = 'Resolved';
  static const String pendingComplaints = 'Pending';
  static const String escalatedComplaints = 'Escalated';
  static const String inProgressComplaints = 'In Progress';

  // ── Complaint Strings ─────────────────────────────────────────
  static const String complaints = 'Complaints';
  static const String newComplaint = 'New Complaint';
  static const String submitComplaint = 'Submit Complaint';
  static const String complaintTitle = 'Complaint Title';
  static const String complaintDescription = 'Description';
  static const String complaintCategory = 'Category';
  static const String complaintPriority = 'Priority';
  static const String complaintStatus = 'Status';
  static const String complaintDetails = 'Complaint Details';
  static const String assignTo = 'Assign To';
  static const String addComment = 'Add Comment';
  static const String internalNote = 'Internal Note';
  static const String publicReply = 'Public Reply';

  // ── Status Strings ────────────────────────────────────────────
  static const String statusOpen = 'Open';
  static const String statusInProgress = 'In Progress';
  static const String statusPending = 'Pending Customer';
  static const String statusResolved = 'Resolved';
  static const String statusClosed = 'Closed';
  static const String statusEscalated = 'Escalated';

  // ── Priority Strings ──────────────────────────────────────────
  static const String priorityLow = 'Low';
  static const String priorityMedium = 'Medium';
  static const String priorityHigh = 'High';
  static const String priorityCritical = 'Critical';

  // ── Role Strings ──────────────────────────────────────────────
  static const String roleSuperAdmin = 'Super Admin';
  static const String roleAdmin = 'Admin';
  static const String roleAgent = 'Agent';
  static const String roleCustomer = 'Customer';

  // ── Error Strings ─────────────────────────────────────────────
  static const String errorGeneral = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'No internet connection.';
  static const String errorInvalidEmail = 'Please enter a valid email address.';
  static const String errorWeakPassword = 'Password must be at least 8 characters.';
  static const String errorPasswordMismatch = 'Passwords do not match.';
  static const String errorEmptyField = 'This field cannot be empty.';
  static const String errorUnauthorized = 'You are not authorized to perform this action.';

  // ── Success Strings ───────────────────────────────────────────
  static const String successComplaintSubmitted = 'Complaint submitted successfully!';
  static const String successComplaintUpdated = 'Complaint updated successfully!';
  static const String successProfileUpdated = 'Profile updated successfully!';
  static const String successPasswordReset = 'Password reset email sent!';

  // ── Navigation Strings ────────────────────────────────────────
  static const String home = 'Home';
  static const String profile = 'Profile';
  static const String notifications = 'Notifications';
  static const String settings = 'Settings';
  static const String users = 'Users';
  static const String analytics = 'Analytics';
  static const String reports = 'Reports';
}