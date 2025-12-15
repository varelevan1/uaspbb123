class Contact {
  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? deletedAt;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.isDeleted = false,
    required this.createdAt,
    this.deletedAt,
  });

  // Convert Contact to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'isDeleted': isDeleted,
      'createdAt': createdAt.toIso8601String(),
      'deletedAt': deletedAt?.toIso8601String(),
    };
  }

  // Create Contact from Firestore document
  factory Contact.fromMap(String id, Map<String, dynamic> map) {
    return Contact(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      isDeleted: map['isDeleted'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      deletedAt: map['deletedAt'] != null ? DateTime.parse(map['deletedAt']) : null,
    );
  }

  // Create a copy with modified fields
  Contact copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? deletedAt,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
