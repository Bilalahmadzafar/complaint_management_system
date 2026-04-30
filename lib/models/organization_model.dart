class OrganizationModel {
  final String id;
  final String name;
  final String slug;
  final String? logoUrl;
  final String timezone;
  final String planType;
  final bool isActive;
  final String adminEmail;
  final String? address;
  final String? phone;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrganizationModel({
    required this.id,
    required this.name,
    required this.slug,
    this.logoUrl,
    required this.timezone,
    required this.planType,
    required this.isActive,
    required this.adminEmail,
    this.address,
    this.phone,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrganizationModel.fromMap(Map<String, dynamic> map, String id) {
    return OrganizationModel(
      id: id,
      name: map['name'] ?? '',
      slug: map['slug'] ?? '',
      logoUrl: map['logoUrl'],
      timezone: map['timezone'] ?? 'Asia/Karachi',
      planType: map['planType'] ?? 'free',
      isActive: map['isActive'] ?? true,
      adminEmail: map['adminEmail'] ?? '',
      address: map['address'],
      phone: map['phone'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'logoUrl': logoUrl,
      'timezone': timezone,
      'planType': planType,
      'isActive': isActive,
      'adminEmail': adminEmail,
      'address': address,
      'phone': phone,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  OrganizationModel copyWith({
    String? name,
    String? logoUrl,
    String? address,
    String? phone,
    bool? isActive,
    String? planType,
  }) {
    return OrganizationModel(
      id: id,
      name: name ?? this.name,
      slug: slug,
      logoUrl: logoUrl ?? this.logoUrl,
      timezone: timezone,
      planType: planType ?? this.planType,
      isActive: isActive ?? this.isActive,
      adminEmail: adminEmail,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}