import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jms/models/chat_model.dart';
import 'package:jms/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatViewModel extends ChangeNotifier {
  final ApiService _apiService =
      ApiService(baseUrl: 'https://jalmanagementsystem.com/api');
  final ImagePicker _picker = ImagePicker();

  List<Message> _messages = [];
  List<Message> get messages => _messages;

  File? _selectedImage;
  File? get selectedImage => _selectedImage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _timer;
  bool _isFetching = false;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  bool _isChatScreenVisible = false;

  // 🔹 Helper for key naming per customer
  String _lastSeenMessageKey(int customerId) => 'last_seen_msg_$customerId';

  // 🟢 Start periodic polling
  void startPolling(int customerId,
      {Duration interval = const Duration(seconds: 2)}) {
    stopPolling();
    fetchMessages(customerId);
    _timer = Timer.periodic(interval, (_) async {
      await fetchMessages(customerId);
    });
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  // 🟣 Fetch messages & track unread
  Future<void> fetchMessages(int customerId) async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      final fetchedMessages = await _apiService.fetchMessages(customerId);
      final prefs = await SharedPreferences.getInstance();

      final lastSeenString = prefs.getString(_lastSeenMessageKey(customerId));
      DateTime? lastSeenTime =
          lastSeenString != null && lastSeenString.isNotEmpty
              ? DateTime.tryParse(lastSeenString)
              : null;

      if (!_isChatScreenVisible &&
          fetchedMessages.isNotEmpty &&
          lastSeenTime != null) {
        // Count only staff messages newer than last seen
        final newMessages = fetchedMessages.where((msg) {
          return msg.staffMessage != null &&
              msg.staffMessage!.isNotEmpty &&
              msg.timestamp != null &&
              msg.timestamp!.isAfter(lastSeenTime);
        }).toList();

        if (newMessages.isNotEmpty) {
          _unreadCount += newMessages.length;
          notifyListeners();
        }
      }

      // Update stored last message if new messages exist
      if (fetchedMessages.isNotEmpty) {
        final newest = fetchedMessages.last.timestamp;
        if (newest != null) {
          await prefs.setString(
              _lastSeenMessageKey(customerId), newest.toIso8601String());
        }
      }

      // Update UI if message list changed
      if (fetchedMessages.length != _messages.length ||
          !_listsEqual(fetchedMessages, _messages)) {
        _messages = fetchedMessages;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _isFetching = false;
    }
  }

  bool _listsEqual(List<Message> a, List<Message> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].customerMessage != b[i].customerMessage ||
          a[i].staffMessage != b[i].staffMessage ||
          a[i].file != b[i].file) {
        return false;
      }
    }
    return true;
  }

  // 🟢 Mark as read
  Future<void> markAsRead(int customerId) async {
    _unreadCount = 0;
    _isChatScreenVisible = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    if (_messages.isNotEmpty) {
      final last = _messages.last.timestamp;
      if (last != null) {
        await prefs.setString(
            _lastSeenMessageKey(customerId), last.toIso8601String());
      }
    }
  }

  void setChatScreenVisible(bool visible, int customerId) {
    _isChatScreenVisible = visible;
    if (visible) {
      markAsRead(customerId);
    }
  }

  // 🟢 Image handling
  Future<void> pickImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 600,
    );
    if (pickedFile != null) {
      _selectedImage = File(pickedFile.path);
      notifyListeners();
    }
  }

  void clearSelectedImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // 🟢 Sending message
  Future<bool> sendMessage(
      int customerId, String referralCode, String message) async {
    if (message.isEmpty && _selectedImage == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _apiService.sendMessage(
          customerId, referralCode, message, _selectedImage);
      if (success) {
        await fetchMessages(customerId);
        _selectedImage = null;
        notifyListeners();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
