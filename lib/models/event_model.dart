import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String venue;
  final DateTime eventDate;
  final String startTime;
  final String endTime;
  final int capacity;
  final String organizerId;
  final String organizerName;
  final String status; // draft | published | cancelled | completed
  final String? category;
  final String? posterUrl;
  final bool isFeatured;
  final int registeredCount;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.venue,
    required this.eventDate,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.organizerId,
    required this.organizerName,
    required this.status,
    this.category,
    this.posterUrl,
    required this.isFeatured,
    required this.registeredCount,
    required this.createdAt,
  });

  bool get isFull => registeredCount >= capacity;
  bool get isUpcoming => eventDate.isAfter(DateTime.now()) && status == 'published';

  factory EventModel.fromMap(String id, Map<String, dynamic> map) {
    return EventModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      venue: map['venue'] ?? '',
      eventDate: (map['eventDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      capacity: map['capacity'] ?? 0,
      organizerId: map['organizerId'] ?? '',
      organizerName: map['organizerName'] ?? '',
      status: map['status'] ?? 'draft',
      category: map['category'],
      posterUrl: map['posterUrl'],
      isFeatured: map['isFeatured'] ?? false,
      registeredCount: map['registeredCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'venue': venue,
      'eventDate': Timestamp.fromDate(eventDate),
      'startTime': startTime,
      'endTime': endTime,
      'capacity': capacity,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'status': status,
      'category': category,
      'posterUrl': posterUrl,
      'isFeatured': isFeatured,
      'registeredCount': registeredCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
