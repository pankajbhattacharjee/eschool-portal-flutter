import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String email;
  final String role;
  final String displayName;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.email,
    required this.role,
    this.displayName = '',
    this.createdAt,
  });

  bool get isTeacher => role == 'teacher';
  bool get isStudent => role == 'student';

  factory AppUser.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdAtValue = data['createdAt'];

    return AppUser(
      id: doc.id,
      email: (data['email'] ?? '') as String,
      role: (data['role'] ?? 'student') as String,
      displayName: (data['displayName'] ?? '') as String,
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'displayName': displayName,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }
}