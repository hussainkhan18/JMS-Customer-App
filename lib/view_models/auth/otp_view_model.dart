import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum OtpState { idle, verifying, verified, error, resending }

class OtpViewModel extends ChangeNotifier {
  static const String _baseUrl = 'https://jalmanagementsystem.com/api';

  // ─── State ───────────────────────────────────────────────
  OtpState _state = OtpState.idle;
  OtpState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  // ─── Resend Timer ─────────────────────────────────────────
  int _resendSeconds = 60;
  int get resendSeconds => _resendSeconds;

  bool _canResend = false;
  bool get canResend => _canResend;

  Timer? _timer;

  // ─── Convenience getters ──────────────────────────────────
  bool get isVerifying => _state == OtpState.verifying;
  bool get isResending => _state == OtpState.resending;
  bool get isVerified => _state == OtpState.verified;
  bool get isExpired => _resendSeconds == 0 && _canResend;

  // ─── Init ─────────────────────────────────────────────────
  void init() {
    _startResendTimer();
  }

  // ─── Verify OTP ───────────────────────────────────────────
  /// Returns `true` on success so the UI can navigate away.
  Future<bool> verifyOtp(String email, String otp) async {
    if (otp.length < 6) {
      _setError('Please enter the complete 6-digit OTP');
      return false;
    }

    _setState(OtpState.verifying);

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/verify-otp'),
        body: {'email': email, 'otp': otp},
      ).timeout(const Duration(seconds: 15));

      final json = _parseBody(response.body);

      debugPrint('=== VERIFY OTP ===');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      if (response.statusCode == 200 && json['success'] == true) {
        _successMessage = json['message'] ??
            'Email verified successfully! You can now login.';
        _setState(OtpState.verified);
        return true;
      } else {
        _setError(json['message'] ?? 'Invalid OTP. Please try again.');
        return false;
      }
    } on TimeoutException {
      _setError('Request timed out. Please check your connection.');
      return false;
    } catch (e) {
      _setError('Something went wrong. Please try again.');
      debugPrint('verifyOtp error: $e');
      return false;
    }
  }

  // ─── Resend OTP ───────────────────────────────────────────
  /// Returns backend message string so UI can show it in SnackBar.
  Future<String?> resendOtp(String email) async {
    if (!_canResend) return null;

    _setState(OtpState.resending);

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/resend-otp'),
        body: {'email': email},
      ).timeout(const Duration(seconds: 15));

      final json = _parseBody(response.body);

      debugPrint('=== RESEND OTP ===');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      if (response.statusCode == 200 && json['success'] == true) {
        _startResendTimer();
        _setState(OtpState.idle);
        return json['message'] ?? 'New OTP sent to your email';
      } else {
        _setError(json['message'] ?? 'Failed to resend OTP. Please try again.');
        return null;
      }
    } on TimeoutException {
      _setError('Request timed out. Please check your connection.');
      return null;
    } catch (e) {
      _setError('Something went wrong. Please try again.');
      debugPrint('resendOtp error: $e');
      return null;
    }
  }

  // ─── Timer ────────────────────────────────────────────────
  void _startResendTimer() {
    _resendSeconds = 60;
    _canResend = false;
    notifyListeners();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds == 0) {
        timer.cancel();
        _canResend = true;
      } else {
        _resendSeconds--;
      }
      notifyListeners();
    });
  }

  // ─── Helpers ──────────────────────────────────────────────
  void _setState(OtpState newState) {
    _state = newState;
    if (newState != OtpState.error) _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _state = OtpState.error;
    notifyListeners();
  }

  Map<String, dynamic> _parseBody(String body) {
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
