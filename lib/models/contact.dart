import 'package:cloud_firestore/cloud_firestore.dart';

class Contact {
  final String id;
  final String name;
  final String phone;
  final String email;
  final DateTime createdAt;
  final bool favorite;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.createdAt,
    this.favorite = false,
  });

  // Convertir de Firestore a Contact
  factory Contact.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Contact(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      favorite: data['favorite'] ?? false,
    );
  }

  // Convertir de Contact a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'createdAt': createdAt,
      'favorite': favorite,
    };
  }

  // Copiar con cambios
  Contact copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    DateTime? createdAt,
    bool? favorite,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      favorite: favorite ?? this.favorite,
    );
  }
}
