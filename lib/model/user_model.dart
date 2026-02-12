import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String? id;
  final DocumentReference? reference;
  final String fcmToken;
  final String email;
  final Map<String, dynamic> order;

  const UserModel({
    this.id,
    this.reference,
    required this.fcmToken,
    required this.email,
    required this.order,
  });

  UserModel copyWith({
    String? id,
    DocumentReference? reference,
    String? fcmToken,
    String? email,
    Map<String, dynamic>? order,
  }) {
    return UserModel(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      fcmToken: fcmToken ?? this.fcmToken,
      email: email ?? this.email,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reference': reference,
      'fcmToken': fcmToken,
      'email': email,
      'order': order,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']??"",
      reference: map['reference'] != null ? map['reference'] : null,
      fcmToken: map['fcmToken'] ?? "",
      email: map['email'] ?? "",
      order: Map<String, dynamic>.from(map['order'] ?? {}),
    );
  }
}
