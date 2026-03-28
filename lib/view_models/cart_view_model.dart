import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:jms/models/user_model.dart';
import 'package:jms/repositories/cart_repository.dart';
import 'package:jms/services/api_service.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:provider/provider.dart';

class CartViewModel extends ChangeNotifier {
  final CartRepository _cartRepository = CartRepository();
  final ApiService _apiService =
      ApiService(baseUrl: 'https://jalmanagementsystem.com/api');

  final Map<Item, int> _items = {};
  Map<Item, int> get items => Map.unmodifiable(_items);

  // Coupon State
  String? _appliedCouponCode;
  double _couponDiscount = 0.0;
  String? _couponMessage;
  bool _isApplyingCoupon = false;

  String? get appliedCouponCode => _appliedCouponCode;
  double get couponDiscount => _couponDiscount;
  String? get couponMessage => _couponMessage;
  bool get isApplyingCoupon => _isApplyingCoupon;
  ApiService get apiService => _apiService;

  // Original total
  double get originalTotal {
    return _items.entries
        .map((e) => (double.tryParse(e.key.salePrice) ?? 0.0) * e.value)
        .fold(0.0, (prev, curr) => prev + curr);
  }

  // Final total after discount
  double get totalPrice =>
      (originalTotal - _couponDiscount).clamp(0.0, double.infinity);

  // Load cart from local storage
  Future<void> loadCartItems(int userId) async {
    try {
      final cartData = await _cartRepository.getCartItems(userId);
      _items.clear();

      for (var item in cartData) {
        final product = Item(
          id: item["productId"],
          name: item['name'],
          itemImg: item['itemImg'],
          salePrice: item['salePrice'],
        );
        _items[product] = item['quantity'];
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  Future<void> addItemWithQuantity(Item item, int quantity, int userId) async {
    _items[item] = (_items[item] ?? 0) + quantity;
    await _cartRepository.addItemToCart(item, _items[item]!, userId);
    notifyListeners();
  }

  Future<void> removeItem(Item item, int userId) async {
    if (_items.containsKey(item) && _items[item]! > 0) {
      _items[item] = _items[item]! - 1;
      if (_items[item] == 0) {
        _items.remove(item);
      }
      await _cartRepository.removeItemFromCart(item, userId);
      notifyListeners();
    }
  }

  Future<void> clearCart(int userId) async {
    _items.clear();
    await _cartRepository.clearCart(userId);
    _clearCoupon(); // Reset coupon on clear
    notifyListeners();
  }

  // Apply Coupon
  Future<void> applyCoupon(String code, BuildContext context) async {
    if (code.trim().isEmpty) {
      _showError(context, "Please enter a coupon code");
      return;
    }

    _isApplyingCoupon = true;
    _couponMessage = null;
    notifyListeners();

    try {
      final response =
          await _apiService.validateCoupon(code.trim(), originalTotal);

      if (response['success'] == true) {
        final data = response['data'];
        final type = data['type'];
        final amount = double.tryParse(data['amount'].toString()) ?? 0.0;
        final minAmount =
            double.tryParse(data['minimum_amount'].toString()) ?? 0.0;

        double discount = 0.0;

        if (type == 'fixed') {
          if (originalTotal >= minAmount) {
            discount = amount;
          } else {
            _showError(context, "Minimum order amount Rs $minAmount required");
            _clearCoupon();
            return;
          }
        } else if (type == 'percentage') {
          discount = (originalTotal * amount) / 100;
        }

        _appliedCouponCode = code.trim();
        _couponDiscount = discount;
        _couponMessage = "Coupon applied! -Rs ${discount.toStringAsFixed(2)}";
        _showSuccess(context, _couponMessage!);
      } else {
        _showError(context, response['message'] ?? "Invalid coupon");
        _clearCoupon();
      }
    } catch (e) {
      _showError(context, "Network error: $e");
      _clearCoupon();
    } finally {
      _isApplyingCoupon = false;
      notifyListeners();
    }
  }

  // Remove Coupon
  void removeCoupon() {
    _clearCoupon();
    notifyListeners();
  }

  void _clearCoupon() {
    _appliedCouponCode = null;
    _couponDiscount = 0.0;
    _couponMessage = null;
  }

  // Place Order
  Future<bool> placeOrder(
      BuildContext context, Map<String, dynamic> orderData) async {
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    final user = userViewModel.currentUser;

    try {
      final itemIds = <String>[];
      final buyingQtys = <String>[];
      final unitPrices = <String>[];
      final buyingPrices = <String>[];
      double totalBuyingPrice = 0.0;

      _items.forEach((item, quantity) {
        if (item.id != null) {
          itemIds.add(item.id.toString());
          buyingQtys.add(quantity.toString());
          final unitPrice = double.tryParse(item.salePrice) ?? 0.0;
          unitPrices.add(unitPrice.toStringAsFixed(2));
          final itemTotal = unitPrice * quantity;
          buyingPrices.add(itemTotal.toStringAsFixed(2));
          totalBuyingPrice += itemTotal;
        }
      });

      final Map<String, String> payload = {
        'customer_id': orderData['customer_id'].toString(),
        'item_id': itemIds.join(','),
        'buying_qty': buyingQtys.join(','),
        'unit_price': unitPrices.join(','),
        'buying_price': buyingPrices.join(','),
        'total_amount': totalPrice.toStringAsFixed(2),
        'bottles': orderData['empty_bottles'].toString(),
        'payment': 'paid',
        'created_by': orderData['created_by'].toString(),
        'address': orderData['delivery_address'].toString(),
        'latitude': user?.latitude ?? '',
        'longitude': user?.longitude ?? '',
      };

      final String? jalCode = orderData['card_no']?.toString().trim();
      if (jalCode != null && jalCode.isNotEmpty) {
        payload['payment_type'] = 'jal_card';
        payload['card_no'] = jalCode;
      } else {
        payload['payment_type'] = 'cash';
      }

      if (_appliedCouponCode != null && _appliedCouponCode!.isNotEmpty) {
        payload['code'] = _appliedCouponCode!;
      }

      debugPrint("Placing order with payload: $payload");

      final response = await _apiService.addSale(payload);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          await clearCart(orderData['customer_id']);
          _showSuccess(context, "Order placed successfully!");
          return true;
        } else {
          _showError(context, jsonResponse['message'] ?? "Order failed");
          return false;
        }
      } else {
        _showError(
            context, "Server error: ${response.statusCode}\n${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Order error: $e");
      _showError(context, "Network error: $e");
      return false;
    }
  }

  void _showSuccess(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
