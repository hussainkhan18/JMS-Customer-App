import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/views/user_screens/order_details.dart';
import 'package:jms/helper/snackbar_helper.dart';
import 'package:provider/provider.dart';
import '/helper/style.dart' as style;
import 'package:http/http.dart' as http;

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});
  static const String page_id = 'Order';

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  List<Order>? orders;
  bool isLoading = true;
  String? errorMessage;

  static const Color _blue = Color(0xFF1A3A5C);
  static const Color _bgColor = Color(0xFFEFF3F8);

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  // ── ALL LOGIC 100% SAME ────────────────────────────────

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      final user = userViewModel.currentUser;

      if (user == null) {
        setState(() {
          errorMessage = 'User not logged in';
          isLoading = false;
        });
        showErrorSnackbar(context, 'User not logged in');
        return;
      }

      final url =
          Uri.parse('https://jalmanagementsystem.com/api/get_sale/${user.id}');
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> parsed = jsonDecode(response.body);

        if (parsed['data'] == null || (parsed['data'] as List).isEmpty) {
          setState(() {
            orders = [];
            isLoading = false;
          });
          return;
        }

        List<dynamic> dataList = parsed['data'];
        final List<Order> fetchedOrders =
            dataList.map((order) => Order.fromJson(order)).toList();

        fetchedOrders.sort((a, b) {
          final dateA = _parseOrderDate(a.orderDate);
          final dateB = _parseOrderDate(b.orderDate);
          return dateB.compareTo(dateA);
        });

        setState(() {
          orders = fetchedOrders;
          isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          orders = [];
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load orders');
      }
    } on TimeoutException catch (e) {
      setState(() {
        errorMessage = 'Request timed out';
        isLoading = false;
      });
      if (mounted)
        showErrorSnackbar(context, 'Request timed out. Please try again.');
    } catch (e) {
      setState(() {
        errorMessage = 'Error loading orders';
        isLoading = false;
      });
      if (mounted) showErrorSnackbar(context, e);
    }
  }

  DateTime _parseOrderDate(String dateStr) {
    if (dateStr == 'N/A') return DateTime(1970);
    try {
      return DateFormat('dd/MM/yyyy').parse(dateStr);
    } catch (e) {
      return DateTime(1970);
    }
  }

  String tabID = 'Ongoing';
  Map<String, dynamic>? orderDetails;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args != null && args.containsKey('orderDetails')) {
      orderDetails = args['orderDetails'] as Map<String, dynamic>?;
    }
  }

  // ── BUILD ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bgColor,
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(color: _blue),
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: _blue,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: false,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _blue),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchData,
              style: ElevatedButton.styleFrom(backgroundColor: _blue),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final now = DateTime.now();

    final ongoingOrders = orders?.where((order) {
          if (order.status != 4) return true;
          if (order.deliveredAt == null) return true;
          return now.difference(order.deliveredAt!).inSeconds < 30;
        }).toList() ??
        [];

    final historyOrders = orders?.where((order) {
          if (order.status != 4 || order.deliveredAt == null) return false;
          return now.difference(order.deliveredAt!).inSeconds >= 30;
        }).toList() ??
        [];

    return RefreshIndicator(
      color: _blue,
      onRefresh: fetchData,
      child: Column(
        children: [
          // ── TABS ──────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Expanded(child: _buildTab('Ongoing')),
                Expanded(child: _buildTab('History')),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── ORDER LIST ─────────────────────────────────
          Expanded(
            child: tabID == 'Ongoing'
                ? ongoingOrders.isEmpty
                    ? _buildEmptyState('No Ongoing Orders')
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: ongoingOrders.length,
                        itemBuilder: (context, index) =>
                            _buildOrderCard(ongoingOrders[index]),
                      )
                : historyOrders.isEmpty
                    ? _buildEmptyState('No Order History')
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: historyOrders.length,
                        itemBuilder: (context, index) =>
                            _buildOrderCard(historyOrders[index]),
                      ),
          ),
        ],
      ),
    );
  }

  // ── TAB ────────────────────────────────────────────────
  Widget _buildTab(String val) {
    final bool isActive = tabID == val;
    return GestureDetector(
      onTap: () => setState(() => tabID = val),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? _blue : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          val,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }

  // ── ORDER CARD ─────────────────────────────────────────
  Widget _buildOrderCard(Order order) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailPage(order: order),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // ── LEFT ACCENT BAR ──────────────────────
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: order.getStatusTextColor(),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                ),
              ),

              // ── CARD CONTENT ─────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order ID + Status badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '#${order.orderId}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _blue,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: order.getStatusColor(),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              order.getStatusMessage(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: order.getStatusTextColor(),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Address + Total + Date
                      Row(
                        children: [
                          // Address
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ADDRESS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  order.address,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: _blue,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Total
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'TOTAL',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rs. ${order.totalAmount}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _blue,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Date
                      Text(
                        order.orderDate,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── EMPTY STATE ────────────────────────────────────────
  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 34,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== ORDER MODEL — SAME ====================
class Order {
  final String totalAmount;
  final int status;
  final String orderDate;
  final String orderId;
  final String address;
  final DateTime? deliveredAt;
  final double? latitude;
  final double? longitude;

  Order({
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    required this.orderId,
    required this.address,
    this.deliveredAt,
    this.latitude,
    this.longitude,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    try {
      String formattedDate = 'N/A';
      if (json['created_at'] != null) {
        try {
          final parsedDate = DateTime.parse(json['created_at'].toString());
          formattedDate = DateFormat('dd/MM/yyyy').format(parsedDate);
        } catch (e) {
          debugPrint('Date parse error: $e');
        }
      }

      DateTime? deliveredAt;
      if (json['updated_at'] != null &&
          json['updated_at'].toString().isNotEmpty) {
        try {
          deliveredAt = DateTime.parse(json['updated_at'].toString());
        } catch (e) {
          debugPrint('DeliveredAt parse error: $e');
        }
      }

      return Order(
        totalAmount: json['total_amount']?.toString() ?? '0.00',
        orderDate: formattedDate,
        status: int.tryParse(json['status']?.toString() ?? '0') ?? 0,
        orderId: json['id']?.toString() ?? 'N/A',
        address: json['address']?.toString() ?? 'N/A',
        deliveredAt: deliveredAt,
        latitude: double.tryParse(json['latitude']?.toString() ?? ''),
        longitude: double.tryParse(json['longitude']?.toString() ?? ''),
      );
    } catch (e) {
      debugPrint('Order.fromJson error: $e');
      return Order(
        totalAmount: '0.00',
        orderDate: 'N/A',
        status: 0,
        orderId: 'N/A',
        address: 'N/A',
      );
    }
  }

  String getStatusMessage() {
    switch (status) {
      case 0:
        return 'Ordered';
      case 1:
        return 'Assigned';
      case 2:
        return 'Preparing';
      case 3:
        return 'Dispatched';
      case 4:
        return 'Delivered';
      default:
        return 'Unknown';
    }
  }

  Color getStatusColor() {
    switch (status) {
      case 0:
        return const Color(0xFFE8F5E9);
      case 1:
        return const Color(0xFFE3F2FD);
      case 2:
        return const Color(0xFFFFF8E1);
      case 3:
        return const Color(0xFFFFEBEE);
      case 4:
        return const Color(0xFFE8F5E9);
      default:
        return Colors.grey.shade100;
    }
  }

  Color getStatusTextColor() {
    switch (status) {
      case 0:
        return const Color(0xFF2E7D32);
      case 1:
        return const Color(0xFF1565C0);
      case 2:
        return const Color(0xFFF57F17);
      case 3:
        return const Color(0xFFC62828);
      case 4:
        return const Color(0xFF2E7D32);
      default:
        return Colors.grey;
    }
  }
}
