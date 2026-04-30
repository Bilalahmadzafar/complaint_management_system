import '../core/enums/user_role.dart';

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String? houseNumber;
  final String? streetNumber;
  final String organizationCode;
  final String? avatarUrl;
  final UserRole role;
  final String organizationId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.houseNumber,
    this.streetNumber,
    required this.organizationCode,
    this.phoneNumber,
    this.avatarUrl,
    required this.role,
    required this.organizationId,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.lastLoginAt,
  });

  // ── From Firebase to Dart object ──────────────────────────────
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'],
      houseNumber: map['houseNumber'],
      streetNumber: map['streetNumber'],
      organizationCode: map['organizationCode'] ?? '',
      avatarUrl: map['avatarUrl'],
      role: UserRole.fromString(map['role'] ?? 'customer'),
      organizationId: map['organizationId'] ?? '',
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'])
          : null,
    );
  }

  // ── From Dart object to Firebase ──────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'houseNumber': houseNumber,
      'streetNumber': streetNumber,
      'organizationCode': organizationCode,
      'avatarUrl': avatarUrl,
      'role': role.toShortString(),
      'organizationId': organizationId,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }

  // ── Copy with changes ─────────────────────────────────────────
  UserModel copyWith({
    String? email,
    String? fullName,
    String? phoneNumber,
    String? houseNumber,
    String? streetNumber,
    String? organizationCode,
    String? avatarUrl,
    UserRole? role,
    bool? isActive,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      houseNumber: houseNumber ?? this.houseNumber,
      streetNumber: streetNumber ?? this.streetNumber,
      organizationCode: organizationCode ?? this.organizationCode,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      organizationId: organizationId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  // ── Getters ───────────────────────────────────────────────────
  String get initials {
    List<String> names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return fullName[0].toUpperCase();
  }

  bool get isAdmin =>
      role == UserRole.admin || role == UserRole.superAdmin;

  bool get isAgent => role == UserRole.agent;

  bool get isCustomer => role == UserRole.customer;

  @override
  String toString() => 'UserModel(id: $id, email: $email, role: $role)';
}