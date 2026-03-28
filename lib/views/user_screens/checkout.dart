import 'package:flutter/material.dart';
import 'package:jms/models/jal_card_model.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/view_models/cart_view_model.dart';
import 'package:provider/provider.dart';
import '/helper/style.dart' as style;

enum PaymentMethod { cod, jalCard, creditCard }

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int emptyBottleCount = 0;

  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();
  final TextEditingController _jalCardController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  PaymentMethod _paymentMethod = PaymentMethod.cod;
  bool _isLoadingJalCard = false;

  @override
  void initState() {
    super.initState();
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    _addressController.text = userViewModel.currentUser?.address ?? "";
  }

  @override
  void dispose() {
    _addressController.dispose();
    _couponController.dispose();
    _jalCardController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// 🔥 AUTO FILL JAL CARD
  Future<void> _autoFillJalCard(BuildContext context) async {
    try {
      setState(() => _isLoadingJalCard = true);

      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      final cartViewModel = Provider.of<CartViewModel>(context, listen: false);

      final int? customerId = userViewModel.currentUser!.id;

      final response = await cartViewModel.apiService.getJalCard(customerId!);

      // Convert response to model
      final jalCardResponse = JalCardResponse.fromJson(response);

      if (jalCardResponse.status && jalCardResponse.data.isNotEmpty) {
        final JalCard card = jalCardResponse.data[0];

        // 🔥 AUTO FILL TextField
        _jalCardController.text = card.cardNo;
      }
    } catch (e) {
      debugPrint('JAL Card autofill error: $e');
    } finally {
      setState(() => _isLoadingJalCard = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        // actions: [
        //   IconButton(
        //     onPressed: () {},
        //     icon: const Icon(Icons.science_outlined),
        //   )
        // ],
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(color: style.appColor),
        title: const Text('Checkout'),
        centerTitle: false,
        titleTextStyle: style.pageTitle(),
      ),
      body: _buildBody(),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: _buildBottomContainer(context),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final cartViewModel = Provider.of<CartViewModel>(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildProductsCard(cartViewModel),
        const SizedBox(height: 12),
        _buildAddressField(),
        const SizedBox(height: 12),
        _buildCouponField(cartViewModel),
        const SizedBox(height: 12),
        _buildPaymentMethod(),
        const SizedBox(height: 14),
        _buildJalField(),
        const SizedBox(height: 12),
        _buildEmptyBottleCounter(),
      ],
    );
  }

  Widget _buildProductsCard(CartViewModel cartViewModel) {
    return Material(
      elevation: 1.5,
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26, width: 1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 20, 18, 12),
              child: Text(
                'Products',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            SizedBox(
              height: 220,
              child: cartViewModel.items.isEmpty
                  ? const Center(
                      child: Text(
                        'No items in cart',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    )
                  : Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      thickness: 6,
                      radius: const Radius.circular(10),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                        itemCount: cartViewModel.items.length,
                        itemBuilder: (context, index) {
                          final item =
                              cartViewModel.items.keys.elementAt(index);
                          final quantity = cartViewModel.items[item]!;
                          final price =
                              (double.tryParse(item.salePrice) ?? 0.0) *
                                  quantity;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.grey[50],
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    item.itemImg,
                                    width: 64,
                                    height: 64,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                      width: 64,
                                      height: 64,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.broken_image,
                                          color: Colors.grey),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'RS ${(double.tryParse(item.salePrice) ?? 0.0).toStringAsFixed(2)} × $quantity',
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'RS ${price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: TextField(
        controller: _addressController,
        decoration: InputDecoration(
          labelText: 'Delivery Address',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildCouponField(CartViewModel cartViewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _couponController,
            decoration: InputDecoration(
              labelText: 'Enter Coupon Code (Optional)',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (cartViewModel.appliedCouponCode != null)
                Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      "Rs ${cartViewModel.couponDiscount.toStringAsFixed(2)} off",
                      style: const TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        cartViewModel.removeCoupon();
                        _couponController.clear();
                      },
                      child:
                          const Text("Remove", style: TextStyle(fontSize: 12)),
                    ),
                  ],
                )
              else if (cartViewModel.couponMessage != null)
                Text(cartViewModel.couponMessage!,
                    style: const TextStyle(color: Colors.green)),
              ElevatedButton(
                onPressed: cartViewModel.isApplyingCoupon
                    ? null
                    : () => cartViewModel.applyCoupon(
                        _couponController.text, context),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: style.appColor,
                  textStyle: const TextStyle(fontFamily: 'medium'),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                child: cartViewModel.isApplyingCoupon
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Apply Coupon'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Material(
        elevation: 1.0,
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Payment Method',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              RadioListTile<PaymentMethod>(
                activeColor: Colors.green,
                title: const Row(
                  children: [
                    Icon(Icons.attach_money, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Cash on Delivery',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                  ],
                ),
                value: PaymentMethod.cod,
                groupValue: _paymentMethod,
                onChanged: (val) {
                  if (val == null) return;
                  setState(() {
                    _paymentMethod = val;
                    _jalCardController.clear();
                  });
                },
              ),
              RadioListTile<PaymentMethod>(
                activeColor: style.appColor,
                title: const Row(
                  children: [
                    Icon(Icons.card_membership_rounded),
                    SizedBox(width: 8),
                    Text('JAL-Card'),
                  ],
                ),
                value: PaymentMethod.jalCard,
                groupValue: _paymentMethod,
                onChanged: (val) async {
                  if (val == null) return;
                  setState(() {
                    _paymentMethod = val;
                    _jalCardController.clear();
                  });
                  await _autoFillJalCard(context);
                },
              ),
              RadioListTile<PaymentMethod>(
                value: PaymentMethod.creditCard,
                groupValue: _paymentMethod,
                onChanged: null, // 🔥 NULL = DISABLED / FREEZE
                title: const Row(
                  children: [
                    Icon(Icons.credit_card, color: Colors.grey),
                    SizedBox(width: 8),
                    Text(
                      'Credit Card',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJalField() {
    final bool isJalSelected = _paymentMethod == PaymentMethod.jalCard;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: TextField(
        controller: _jalCardController,
        enabled: !_isLoadingJalCard && isJalSelected,
        decoration: InputDecoration(
          labelText: 'Enter JAL-Card',
          hintText: _isLoadingJalCard
              ? 'Fetching card...'
              : 'Select JAL-Card to enter code',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildEmptyBottleCounter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              height: 50,
              child: Stack(
                children: List.generate(
                  emptyBottleCount,
                  (index) => Positioned(
                    left: index * 10.0,
                    child: Image.asset(
                      'assets/images/empty_bottle.png',
                      width: 50,
                      height: 50,
                    ),
                  ),
                ),
              ),
            ),
            const Text('Empty Bottles:', style: TextStyle(fontSize: 15)),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => setState(() => emptyBottleCount =
                  emptyBottleCount > 0 ? emptyBottleCount - 1 : 0),
            ),
            Text(
              '$emptyBottleCount',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => setState(() => emptyBottleCount =
                  emptyBottleCount < 9 ? emptyBottleCount + 1 : 9),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomContainer(BuildContext context) {
    return Consumer<CartViewModel>(
      builder: (context, cartViewModel, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                offset: const Offset(0, -1),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(height: 1),
              if (cartViewModel.originalTotal != cartViewModel.totalPrice)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal',
                          style: TextStyle(color: Colors.grey)),
                      Text(
                        'RS ${cartViewModel.originalTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontSize: 20,
                            fontFamily: 'medium',
                            fontWeight: FontWeight.bold)),
                    Text(
                      'RS ${cartViewModel.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 20,
                          fontFamily: 'medium',
                          color: Colors.green,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final userViewModel =
                        Provider.of<UserViewModel>(context, listen: false);

                    final int userId = userViewModel.currentUser?.id ?? 0;
                    final String createdBy =
                        userViewModel.currentUser?.createdBy.toString() ?? "";

                    final bool isJalSelected =
                        _paymentMethod == PaymentMethod.jalCard;
                    final jalCode = _jalCardController.text.trim();

                    if (isJalSelected && jalCode.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter JAL-Card code or select Cash on Delivery.',
                          ),
                        ),
                      );
                      return;
                    }

                    final orderData = {
                      "customer_id": userId,
                      "empty_bottles": emptyBottleCount,
                      "delivery_address": _addressController.text.trim(),
                      "created_by": createdBy,
                      if (isJalSelected) "card_no": jalCode,
                    };

                    final success =
                        await cartViewModel.placeOrder(context, orderData);

                    if (success && context.mounted) {
                      Navigator.pushReplacementNamed(
                          context, AppRoutes.orderSuccessPage);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: style.appColor,
                    textStyle:
                        const TextStyle(fontFamily: 'medium', fontSize: 16),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Place Order'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
