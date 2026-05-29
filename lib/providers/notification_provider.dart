import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:document_management_app/models/models.dart';

class NotificationProvider with ChangeNotifier {
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  late io.Socket _socket;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  NotificationProvider() {
    _initSocket();
    fetchNotifications();
    fetchUnreadCount();
  }

  void _initSocket() {
    _socket = io.io('http://10.39.14.177:3000', io.OptionBuilder()
      .setTransports(['websocket'])
      .build());

    _socket.onConnect((_) => debugPrint('Connected to WebSocket'));
    
    _socket.on('notification', (data) {
      final notification = AppNotification.fromJson(data as Map<String, dynamic>);
      _notifications.insert(0, notification);
      _unreadCount++;
      notifyListeners();
    });
  }

  Future<void> fetchNotifications() async {
    try {
      final response = await http.get(Uri.parse('http://10.39.14.177:3000/api/notifications'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _notifications = data.map((item) => AppNotification.fromJson(item as Map<String, dynamic>)).toList();
        notifyListeners();
      }
    } catch (e) {
      // Error handling
    }
  }

  Future<void> fetchUnreadCount() async {
    try {
      final response = await http.get(Uri.parse('http://10.39.14.177:3000/api/notifications/unread-count'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        _unreadCount = data['count'];
        notifyListeners();
      }
    } catch (e) {
      // Error handling
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final response = await http.patch(Uri.parse('http://10.39.14.177:3000/api/notifications/$id/read'));
      if (response.statusCode == 200) {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1 && !_notifications[index].read) {
          _notifications[index].read = true;
          _unreadCount--;
          notifyListeners();
        }
      }
    } catch (e) {
      // Error handling
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final response = await http.patch(Uri.parse('http://10.39.14.177:3000/api/notifications/read-all'));
      if (response.statusCode == 200) {
        for (var n in _notifications) {
          n.read = true;
        }
        _unreadCount = 0;
        notifyListeners();
      }
    } catch (e) {
      // Error handling
    }
  }

  @override
  void dispose() {
    _socket.dispose();
    super.dispose();
  }
}
