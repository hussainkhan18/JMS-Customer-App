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

  @override
  void initState() {
    super.initState();
    fetchData();
  }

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

      debugPrint('Fetching orders for user ID: ${user.id}');

      final url =
          Uri.parse('https://jalmanagementsystem.com/api/get_sale/${user.id}');
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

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

        // SORT DESCENDING: newest first
        fetchedOrders.sort((a, b) {
          final dateA = _parseOrderDate(a.orderDate);
          final dateB = _parseOrderDate(b.orderDate);
          return dateB.compareTo(dateA); // Newest first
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
      debugPrint('Timeout error: $e');
      setState(() {
        errorMessage = 'Request timed out';
        isLoading = false;
      });
      if (mounted) {
        showErrorSnackbar(context, 'Request timed out. Please try again.');
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
      setState(() {
        errorMessage = 'Error loading orders';
        isLoading = false;
      });
      if (mounted) {
        showErrorSnackbar(context, e);
      }
    }
  }

  // Helper: Parse "dd/MM/yyyy" to DateTime for sorting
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(color: style.appColor),
        title: const Text('My Orders'),
        centerTitle: false,
        titleTextStyle: style.pageTitle(),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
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
              style: ElevatedButton.styleFrom(backgroundColor: style.appColor),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final now = DateTime.now();

    // Ongoing: status != 4 OR delivered less than 30 sec ago
    final ongoingOrders = orders?.where((order) {
          if (order.status != 4) return true;
          if (order.deliveredAt == null) return true;
          return now.difference(order.deliveredAt!).inSeconds < 30;
        }).toList() ??
        [];

    // History: delivered more than 30 sec ago
    final historyOrders = orders?.where((order) {
          if (order.status != 4 || order.deliveredAt == null) return false;
          return now.difference(order.deliveredAt!).inSeconds >= 30;
        }).toList() ??
        [];

    return RefreshIndicator(
      onRefresh: fetchData,
      child: Column(
        children: [
          // Tab Header
          Container(
            decoration: style.bottomBorder(),
            child: Row(
              children: [
                Expanded(child: _buildSingleSegment('Ongoing')),
                Expanded(child: _buildSingleSegment('History')),
              ],
            ),
          ),
          // Content
          Expanded(
            child: tabID == 'Ongoing'
                ? ongoingOrders.isEmpty
                    ? _buildEmptyState('No Ongoing Orders')
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: ongoingOrders.length,
                        itemBuilder: (context, index) {
                          return _buildOrderCard(ongoingOrders[index]);
                        },
                      )
                : historyOrders.isEmpty
                    ? _buildEmptyState('No Order History')
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: historyOrders.length,
                        itemBuilder: (context, index) {
                          return _buildOrderCard(historyOrders[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailPage(order: order),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: style.shadowContainer(
          startColor: Colors.white,
          endColor: const Color.fromRGBO(227, 242, 253, 1),
        ),
        child: Column(
          children: [
            // Status & Date Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: order.getStatusColor(),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    order.getStatusMessage(),
                    style: TextStyle(color: order.getStatusTextColor()),
                  ),
                ),
                Text(
                  order.orderDate,
                  style: const TextStyle(color: style.appColor),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Order Details Row
            Row(
              children: [
                Expanded(
                  child: _buildDetailRow(
                      'Order ID', order.orderId, style.appColor),
                ),
                Expanded(
                  child: _buildDetailRow(
                      'Delivered to', order.address, style.appColor),
                ),
                Expanded(
                  child: _buildDetailRow(
                      'Total', 'Rs. ${order.totalAmount}', style.appColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: greyText()),
        Text(
          value,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildSingleSegment(String val) {
    return InkWell(
      onTap: () {
        setState(() {
          tabID = val;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: singleSegment(val),
        child: Text(
          val,
          textAlign: TextAlign.center,
          style: segmentText(val),
        ),
      ),
    );
  }

  BoxDecoration singleSegment(String val) {
    return BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: val == tabID ? style.appColor : Colors.transparent,
          width: 2,
        ),
      ),
    );
  }

  TextStyle segmentText(String val) {
    return TextStyle(
      fontSize: 16,
      fontFamily: 'medium',
      color: val == tabID ? style.appColor : Colors.grey,
    );
  }

  TextStyle greyText() {
    return const TextStyle(fontSize: 12, color: Colors.grey);
  }
}

// ==================== ORDER MODEL ====================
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
      // Safe date parsing
      String formattedDate = 'N/A';
      if (json['created_at'] != null) {
        try {
          final parsedDate = DateTime.parse(json['created_at'].toString());
          formattedDate = DateFormat('dd/MM/yyyy').format(parsedDate);
        } catch (e) {
          debugPrint('Date parse error: $e');
        }
      }

      // Safe deliveredAt parsing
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
        return const Color.fromARGB(255, 237, 255, 229);
      case 1:
        return const Color.fromARGB(255, 229, 242, 255);
      case 2:
        return const Color.fromARGB(255, 255, 243, 229);
      case 3:
        return const Color.fromARGB(255, 255, 229, 229);
      case 4:
        return const Color.fromARGB(255, 229, 255, 242);
      default:
        return Colors.grey;
    }
  }

  Color getStatusTextColor() {
    switch (status) {
      case 0:
        return const Color.fromARGB(255, 41, 204, 114);
      case 1:
        return const Color.fromARGB(255, 64, 143, 255);
      case 2:
        return const Color.fromARGB(255, 255, 194, 76);
      case 3:
        return const Color.fromARGB(255, 255, 56, 56);
      case 4:
        return const Color.fromARGB(255, 56, 204, 113);
      default:
        return Colors.grey;
    }
  }
}
