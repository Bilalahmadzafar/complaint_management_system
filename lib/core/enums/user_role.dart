enum UserRole {
  superAdmin,
  admin,
  manager,
  agent,
  customer;

  static UserRole fromString(String value) {
    switch (value) {
      case 'superAdmin':
        return UserRole.superAdmin;
      case 'admin':
        return UserRole.admin;
      case 'manager':
        return UserRole.manager;
      case 'agent':
        return UserRole.agent;
      default:
        return UserRole.customer;
    }
  }

  String toShortString() {
    switch (this) {
      case UserRole.superAdmin:
        return 'superAdmin';
      case UserRole.admin:
        return 'admin';
      case UserRole.manager:
        return 'manager';
      case UserRole.agent:
        return 'agent';
      case UserRole.customer:
        return 'customer';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.admin:
        return 'Administrator';
      case UserRole.manager:
        return 'Manager';
      case UserRole.agent:
        return 'Support Agent';
      case UserRole.customer:
        return 'Resident';
    }
  }
}