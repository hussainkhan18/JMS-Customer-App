import 'package:flutter/material.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:jms/view_models/cart_view_model.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import '/helper/style.dart' as style;

class CartPage extends StatefulWidget {
  static const String page_id = 'Cart';

  const CartPage({super.key});

  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<void> _cartFuture;

  @override
  void initState() {
    super.initState();
    final cartViewModel = Provider.of<CartViewModel>(context, listen: false);
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    final user = userViewModel.currentUser;

    if (user != null) {
      final userId = user.id;
      if (userId != null) {
        _cartFuture = cartViewModel.loadCartItems(userId);
      } else {
        _cartFuture = Future.error('Invalid user ID');
      }
    } else {
      _cartFuture = Future.error('User not logged in');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartViewModel = Provider.of<CartViewModel>(context);
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: const Center(child: Text('Please log in to view your cart')),
      );
    }

    final userId = user.id;
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: const Center(child: Text('Invalid user ID')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: style.appColor),
        title: const Text('Cart'),
        titleTextStyle: style.pageTitle(),
      ),
      body: FutureBuilder(
        future: _cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading cart items'));
          }

          if (cartViewModel.items.isEmpty) {
            return const Center(child: Text('Your cart is empty'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: cartViewModel.items.length,
                  itemBuilder: (context, index) {
                    final item = cartViewModel.items.keys.elementAt(index);
                    final quantity = cartViewModel.items[item]!;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // 🔥 Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              item.itemImg,
                              height: 70,
                              width: 70,
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // 🔥 Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'RS ${(double.tryParse(item.salePrice) ?? 0.0).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: style.appColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // 🔥 Quantity Controls
                          Row(
                            children: [
                              _qtyBtn(Icons.remove, () {
                                cartViewModel.removeItem(item, userId);
                              }),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  '$quantity',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              _qtyBtn(Icons.add, () {
                                cartViewModel.addItemWithQuantity(
                                    item, 1, userId);
                              }),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              _buildCheckoutSection(context, cartViewModel),
            ],
          );
        },
      ),
    );
  }

  // 🔥 Quantity Button
  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          color: style.appColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: style.appColor),
      ),
    );
  }

  Widget _buildCheckoutSection(
      BuildContext context, CartViewModel cartViewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'RS ${cartViewModel.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: style.appColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.checkoutPage,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: style.appColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Checkout',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
