import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jms/services/api_service.dart';
import '/models/user_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserViewModel extends ChangeNotifier {
  final ApiService apiService =
      ApiService(baseUrl: 'https://jalmanagementsystem.com/api');

  User? _currentUser;
  User? get currentUser => _currentUser;

  // -----------------------------
  // Persist user
  // -----------------------------
  Future<void> loadUserFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('userData');
    if (userData != null) {
      _currentUser = User.fromJson(json.decode(userData));
      notifyListeners();
    }
  }

  Future<void> saveUserToPreferences(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userData', json.encode(user.toJson()));
  }

  Future<void> clearUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userData');
  }

  // -----------------------------
  // Login
  // -----------------------------
  Future<Map<String, dynamic>> loginUser(String email, String password) async {
    final response = await http.post(
      Uri.parse('https://jalmanagementsystem.com/api/customer_login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    // Print response to console
    debugPrint('=== LOGIN RESPONSE ===');
    debugPrint('Status Code: ${response.statusCode}');
    debugPrint('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['success'] == true) {
        _currentUser = User.fromJson(responseData['user']);

        // Log referral code
        debugPrint('User Referral Code: ${_currentUser?.referralCode}');
        debugPrint('User ID: ${_currentUser?.id}');
        debugPrint('User Email: ${_currentUser?.email}');

        await saveUserToPreferences(_currentUser!);
        notifyListeners();

        // Send FCM Token
        final String? fcmToken = await _getFcmToken();
        final int? userId = _currentUser?.id;

        if (fcmToken != null && userId != null) {
          final bool sent = await apiService.storeCustomerToken(
            customerId: userId,
            fcmToken: fcmToken,
          );
          debugPrint('FCM token ${sent ? "sent" : "failed"} for user $userId');
        }

        return {'status': 'success', 'message': 'Login successful'};
      } else {
        debugPrint('Login Error: ${responseData['message']}');
        return {'status': 'error', 'message': responseData['message']};
      }
    } else {
      final Map<String, dynamic> responseBody = jsonDecode(response.body);
      final String errorMessage = responseBody['message'] ?? 'Login failed';
      debugPrint(
          'Login Failed - Status: ${response.statusCode}, Error: $errorMessage');
      return {'status': 'error', 'message': errorMessage};
    }
  }

  // -----------------------------
  // Products
  // -----------------------------
  Future<List<Item>> fetchProducts(String referralCode) async {
    try {
      final response = await apiService.getProducts(referralCode);
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['data'] is List) {
          return (jsonData['data'] as List)
              .map((item) => Item.fromJson(item))
              .toList();
        } else {
          throw Exception('Failed to load products: Invalid data format');
        }
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // -----------------------------
  // Simple user local fields
  // -----------------------------
  String _address = "";
  String _phoneNumber = "";
  String _profileImageUrl = "";

  String get address => _address;
  String get phoneNumber => _phoneNumber;
  String get profileImageUrl => _profileImageUrl;

  void setUserData(String address, String phone, String imageUrl) {
    _address = address;
    _phoneNumber = phone;
    _profileImageUrl = imageUrl;
    notifyListeners();
  }

  // -----------------------------
  // FCM helper
  // -----------------------------
  Future<String?> _getFcmToken() async {
    try {
      final FirebaseMessaging messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final String? token = await messaging.getToken();

      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', token);
      }
      return token;
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
      return null;
    }
  }

  // -----------------------------
  // Update profile
  // -----------------------------
  Future<bool> updateUserProfile(
    int userId,
    String address,
    String phone,
    File? profileImage,
  ) async {
    final url =
        "https://jalmanagementsystem.com/api/customer_update_profile/$userId";

    var request = http.MultipartRequest("POST", Uri.parse(url));
    request.fields["address"] = address;
    request.fields["phone_number"] = phone;

    if (profileImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath("profile_image", profileImage.path),
      );
    } else {
      final existingImagePath = _currentUser?.profile_image ?? '';
      if (existingImagePath.isNotEmpty) {
        try {
          // ✅ Full URL check
          final imageUrl = existingImagePath.startsWith('http')
              ? existingImagePath
              : "https://jalmanagementsystem.com/public/uploads/$existingImagePath";

          final imageResponse = await http.get(Uri.parse(imageUrl));
          if (imageResponse.statusCode == 200) {
            final tempDir = await Directory.systemTemp.createTemp();
            final tempFile = File('${tempDir.path}/profile_image.jpg');
            await tempFile.writeAsBytes(imageResponse.bodyBytes);
            request.files.add(
              await http.MultipartFile.fromPath("profile_image", tempFile.path),
            );
          }
        } catch (e) {
          debugPrint("Failed to fetch existing image: $e");
        }
      }
    }

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();
    debugPrint("UPDATE PROFILE status: ${response.statusCode}");
    debugPrint("UPDATE PROFILE body: $responseBody");
    final responseData = json.decode(responseBody);

    if (response.statusCode == 200 && responseData["success"] == true) {
      // ✅ customer object se image URL lo
      final customer = responseData["customer"];
      String profileImageUrl =
          customer["profile_image"] ?? _currentUser?.profile_image ?? "";

      _currentUser = User(
        id: _currentUser?.id ?? 0,
        email: _currentUser?.email ?? "",
        name: _currentUser?.name ?? "",
        address: address,
        phoneNumber: phone,
        category: _currentUser?.category ?? "",
        idCardNo: _currentUser?.idCardNo ?? "",
        zoneId: _currentUser?.zoneId ?? "",
        profile_image: profileImageUrl,
        latitude: _currentUser?.latitude,
        longitude: _currentUser?.longitude,
        referralCode: _currentUser?.referralCode,
        companyName: _currentUser?.companyName,
        companyImg: _currentUser?.companyImg,
        createdBy: _currentUser?.createdBy,
      );

      await saveUserToPreferences(_currentUser!);
      notifyListeners();
      return true;
    }

    return false;
  }

  // -----------------------------
  // Banners
  // -----------------------------
  Future<List<BannerItem>> fetchBanners(String referralCode) async {
    try {
      final response = await apiService.getBanners(referralCode);
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['data'] is List) {
          final banners = (jsonData['data'] as List)
              .map((item) => BannerItem.fromJson(item))
              .where((banner) => banner.status == "1")
              .toList();
          for (var banner in banners) {
            debugPrint(
                "Parsed Banner -> Name: ${banner.name}, Image: ${banner.banner_img}, Status: ${banner.status}");
          }
          return banners;
        } else {
          throw Exception('Failed to load banners: Invalid data format');
        }
      } else {
        throw Exception('Failed to load banners: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // -----------------------------
  // ✅ Zones State + Fetch
  // -----------------------------
  List<Zone> _zones = [];
  bool _isZonesLoading = false;
  String? _zonesError;
  String? _selectedZoneId;

  List<Zone> get zones => _zones;
  bool get isZonesLoading => _isZonesLoading;
  String? get zonesError => _zonesError;
  String? get selectedZoneId => _selectedZoneId;

  void setSelectedZoneId(String? id) {
    _selectedZoneId = id;
    notifyListeners();
  }

  void clearZones() {
    _zones = [];
    _selectedZoneId = null;
    _zonesError = null;
    notifyListeners();
  }

  Future<void> fetchZonesByReferralCode(String referralCode) async {
    final code = referralCode.trim();
    if (code.isEmpty) {
      _zonesError = "Referral code is required to fetch zones";
      _zones = [];
      _selectedZoneId = null;
      notifyListeners();
      return;
    }

    try {
      _isZonesLoading = true;
      _zonesError = null;
      notifyListeners();

      final response = await apiService.getZonesByReferralCode(code);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        final data = jsonData['data'];
        if (data is List) {
          _zones = data.map((e) => Zone.fromJson(e)).toList();

          if (_zones.isNotEmpty) {
            _selectedZoneId = _zones.first.id.toString();
          } else {
            _selectedZoneId = null;
          }
        } else {
          _zones = [];
          _selectedZoneId = null;
          _zonesError = "Invalid zones format from server";
        }
      } else {
        _zones = [];
        _selectedZoneId = null;
        try {
          final body = jsonDecode(response.body);
          _zonesError = body['message']?.toString() ?? "Failed to fetch zones";
        } catch (_) {
          _zonesError = "Failed to fetch zones (HTTP ${response.statusCode})";
        }
      }
    } catch (e) {
      _zones = [];
      _selectedZoneId = null;
      _zonesError = "Error fetching zones: $e";
    } finally {
      _isZonesLoading = false;
      notifyListeners();
    }
  }

  // -----------------------------
  // Register (Multipart)
  // -----------------------------
  Future<String> registerUser(User user, XFile? profileImage) async {
    try {
      if (profileImage == null) {
        return "Profile image is required";
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://jalmanagementsystem.com/api/customer_register'),
      );

      request.headers['Accept'] = 'application/json';

      request.fields['name'] = user.name;
      request.fields['address'] = user.address;
      request.fields['phone_number'] = user.phoneNumber;
      request.fields['category'] = user.category;
      request.fields['id_card_no'] = user.idCardNo;
      request.fields['email'] = user.email;
      request.fields['password'] = user.password ?? '';
      request.fields['confirm_password'] = user.confirmPassword ?? '';
      request.fields['refrel_code'] = user.referralCode ?? '';
      request.fields['zone_id'] = user.zoneId; // ✅ from dropdown (id)
      request.fields['latitude'] = user.latitude ?? '';
      request.fields['longitude'] = user.longitude ?? '';

      debugPrint('Image path: ${profileImage.path}');
      request.files.add(
        await http.MultipartFile.fromPath(
          'profile_image',
          profileImage.path,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("REGISTER status: ${response.statusCode}");
      debugPrint("REGISTER body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return "Registration successful";
      }

      dynamic jsonResponse;
      try {
        jsonResponse = jsonDecode(response.body);
      } catch (_) {
        return "Registration failed: ${response.body}";
      }

      if (jsonResponse is Map<String, dynamic>) {
        final errors = jsonResponse['errors'] ?? jsonResponse['message'];
        final String? firstError = _extractFirstError(errors);
        if (firstError != null && firstError.isNotEmpty) {
          return firstError;
        }

        if (jsonResponse['message'] is String) {
          return jsonResponse['message'];
        }
      }

      return "Registration failed: ${response.body}";
    } catch (e) {
      return "An exception occurred: $e";
    }
  }

  String? _extractFirstError(dynamic errors) {
    if (errors is Map) {
      for (final entry in errors.entries) {
        final v = entry.value;
        if (v is List && v.isNotEmpty) return v.first.toString();
        if (v is String && v.isNotEmpty) return v;
      }
    }
    return null;
  }

  // -----------------------------
  // Logout
  // -----------------------------
  Future<void> logoutUser() async {
    _currentUser = null;
    await clearUserPreferences();
    notifyListeners();
  }
}
