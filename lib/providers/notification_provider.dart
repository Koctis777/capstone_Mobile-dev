import 'package:flutter/foundation.dart';
import '../models/registration_model.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  String? _errorMessage;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  String? get errorMessage => _errorMessage;

  Stream<List<NotificationModel>> notificationsStream(String userId) =>
      _service.notificationsStream(userId);

  void updateNotifications(List<NotificationModel> notifications) {
    _notifications = notifications;
    _unreadCount = notifications.where((n) => !n.isRead).length;
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _service.markAsRead(notificationId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      await _service.markAllAsRead(userId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
