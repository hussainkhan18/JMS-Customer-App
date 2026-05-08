import 'package:flutter/material.dart';
import 'package:jms/models/user_model.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:provider/provider.dart';
import '/helper/style.dart' as style;
import 'package:jms/view_models/cart_view_model.dart';

class ProductDetailPage extends StatefulWidget {
  final String itemImage;
  final String itemName;
  final String itemPrice;
  final int id;

  const ProductDetailPage({
    super.key,
    required this.itemImage,
    required this.itemName,
    required this.id,
    required this.itemPrice,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: style.appColor),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔥 Product Image
          Container(
            width: double.infinity,
            height: 260,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
              image: DecorationImage(
                image: NetworkImage(widget.itemImage),
                fit: BoxFit.contain,
                onError: (error, stackTrace) {
                  print('Error loading image: $error');
                },
              ),
            ),
          ),

          // 🔥 Content Card
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  widget.itemName,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Price + Quantity
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'RS ${widget.itemPrice}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: style.appColor,
                      ),
                    ),
                    Row(
                      children: [
                        _qtyButton(Icons.remove, () {
                          setState(() {
                            if (_quantity > 1) _quantity--;
                          });
                        }),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Text(
                            '$_quantity',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _qtyButton(Icons.add, () {
                          setState(() {
                            _quantity++;
                          });
                        }),
                      ],
                    )
                  ],
                ),

                const SizedBox(height: 30),

                _buildBottomContainer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 Quantity Button
  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: style.appColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: style.appColor),
      ),
    );
  }

  Widget _buildBottomContainer() {
    final cartViewModel = Provider.of<CartViewModel>(context, listen: false);
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    final user = userViewModel.currentUser;

    if (user == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Center(
          child: Text('Please log in to add items to the cart'),
        ),
      );
    }

    final userId = user.id;
    if (userId == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Center(child: Text('Invalid user ID')),
      );
    }

    return Container(
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            cartViewModel.addItemWithQuantity(
              Item(
                name: widget.itemName,
                itemImg: widget.itemImage,
                salePrice: widget.itemPrice,
                id: widget.id,
              ),
              _quantity,
              userId,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 1),
                backgroundColor: Colors.white,
                content: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${widget.itemName}\nAdded to cart',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.cartPage,
                        );
                      },
                      child: const Text(
                        "View cart",
                        style: TextStyle(
                          color: style.appColor,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: style.appColor,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_bag_outlined, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'Add to cart',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
