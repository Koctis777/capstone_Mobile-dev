import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationModel {
  final String id;
  final String eventId;
  final String eventTitle;
  final String userId;
  final String status; // registered | attended | cancelled
  final DateTime registeredAt;
  final String? qrCode;

  RegistrationModel({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.userId,
    required this.status,
    required this.registeredAt,
    this.qrCode,
  });

  factory RegistrationModel.fromMap(String id, Map<String, dynamic> map) {
    return RegistrationModel(
      id: id,
      eventId: map['eventId'] ?? '',
      eventTitle: map['eventTitle'] ?? '',
      userId: map['userId'] ?? '',
      status: map['status'] ?? 'registered',
      registeredAt: (map['registeredAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      qrCode: map['qrCode'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'eventTitle': eventTitle,
      'userId': userId,
      'status': status,
      'registeredAt': Timestamp.fromDate(registeredAt),
      'qrCode': qrCode,
    };
  }
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String type; // new_event | reminder | system | welcome
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return NotificationModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? 'system',
      isRead: map['isRead'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
