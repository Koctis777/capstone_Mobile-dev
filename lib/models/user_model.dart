import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String studentId;
  final String role; // student | organizer | admin
  final String? course;
  final String? section;
  final bool isActive;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.studentId,
    required this.role,
    this.course,
    this.section,
    required this.isActive,
    required this.createdAt,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      studentId: map['studentId'] ?? '',
      role: map['role'] ?? 'student',
      course: map['course'],
      section: map['section'],
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'studentId': studentId,
      'role': role,
      'course': course,
      'section': section,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? name,
    String? course,
    String? section,
    bool? isActive,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      studentId: studentId,
      role: role,
      course: course ?? this.course,
      section: section ?? this.section,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
