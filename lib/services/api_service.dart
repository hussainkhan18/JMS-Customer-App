import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:jms/helper/app_exceptions.dart';
import 'package:jms/models/chat_model.dart';
import 'package:jms/models/help_video_model.dart';
import 'package:jms/models/subscription_model.dart';
import 'package:latlong2/latlong.dart';

class ApiService {
  final String baseUrl;
  static const Duration _timeout = Duration(seconds: 15);

  ApiService({required this.baseUrl});

  /// Helper method to handle network errors gracefully
  String _handleNetworkError(dynamic error) {
    if (error is SocketException) {
      return 'Network error. Please check your internet connection.';
    } else if (error is TimeoutException) {
      return 'Request timed out. Please try again.';
    } else if (error is http.ClientException) {
      return 'Connection error. Please try again.';
    }
    return getErrorMessage(error);
  }

  Future<http.Response> addSale(Map<String, dynamic> orderData) async {
    final url = Uri.parse('$baseUrl/add_sale');
    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(orderData),
          )
          .timeout(_timeout);
      return response;
    } on SocketException catch (e) {
      debugPrint('Socket error in addSale: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in addSale: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in addSale: $e');
      throw AppException(
        message: getErrorMessage(e),
        code: 'ADD_SALE_ERROR',
        originalError: e,
      );
    }
  }

  Future<http.Response> getProducts(String refrelCode) async {
    final url = Uri.parse('$baseUrl/items/$refrelCode');
    try {
      final response = await http.get(url,
          headers: {'Content-Type': 'application/json'}).timeout(_timeout);
      debugPrint('Products response: ${response.body}');
      return response;
    } on SocketException catch (e) {
      debugPrint('Socket error in getProducts: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getProducts: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getProducts: $e');
      throw AppException(
        message: getErrorMessage(e),
        code: 'GET_PRODUCTS_ERROR',
        originalError: e,
      );
    }
  }

  Future<http.Response> getBanners(String refrelCode) async {
    final url = Uri.parse('$baseUrl/banners/$refrelCode');
    try {
      final response = await http.get(url,
          headers: {'Content-Type': 'application/json'}).timeout(_timeout);
      return response;
    } on SocketException catch (e) {
      debugPrint('Socket error in getBanners: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getBanners: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getBanners: $e');
      throw AppException(
        message: getErrorMessage(e),
        code: 'GET_BANNERS_ERROR',
        originalError: e,
      );
    }
  }

  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.get(url,
          headers: {'Content-Type': 'application/json'}).timeout(_timeout);
      return response;
    } on SocketException catch (e) {
      debugPrint('Socket error in get: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in get: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in get: $e');
      throw AppException(
        message: getErrorMessage(e),
        code: 'GET_ERROR',
        originalError: e,
      );
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .post(url,
              headers: {'Content-Type': 'application/json'},
              body: json.encode(data))
          .timeout(_timeout);
      return response;
    } on SocketException catch (e) {
      debugPrint('Socket error in post: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in post: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in post: $e');
      throw AppException(
        message: getErrorMessage(e),
        code: 'POST_ERROR',
        originalError: e,
      );
    }
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .put(url,
              headers: {'Content-Type': 'application/json'},
              body: json.encode(data))
          .timeout(_timeout);
      return response;
    } on SocketException catch (e) {
      debugPrint('Socket error in put: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in put: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in put: $e');
      throw AppException(
        message: getErrorMessage(e),
        code: 'PUT_ERROR',
        originalError: e,
      );
    }
  }

  // ✅ JAL Card API Method
  Future<Map<String, dynamic>> getJalCard(int customerId) async {
    final url = Uri.parse('$baseUrl/jal-card/$customerId');
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      debugPrint('JAL Card response: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body);
      } else if (response.statusCode == 404) {
        throw AppException(
          message: 'JAL card not found.',
          code: 'NOT_FOUND',
        );
      } else {
        throw AppException(
          message: 'Failed to load JAL card.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in getJalCard: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getJalCard: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getJalCard: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'JAL_CARD_ERROR',
        originalError: e,
      );
    }
  }

  Future<List<Subscription>> getSubscriptionsDetail(int customerId) async {
    final url = Uri.parse('$baseUrl/subscriptions/customer/$customerId');
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      debugPrint('Subscriptions detail response: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['subscriptions'] != null) {
          try {
            return (data['subscriptions'] as List)
                .map((sub) => Subscription.fromJson(sub))
                .toList();
          } catch (e) {
            debugPrint('Error parsing subscription data: $e');
            debugPrint('Raw subscription data: ${data['subscriptions']}');
            throw AppException(
              message: 'Error processing subscription data: $e',
              code: 'SUBSCRIPTION_PARSE_ERROR',
              originalError: e,
            );
          }
        } else {
          throw AppException(
            message: data['message'] ?? 'Failed to fetch subscription details.',
            code: 'SUBSCRIPTION_DETAIL_ERROR',
          );
        }
      } else {
        throw AppException(
          message: 'Failed to load subscription details.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in getSubscriptionsDetail: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getSubscriptionsDetail: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getSubscriptionsDetail: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'SUBSCRIPTION_DETAIL_ERROR',
        originalError: e,
      );
    }
  }

  Future<http.Response> getZonesByReferralCode(String referralCode) async {
    final uri = Uri.parse(
      '$baseUrl/zones/by-refrel-code?refrel_code=${Uri.encodeComponent(referralCode)}',
    );
    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'}).timeout(_timeout);
      return response;
    } on SocketException catch (e) {
      debugPrint('Socket error in getZonesByReferralCode: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getZonesByReferralCode: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getZonesByReferralCode: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'ZONES_ERROR',
        originalError: e,
      );
    }
  }

  Future<List<String>> getUserSubscriptions(String referralCode) async {
    final url =
        Uri.parse('$baseUrl/user-subscriptions?referral_code=$referralCode');
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      debugPrint('Subscriptions response: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['subscriptions'] != null) {
          List<String> activeFrequencies = [];
          final Map<int, String> idToFrequency = {
            4: 'daily',
            5: 'weekly',
            6: 'monthly',
          };
          debugPrint('Subscriptions data: $data');
          for (var sub in data['subscriptions']) {
            if (sub['status'] == 'active') {
              int subDataId = sub['subscription_data_id'];
              String? frequency = idToFrequency[subDataId];
              if (frequency != null && !activeFrequencies.contains(frequency)) {
                activeFrequencies.add(frequency.capitalize());
              }
            }
          }
          return activeFrequencies;
        } else {
          throw AppException(
            message: data['message'] ?? 'Failed to fetch subscriptions.',
            code: 'SUBSCRIPTION_ERROR',
          );
        }
      } else {
        throw AppException(
          message: 'Failed to load subscriptions.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in getUserSubscriptions: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getUserSubscriptions: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Referral code in API service: $referralCode');
      debugPrint('Error in getUserSubscriptions: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'USER_SUBSCRIPTIONS_ERROR',
        originalError: e,
      );
    }
  }

  Future<List<dynamic>> getOrders(String userId) async {
    final url = Uri.parse('$baseUrl/api/get_order/$userId');
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return data['data'] as List<dynamic>;
      } else if (response.statusCode == 404) {
        throw AppException(
          message: 'No orders found.',
          code: 'NOT_FOUND',
        );
      } else {
        throw AppException(
          message: 'Failed to load orders.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in getOrders: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getOrders: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getOrders: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'ORDERS_ERROR',
        originalError: e,
      );
    }
  }

  Future<Map<String, dynamic>?> getRiderLocation(int orderId) async {
    final url =
        Uri.parse('https://jalmanagementsystem.com/api/get-location/$orderId');
    try {
      final response = await http.get(url).timeout(_timeout);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        // Check if location data is available
        if (jsonData["success"] == true && jsonData["data"] != null) {
          final Map<String, dynamic> data =
              jsonData["data"] as Map<String, dynamic>;

          final double riderLat =
              double.tryParse(data["latitude"].toString()) ?? 0.0;
          final double riderLng =
              double.tryParse(data["longitude"].toString()) ?? 0.0;
          final String destinationAddress = data["address"] ?? "Unknown";

          final LatLng? destinationCoords =
              await _getLatLngFromAddress(destinationAddress);

          return {
            "order_id": data["order_id"],
            "rider_latitude": riderLat,
            "rider_longitude": riderLng,
            "destination_address": destinationAddress,
            "destination_latitude": destinationCoords?.latitude,
            "destination_longitude": destinationCoords?.longitude,
            "updated_at": data["updated_at"],
          };
        } else {
          // Rider location not available yet (normal state - rider not assigned)
          debugPrint('Rider location not yet available for order $orderId');
          return null;
        }
      } else if (response.statusCode == 404) {
        // Order or location not found
        debugPrint('Order or location not found (404) for order $orderId');
        return null;
      } else {
        throw AppException(
          message: 'Unable to fetch rider location. Please try again.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in getRiderLocation: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getRiderLocation: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getRiderLocation: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'RIDER_LOCATION_ERROR',
        originalError: e,
      );
    }
  }

  Future<LatLng?> _getLatLngFromAddress(String address) async {
    try {
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=$address, Karachi, Pakistan&format=json&limit=1');
      final response = await http.get(url, headers: {
        'User-Agent': 'JMSApp/1.0 (contact@jalmanagementsystem.com)'
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final lat = double.parse(data[0]['lat']);
          final lon = double.parse(data[0]['lon']);
          return LatLng(lat, lon);
        }
      }
    } catch (e) {
      print('Error geocoding address: $e');
    }
    return null;
  }

  Future<List<Message>> fetchMessages(int userId) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/customer/chat/$userId'))
          .timeout(_timeout);
      if (response.statusCode == 200) {
        List<dynamic> responseBody = json.decode(response.body);
        return responseBody.map((json) => Message.fromJson(json)).toList();
      } else {
        throw AppException(
          message: 'Failed to fetch messages.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in fetchMessages: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in fetchMessages: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in fetchMessages: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'FETCH_MESSAGES_ERROR',
        originalError: e,
      );
    }
  }

  Future<bool> sendMessage(
      int customerId, String referralCode, String message, File? file) async {
    try {
      var uri = Uri.parse('$baseUrl/customer/chat/send');
      var request = http.MultipartRequest('POST', uri);

      request.fields['referral_code'] = referralCode;
      request.fields['customer_id'] = customerId.toString();
      // ✅ FIX 1: Sirf image ho aur message empty ho tab bhi empty string bhejo
      request.fields['customer_message'] = message.isEmpty ? ' ' : message;
      if (file != null) {
        request.files.add(
          await http.MultipartFile.fromPath('file', file.path),
        );
      }

      var response = await request.send().timeout(_timeout);
      var responseBody = await response.stream.bytesToString();

      debugPrint(
          'Send message response: ${response.statusCode} - $responseBody');

      var decodedResponse = json.decode(responseBody);

      // ✅ FIX 2: 200 aur 201 dono success hain
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          decodedResponse['success'] == true) {
        debugPrint('Message sent successfully');
        return true;
      } else if (response.statusCode == 422) {
        final errors = decodedResponse['errors'];
        String errorMsg = 'Validation failed: ';
        if (errors is Map) {
          errorMsg += errors.values.expand((e) => (e as List)).join(', ');
        } else {
          errorMsg += decodedResponse['message'] ?? 'Validation error';
        }
        debugPrint('Validation error: $errorMsg');
        throw AppException(
          message: errorMsg,
          code: 'VALIDATION_ERROR',
        );
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        debugPrint('Unauthorized: ${response.statusCode}');
        throw AppException(
          message: 'Unauthorized. Please login again.',
          code: 'UNAUTHORIZED',
        );
      } else if (response.statusCode >= 500) {
        debugPrint('Server error: ${response.statusCode}');
        throw AppException(
          message: 'Server error. Please try again later.',
          code: 'SERVER_ERROR',
        );
      } else {
        debugPrint(
            'Send message failed: ${response.statusCode}, $responseBody');

        // ✅ FIX 3: message String bhi ho sakta hai, Map bhi
        final rawMsg = decodedResponse['message'];
        String errorMsg;
        if (rawMsg is String) {
          errorMsg = rawMsg;
        } else if (rawMsg is Map) {
          errorMsg = (rawMsg.values.first as List).first.toString();
        } else {
          errorMsg = 'Failed to send message. Please try again.';
        }

        throw AppException(
          message: errorMsg,
          code: 'SEND_MESSAGE_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in sendMessage: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in sendMessage: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } on http.ClientException catch (e) {
      debugPrint('HTTP client error in sendMessage: $e');
      throw AppException(
        message: 'Connection error. Please try again.',
        code: 'CLIENT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Send message error: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'SEND_MESSAGE_ERROR',
        originalError: e,
      );
    }
  }

  Future<bool> createDailySubscription(SubscriptionRequest request) async {
    final url = Uri.parse('$baseUrl/subscriptions/daily');
    return _postSubscription(url, request.toJson());
  }

  Future<bool> createWeeklySubscription(SubscriptionRequest request) async {
    final url = Uri.parse('$baseUrl/subscriptions/weekly');
    return _postSubscription(url, request.toJson());
  }

  Future<bool> createMonthlySubscription(SubscriptionRequest request) async {
    final url = Uri.parse('$baseUrl/subscriptions/monthly');
    return _postSubscription(url, request.toJson());
  }

  Future<Map<String, dynamic>> validateCoupon(
      String code, double totalAmount) async {
    final url = Uri.parse('$baseUrl/coupon').replace(queryParameters: {
      'code': code,
      'total_amount': totalAmount.toStringAsFixed(2),
    });

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 404) {
        throw AppException(
          message: 'Coupon code not found or invalid.',
          code: 'COUPON_NOT_FOUND',
        );
      } else {
        throw AppException(
          message: 'Failed to validate coupon.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in validateCoupon: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in validateCoupon: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in validateCoupon: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'VALIDATE_COUPON_ERROR',
        originalError: e,
      );
    }
  }

  Future<bool> storeCustomerToken({
    required int customerId,
    required String fcmToken,
  }) async {
    final url = Uri.parse('$baseUrl/store/customer-token');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'customer_id': customerId,
              'fcm_token': fcmToken,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      } else {
        debugPrint(
            'storeCustomerToken error ${response.statusCode}: ${response.body}');
        return false;
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in storeCustomerToken: $e');
      return false; // Don't throw - FCM token is non-critical
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in storeCustomerToken: $e');
      return false; // Don't throw - FCM token is non-critical
    } catch (e) {
      debugPrint('storeCustomerToken exception: $e');
      return false; // Don't throw - FCM token is non-critical
    }
  }

  Future<bool> updateSubscriptionStatus(
      int subscriptionId, String status) async {
    try {
      final url = Uri.parse(
        '$baseUrl/subscriptions/update-status/$subscriptionId?status=$status',
      );

      debugPrint('API URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(_timeout);

      debugPrint('Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('Subscription status updated successfully');
        return true;
      } else {
        debugPrint(
          'Failed to update subscription status: ${response.statusCode}, ${response.body}',
        );
        return false;
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in updateSubscriptionStatus: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in updateSubscriptionStatus: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error updating subscription status: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'UPDATE_SUBSCRIPTION_ERROR',
        originalError: e,
      );
    }
  }

  Future<bool> _postSubscription(Uri url, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        debugPrint('Failed ${response.statusCode}: ${response.body}');
        throw AppException(
          message: 'Failed to create subscription.',
          code: 'SUBSCRIPTION_CREATION_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in _postSubscription: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in _postSubscription: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('API Error: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'SUBSCRIPTION_ERROR',
        originalError: e,
      );
    }
  }

  Future<List<HelpVideo>> getHelpVideos() async {
    final url = Uri.parse('$baseUrl/api/guides/user');
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);

      debugPrint('Help videos response: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return HelpVideoResponse.fromJson(data).data;
        } else {
          throw AppException(
            message: data['message'] ?? 'Failed to fetch help videos.',
            code: 'HELP_VIDEOS_ERROR',
          );
        }
      } else {
        throw AppException(
          message: 'Failed to load help videos.',
          code: 'API_ERROR',
        );
      }
    } on SocketException catch (e) {
      debugPrint('Socket error in getHelpVideos: $e');
      throw AppException(
        message: 'Network error. Please check your internet connection.',
        code: 'SOCKET_ERROR',
        originalError: e,
      );
    } on TimeoutException catch (e) {
      debugPrint('Timeout error in getHelpVideos: $e');
      throw AppException(
        message: 'Request timed out. Please try again.',
        code: 'TIMEOUT_ERROR',
        originalError: e,
      );
    } catch (e) {
      debugPrint('Error in getHelpVideos: $e');
      if (e is AppException) rethrow;
      throw AppException(
        message: getErrorMessage(e),
        code: 'HELP_VIDEOS_ERROR',
        originalError: e,
      );
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
