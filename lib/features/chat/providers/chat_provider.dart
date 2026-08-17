import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart' hide Message;
import 'package:education_group_chat/features/chat/models/message_model.dart';
import 'package:education_group_chat/main.dart'; // To access flutterLocalNotificationsPlugin

class ChatProvider extends ChangeNotifier {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child('messages');
  final DatabaseReference _usersRef = FirebaseDatabase.instance.ref().child('users');
  List<Message> _messages = [];
  Map<String, Map<String, dynamic>> _userPresence = {};
  int _unreadCount = 0;
  bool _isChatActive = false;
  
  int _previousMessageCount = 0;
  int _lastSeenMessageCount = 0;
  bool _isFirstLoad = true;
  Timer? _cleanupTimer;

  List<Message> get messages => _messages;
  Map<String, Map<String, dynamic>> get userPresence => _userPresence;
  int get unreadCount => _unreadCount;

  void setChatActive(bool isActive) async {
    _isChatActive = isActive;
    if (isActive) {
      _unreadCount = 0;
      _lastSeenMessageCount = _messages.length;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_seen_message_count', _lastSeenMessageCount);
    }
  }

  List<String> _deletedForMeIds = [];

  ChatProvider() {
    _initPrefsAndListen();
    _startCleanupTimer();
  }

  Future<void> deleteMessageForMe(String messageId) async {
    final prefs = await SharedPreferences.getInstance();
    _deletedForMeIds.add(messageId);
    await prefs.setStringList('deleted_messages', _deletedForMeIds);
    _messages.removeWhere((msg) => msg.id == messageId);
    notifyListeners();
  }

  void _startCleanupTimer() {
    _cleanupTimer = Timer.periodic(const Duration(seconds: 30), (timer) async {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final prefs = await SharedPreferences.getInstance();
      final isAutoDeleteEnabled = prefs.getBool('is_auto_delete_enabled') ?? false;
      final autoDeleteMinutes = prefs.getInt('auto_delete_minutes') ?? 5;

      if (isAutoDeleteEnabled) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final expiryTime = now - (autoDeleteMinutes * 60 * 1000);

        for (var message in _messages) {
          if (message.timestamp < expiryTime) {
            await _dbRef.child(message.id).remove();
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _cleanupTimer?.cancel();
    super.dispose();
  }

  Future<void> _initPrefsAndListen() async {
    final prefs = await SharedPreferences.getInstance();
    _lastSeenMessageCount = prefs.getInt('last_seen_message_count') ?? 0;
    _deletedForMeIds = prefs.getStringList('deleted_messages') ?? [];

    _dbRef.orderByChild('timestamp').onValue.listen((event) async {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        List<Message> loadedMessages = [];
        data.forEach((key, value) {
          loadedMessages.add(Message.fromMap(value, key));
        });
        loadedMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        _messages = loadedMessages.where((msg) => !_deletedForMeIds.contains(msg.id)).toList();
        
        if (_isFirstLoad) {
          _isFirstLoad = false;
          _previousMessageCount = loadedMessages.length;
          
          if (!_isChatActive) {
            _unreadCount = loadedMessages.length - _lastSeenMessageCount;
            if (_unreadCount < 0) _unreadCount = 0;
          } else {
            _lastSeenMessageCount = loadedMessages.length;
            await prefs.setInt('last_seen_message_count', _lastSeenMessageCount);
          }
        } else {
          if (loadedMessages.length > _previousMessageCount) {
            final lastMessage = loadedMessages.last;
            final currentUser = FirebaseAuth.instance.currentUser;
            
            if (currentUser != null && lastMessage.senderId != currentUser.uid) {
              if (!_isChatActive) {
                _unreadCount = loadedMessages.length - _lastSeenMessageCount;
                if (_unreadCount < 0) _unreadCount = 0;
              } else {
                 _lastSeenMessageCount = loadedMessages.length;
                 await prefs.setInt('last_seen_message_count', _lastSeenMessageCount);
              }
              
              final soundEnabled = prefs.getBool('notifications_enabled') ?? true;
              if (soundEnabled) {
                FlutterRingtonePlayer().playNotification();
                
                if (!_isChatActive) {
                  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
                    'group_chat_channel',
                    'Group Chat Notifications',
                    channelDescription: 'Notifications for new group messages',
                    importance: Importance.max,
                    priority: Priority.high,
                    showWhen: true,
                  );
                  const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
                  await flutterLocalNotificationsPlugin.show(
                    id: lastMessage.timestamp.hashCode,
                    title: 'New Message in SSC Batch',
                    body: lastMessage.text,
                    notificationDetails: platformDetails,
                  );
                }
              }
            } else if (currentUser != null && lastMessage.senderId == currentUser.uid) {
              if (_isChatActive) {
                 _lastSeenMessageCount = loadedMessages.length;
                 await prefs.setInt('last_seen_message_count', _lastSeenMessageCount);
              }
            }
          }
          _previousMessageCount = loadedMessages.length;
        }
      } else {
        _messages = [];
        _previousMessageCount = 0;
        _unreadCount = 0;
      }
      notifyListeners();
    });

    _usersRef.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        Map<String, Map<String, dynamic>> presences = {};
        data.forEach((key, value) {
          presences[key.toString()] = Map<String, dynamic>.from(value);
        });
        _userPresence = presences;
        notifyListeners();
      }
    });
  }

  Future<void> sendMessage(String senderId, String text) async {
    if (text.trim().isEmpty) return;
    
    final newMessageRef = _dbRef.push();
    await newMessageRef.set({
      'senderId': senderId,
      'text': text,
      'timestamp': ServerValue.timestamp,
      'isSeen': false,
    });
  }

  Future<void> deleteMessage(String messageId) async {
    await _dbRef.child(messageId).remove();
  }

  Future<void> updateMessage(String messageId, String newText) async {
    await _dbRef.child(messageId).update({'text': newText});
  }

  Future<void> markMessageAsSeen(String messageId) async {
    await _dbRef.child(messageId).update({'isSeen': true});
  }

  Future<void> clearAllMessages() async {
    await _dbRef.remove();
  }
}
