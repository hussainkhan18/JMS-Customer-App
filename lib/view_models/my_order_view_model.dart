import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:jms/models/staff_model.dart';
import 'package:jms/services/api_service.dart';
import 'package:jms/helper/app_exceptions.dart';

/// Represents rider and destination details from backend
class RiderLocation {
  final int orderId;
  final String address; // Destination address
  final double riderLatitude;
  final double riderLongitude;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final DateTime updatedAt;

  RiderLocation({
    required this.orderId,
    required this.address,
    required this.riderLatitude,
    required this.riderLongitude,
    this.destinationLatitude,
    this.destinationLongitude,
    required this.updatedAt,
  });

  factory RiderLocation.fromJson(Map<String, dynamic> json) {
    return RiderLocation(
      orderId: json['order_id'] as int,
      address: json['destination_address'] ?? json['address'] ?? "Unknown",
      riderLatitude: double.tryParse(json['rider_latitude'].toString()) ?? 0.0,
      riderLongitude:
          double.tryParse(json['rider_longitude'].toString()) ?? 0.0,
      destinationLatitude: json['destination_latitude'] != null
          ? double.tryParse(json['destination_latitude'].toString())
          : null,
      destinationLongitude: json['destination_longitude'] != null
          ? double.tryParse(json['destination_longitude'].toString())
          : null,
      updatedAt: DateTime.parse(json['updated_at'].toString()),
    );
  }
}

class MyOrderViewModel extends ChangeNotifier {
  final ApiService apiService;

  List<Order> orders = [];
  bool isLoading = false;
  String? errorMessage;

  RiderLocation? riderLocation;
  double? distanceToDestination;

  Timer? _locationTimer;

  MyOrderViewModel(this.apiService);

  // -----------------------------------------------------------------
  // Fetch all orders
  // -----------------------------------------------------------------
  Future<void> fetchOrders(String userId) async {
    _setLoading(true);
    try {
      final rawList = await apiService.getOrders(userId);
      orders = rawList.map((json) => Order.fromJson(json)).toList();
      errorMessage = null;
    } catch (e) {
      errorMessage = getErrorMessage(e);
      debugPrint('Error fetching orders: $e');
    } finally {
      _setLoading(false);
    }
  }

  // -----------------------------------------------------------------
  // Rider location polling
  // -----------------------------------------------------------------
  void startRiderLocationPolling(int orderId) {
    _locationTimer?.cancel();
    _fetchRiderLocation(orderId);
    _locationTimer = Timer.periodic(
        const Duration(seconds: 15), (_) => _fetchRiderLocation(orderId));
  }

  void stopRiderLocationPolling() {
    _locationTimer?.cancel();
    _locationTimer = null;
  }

  // -----------------------------------------------------------------
  // Fetch latest rider + destination info
  // -----------------------------------------------------------------
  Future<void> _fetchRiderLocation(int orderId) async {
    try {
      final rawMap = await apiService.getRiderLocation(orderId);

      if (rawMap != null) {
        // Location data is available
        riderLocation = RiderLocation.fromJson(rawMap);
        errorMessage = null;

        // ✅ If destination coords available, auto-calc distance
        if (riderLocation?.destinationLatitude != null &&
            riderLocation?.destinationLongitude != null) {
          calculateDistance(LatLng(
            riderLocation!.destinationLatitude!,
            riderLocation!.destinationLongitude!,
          ));
        }
      } else {
        // Location not available yet (rider not assigned) - silent state
        riderLocation = null;
        errorMessage = null;
      }
    } catch (e) {
      // Only show actual errors, not "not available yet" cases
      errorMessage = getErrorMessage(e);
      debugPrint('Error fetching rider location: $e');
      riderLocation = null;
    } finally {
      notifyListeners();
    }
  }

  // -----------------------------------------------------------------
  // Calculate distance between rider and destination
  // -----------------------------------------------------------------
  void calculateDistance(LatLng orderCoords) {
    if (riderLocation == null) return;

    final double riderLat = riderLocation!.riderLatitude;
    final double riderLng = riderLocation!.riderLongitude;
    final double destLat = orderCoords.latitude;
    final double destLng = orderCoords.longitude;

    const double earthRadius = 6371;
    final double dLat = _degreesToRadians(destLat - riderLat);
    final double dLng = _degreesToRadians(destLng - riderLng);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(riderLat)) *
            cos(_degreesToRadians(destLat)) *
            sin(dLng / 2) *
            sin(dLng / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    distanceToDestination = earthRadius * c;

    notifyListeners();
  }

  double _degreesToRadians(double degrees) => degrees * pi / 180;

  @override
  void dispose() {
    stopRiderLocationPolling();
    super.dispose();
  }

  void _setLoading(bool loading) {
    isLoading = loading;
    notifyListeners();
  }

  Future<List<LatLng>> fetchRoutePoints(LatLng start, LatLng end) async {
    try {
      final url =
          'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final coords = data['routes'][0]['geometry']['coordinates'] as List;
        return coords
            .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
            .toList();
      } else {
        throw Exception('Failed to fetch route: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Route error: $e');
      return [];
    }
  }
}
