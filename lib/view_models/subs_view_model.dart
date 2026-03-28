import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:jms/models/subscription_model.dart';
import 'package:jms/models/user_model.dart';
import '../services/api_service.dart';

class SubscriptionViewModel extends ChangeNotifier {
  final ApiService _mainApi =
      ApiService(baseUrl: 'https://jalmanagementsystem.com/api');

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Item> _items = [];
  List<Item> get items => _items;

  List<String> _activeSubscriptions = [];
  List<String> get activeSubscriptions => _activeSubscriptions;

  List<Subscription> _subscriptions = [];
  List<Subscription> get subscriptions => _subscriptions;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  Future<void> fetchItems(String refrelCode) async {
    try {
      final response = await _mainApi.getProducts(refrelCode);
      debugPrint('Items API response: ${response.body}');
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded['data'] != null) {
          _items = (decoded['data'] as List)
              .map((item) => Item.fromJson(item))
              .toList();
          notifyListeners();
        } else {
          debugPrint('No data key found in API response');
        }
      } else {
        debugPrint('Failed to fetch items: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching items: $e');
    }
  }

  Future<void> fetchSubscriptions(String referralCode) async {
    debugPrint('Refrel code in fetchsubs: $referralCode');
    try {
      _setLoading(true);
      final activeFrequencies =
          await _mainApi.getUserSubscriptions(referralCode);
      _activeSubscriptions = activeFrequencies;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching subscriptions: $e');
      _activeSubscriptions = [];
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchSubscriptionsDetail(int customerId) async {
    try {
      _setLoading(true);
      _errorMessage = '';
      final subscriptions = await _mainApi.getSubscriptionsDetail(customerId);
      _subscriptions = subscriptions;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching subscription details: $e');
      _errorMessage = 'Failed to load subscription details: $e';
      _subscriptions = [];
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createDailySubscription({
    required int customerId,
    required int itemId,
    required int quantity,
    required String timeStart,
    required String timeEnd,
    required String address,
    required String paymentType,
    String? notes,
  }) async {
    _setLoading(true);
    final request = SubscriptionRequest(
      customerId: customerId,
      itemId: itemId,
      buyingQuantity: quantity,
      timeStart: timeStart,
      timeEnd: timeEnd,
      address: address,
      notes: notes,
      paymentType: paymentType,
    );
    final success = await _mainApi.createDailySubscription(request);
    _setLoading(false);
    return success;
  }

  Future<bool> createWeeklySubscription({
    required int customerId,
    required int itemId,
    required int quantity,
    required String dayOfWeek,
    required String timeStart,
    required String timeEnd,
    required String address,
    required String paymentType,
    String? notes,
  }) async {
    _setLoading(true);
    final request = SubscriptionRequest(
      customerId: customerId,
      itemId: itemId,
      buyingQuantity: quantity,
      timeStart: timeStart,
      timeEnd: timeEnd,
      day_of_week: dayOfWeek,
      address: address,
      notes: notes,
      paymentType: paymentType,
    );
    debugPrint(
        'Creating weekly subscription with request: ${request.toJson()}');
    final success = await _mainApi.createWeeklySubscription(request);
    _setLoading(false);
    return success;
  }

  Future<bool> createMonthlySubscription({
    required int customerId,
    required int itemId,
    required int quantity,
    required int dayOfMonth,
    required String timeStart,
    required String timeEnd,
    required String address,
    required String paymentType,
    String? notes,
  }) async {
    _setLoading(true);
    final request = SubscriptionRequest(
      customerId: customerId,
      itemId: itemId,
      buyingQuantity: quantity,
      timeStart: timeStart,
      timeEnd: timeEnd,
      day_of_month: dayOfMonth,
      address: address,
      notes: notes,
      paymentType: paymentType,
    );
    debugPrint(
        'Creating weekly subscription with request: ${request.toJson()}');
    final success = await _mainApi.createMonthlySubscription(request);
    _setLoading(false);
    return success;
  }

  // ✅ FIX: Remove _setLoading() to prevent ListView rebuild
  Future<void> updateSubscriptionStatus(
      int subscriptionId, String newStatus, int customerId) async {
    try {
      _errorMessage = '';

      final success =
          await _mainApi.updateSubscriptionStatus(subscriptionId, newStatus);

      if (success) {
        debugPrint('🔄 Silently refreshing subscription list...');
        // ✅ Directly refresh without _setLoading (no rebuild, no loading spinner)
        final subscriptions = await _mainApi.getSubscriptionsDetail(customerId);
        _subscriptions = subscriptions;
        notifyListeners();
      } else {
        _errorMessage = 'Failed to update subscription status';
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating subscription status: $e');
      _errorMessage = 'Error updating subscription status: $e';
      notifyListeners();
    }
  }
}
