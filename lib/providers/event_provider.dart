import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../models/registration_model.dart';
import '../services/event_service.dart';

enum EventStatus { initial, loading, loaded, error }

class EventProvider extends ChangeNotifier {
  final EventService _eventService = EventService();

  EventStatus _status = EventStatus.initial;
  List<EventModel> _events = [];
  List<RegistrationModel> _myRegistrations = [];
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = '';

  EventStatus get status => _status;
  List<EventModel> get events => _events;
  List<RegistrationModel> get myRegistrations => _myRegistrations;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<EventModel> get filteredEvents {
    var list = _events;
    if (_selectedCategory.isNotEmpty) {
      list = list.where((e) => e.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final lower = _searchQuery.toLowerCase();
      list = list.where((e) =>
        e.title.toLowerCase().contains(lower) ||
        e.venue.toLowerCase().contains(lower) ||
        (e.category?.toLowerCase().contains(lower) ?? false)
      ).toList();
    }
    return list;
  }

  // Real-time stream listener handle
  Stream<List<EventModel>> get upcomingEventsStream =>
      _eventService.upcomingEventsStream();

  Stream<List<EventModel>> organizerEventsStream(String organizerId) =>
      _eventService.organizerEventsStream(organizerId);

  Stream<List<RegistrationModel>> userRegistrationsStream(String userId) =>
      _eventService.userRegistrationsStream(userId);

  Future<void> loadEvents() async {
    _status = EventStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await _eventService.getUpcomingEvents();
      _status = EventStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = EventStatus.error;
    }
    notifyListeners();
  }

  Future<EventModel?> getEvent(String id) async {
    return await _eventService.getEvent(id);
  }

  Future<bool> createEvent({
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
  }) async {
    _errorMessage = null;
    try {
      await _eventService.createEvent(
        title: title,
        description: description,
        venue: venue,
        eventDate: eventDate,
        startTime: startTime,
        endTime: endTime,
        capacity: capacity,
        organizerId: organizerId,
        organizerName: organizerName,
        category: category,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEvent({
    required String eventId,
    required String title,
    required String description,
    required String venue,
    required DateTime eventDate,
    required String startTime,
    required String endTime,
    required int capacity,
    String? category,
  }) async {
    _errorMessage = null;
    try {
      await _eventService.updateEvent(
        eventId: eventId,
        title: title,
        description: description,
        venue: venue,
        eventDate: eventDate,
        startTime: startTime,
        endTime: endTime,
        capacity: capacity,
        category: category,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEvent(String eventId) async {
    _errorMessage = null;
    try {
      await _eventService.deleteEvent(eventId);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerForEvent({
    required String eventId,
    required String eventTitle,
    required String userId,
  }) async {
    _errorMessage = null;
    try {
      await _eventService.registerForEvent(
        eventId: eventId,
        eventTitle: eventTitle,
        userId: userId,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelRegistration(String registrationId, String eventId) async {
    _errorMessage = null;
    try {
      await _eventService.cancelRegistration(registrationId, eventId);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = '';
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
