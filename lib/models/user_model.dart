import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String uid;
  String name;
  String email;
  String phone;
  String role;
  DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.createdAt,
  });

  // Data ko Firestore friendly format me convert karo
  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "name": name,
      "email": email,
      "phone": phone,
      "role": role,
      "createdAt": createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  // Firestore se data fetch karne ke liye
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map["uid"] ?? "",
      name: map["name"] ?? "",
      email: map["email"] ?? "",
      phone: map["phone"] ?? "",
      role: map["role"] ?? "User",
      createdAt: (map["createdAt"] as Timestamp?)?.toDate(),
    );
  }
}
