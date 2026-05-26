import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../models/registration_model.dart';
import 'package:uuid/uuid.dart';

class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // ── REAL-TIME UPCOMING EVENTS (StreamBuilder) ─────────────────────────────
  Stream<List<EventModel>> upcomingEventsStream() {
    return _db
        .collection('events')
        .where('status', isEqualTo: 'published')
        .where('eventDate', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
        .orderBy('eventDate')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => EventModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  // ── FETCH ALL PUBLISHED EVENTS (one-time) ─────────────────────────────────
  Future<List<EventModel>> getUpcomingEvents({String? category, String? search}) async {
    Query query = _db
        .collection('events')
        .where('status', isEqualTo: 'published')
        .where('eventDate', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
        .orderBy('eventDate');

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    final snap = await query.get();
    var events = snap.docs.map((doc) => EventModel.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();

    if (search != null && search.isNotEmpty) {
      final lower = search.toLowerCase();
      events = events.where((e) =>
        e.title.toLowerCase().contains(lower) ||
        e.venue.toLowerCase().contains(lower) ||
        (e.category?.toLowerCase().contains(lower) ?? false)
      ).toList();
    }

    return events;
  }

  // ── GET SINGLE EVENT ──────────────────────────────────────────────────────
  Future<EventModel?> getEvent(String id) async {
    final doc = await _db.collection('events').doc(id).get();
    if (!doc.exists) return null;
    return EventModel.fromMap(doc.id, doc.data()!);
  }

  // ── CREATE EVENT ──────────────────────────────────────────────────────────
  Future<EventModel> createEvent({
    required String title,
    required String description,
    required String venue,
    required DateTime eventDate,
    required String startTime,
    required String endTime,
    required int capacity,
    required String organizerId,
    required String organizerName,
    String? category,
    String? posterUrl,
    bool isFeatured = false,
  }) async {
    if (title.trim().isEmpty) throw Exception('Title is required.');
    if (venue.trim().isEmpty) throw Exception('Venue is required.');
    if (capacity < 1) throw Exception('Capacity must be at least 1.');
    if (eventDate.isBefore(DateTime.now())) throw Exception('Event date must be in the future.');

    final data = {
      'title': title.trim(),
      'description': description.trim(),
      'venue': venue.trim(),
      'eventDate': Timestamp.fromDate(eventDate),
      'startTime': startTime,
      'endTime': endTime,
      'capacity': capacity,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'status': 'published',
      'category': category,
      'posterUrl': posterUrl,
      'isFeatured': isFeatured,
      'registeredCount': 0,
      'createdAt': Timestamp.now(),
    };

    final doc = await _db.collection('events').add(data);
    return EventModel.fromMap(doc.id, data);
  }

  // ── UPDATE EVENT ──────────────────────────────────────────────────────────
  Future<void> updateEvent({
    required String eventId,
    required String title,
    required String description,
    required String venue,
    required DateTime eventDate,
    required String startTime,
    required String endTime,
    required int capacity,
    String? category,
    String? status,
  }) async {
    if (title.trim().isEmpty) throw Exception('Title is required.');
    if (venue.trim().isEmpty) throw Exception('Venue is required.');

    await _db.collection('events').doc(eventId).update({
      'title': title.trim(),
      'description': description.trim(),
      'venue': venue.trim(),
      'eventDate': Timestamp.fromDate(eventDate),
      'startTime': startTime,
      'endTime': endTime,
      'capacity': capacity,
      'category': category,
      if (status != null) 'status': status,
    });
  }

  // ── DELETE EVENT ──────────────────────────────────────────────────────────
  Future<void> deleteEvent(String eventId) async {
    await _db.collection('events').doc(eventId).delete();
  }

  // ── REGISTER FOR EVENT ────────────────────────────────────────────────────
  Future<RegistrationModel> registerForEvent({
    required String eventId,
    required String eventTitle,
    required String userId,
  }) async {
    // Check if already registered
    final existing = await _db
        .collection('registrations')
        .where('eventId', isEqualTo: eventId)
        .where('userId', isEqualTo: userId)
        .where('status', isNotEqualTo: 'cancelled')
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) throw Exception('You are already registered for this event.');

    // Check capacity
    final event = await getEvent(eventId);
    if (event == null) throw Exception('Event not found.');
    if (event.isFull) throw Exception('This event is already full.');

    final qrCode = _uuid.v4();

    final reg = {
      'eventId': eventId,
      'eventTitle': eventTitle,
      'userId': userId,
      'status': 'registered',
      'registeredAt': Timestamp.now(),
      'qrCode': qrCode,
    };

    final doc = await _db.collection('registrations').add(reg);

    // Increment counter atomically
    await _db.collection('events').doc(eventId).update({
      'registeredCount': FieldValue.increment(1),
    });

    return RegistrationModel.fromMap(doc.id, reg);
  }

  // ── CANCEL REGISTRATION ───────────────────────────────────────────────────
  Future<void> cancelRegistration(String registrationId, String eventId) async {
    await _db.collection('registrations').doc(registrationId).update({
      'status': 'cancelled',
    });
    await _db.collection('events').doc(eventId).update({
      'registeredCount': FieldValue.increment(-1),
    });
  }

  // ── GET USER REGISTRATIONS (real-time) ────────────────────────────────────
  Stream<List<RegistrationModel>> userRegistrationsStream(String userId) {
    return _db
        .collection('registrations')
        .where('userId', isEqualTo: userId)
        .where('status', isNotEqualTo: 'cancelled')
        .orderBy('registeredAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => RegistrationModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  // ── GET ORGANIZER EVENTS ──────────────────────────────────────────────────
  Stream<List<EventModel>> organizerEventsStream(String organizerId) {
    return _db
        .collection('events')
        .where('organizerId', isEqualTo: organizerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => EventModel.fromMap(doc.id, doc.data()))
            .toList());
  }
}
