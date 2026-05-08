import 'package:flutter/material.dart';
import 'package:jms/models/jal_card_model.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/view_models/cart_view_model.dart';
import 'package:provider/provider.dart';

enum PaymentMethod { cod, jalCard, creditCard }

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color _navy = Color(0xFF1A3D6E);
  static const Color _accent = Color(0xFF1A73B0);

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

  Future<void> _autoFillJalCard(BuildContext context) async {
    try {
      setState(() => _isLoadingJalCard = true);
      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      final cartViewModel = Provider.of<CartViewModel>(context, listen: false);
      final int? customerId = userViewModel.currentUser!.id;
      final response = await cartViewModel.apiService.getJalCard(customerId!);
      final jalCardResponse = JalCardResponse.fromJson(response);
      if (jalCardResponse.status && jalCardResponse.data.isNotEmpty) {
        _jalCardController.text = jalCardResponse.data[0].cardNo;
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
    final cartViewModel = Provider.of<CartViewModel>(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          // ── Gradient Header ──
          _buildGradientHeader(cartViewModel),

          // ── Scrollable Body ──
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
              children: [
                _buildProductsCard(cartViewModel),
                const SizedBox(height: 10),
                // Address + Coupon side by side
                // Row(
                //   crossAxisAlignment: CrossAxisAlignment.start,
                //   children: [
                //     Expanded(child: _buildAddressCard()),
                //     const SizedBox(width: 10),
                //     Expanded(child: _buildCouponCard(cartViewModel)),
                //   ],
                // ),
                _buildAddressCard(),
                const SizedBox(height: 10),
                _buildCouponCard(cartViewModel),
                const SizedBox(height: 10),
                _buildPaymentCard(),
                const SizedBox(height: 10),
                _buildJalField(),
                const SizedBox(height: 10),
                _buildEmptyBottlesCard(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: _buildBottomBar(context),
        ),
      ),
    );
  }

  // ── GRADIENT HEADER ──
  Widget _buildGradientHeader(CartViewModel cartViewModel) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3D6E), Color(0xFF1A73B0)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Appbar row
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Checkout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Summary pill
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: Row(
                  children: [
                    // Total
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Total',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Consumer<CartViewModel>(
                            builder: (_, cart, __) => Text(
                              'RS ${cart.totalPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Divider
                    Container(
                      width: 1,
                      height: 36,
                      color: Colors.white.withOpacity(0.25),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    // Item count
                    Consumer<CartViewModel>(
                      builder: (_, cart, __) => Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Items',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${cart.items.length} product${cart.items.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── SECTION CARD WRAPPER ──
  Widget _sectionCard({
    required String title,
    required Color dotColor,
    required IconData dotIcon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(dotIcon, size: 11, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          child,
        ],
      ),
    );
  }

  // ── PRODUCTS CARD ──
  Widget _buildProductsCard(CartViewModel cartViewModel) {
    return _sectionCard(
      title: 'Products',
      dotColor: _navy,
      dotIcon: Icons.shopping_bag_outlined,
      child: SizedBox(
        height: 200,
        child: cartViewModel.items.isEmpty
            ? const Center(
                child: Text('No items in cart',
                    style: TextStyle(color: Colors.grey, fontSize: 14)))
            : Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                thickness: 5,
                radius: const Radius.circular(10),
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  itemCount: cartViewModel.items.length,
                  itemBuilder: (context, index) {
                    final item = cartViewModel.items.keys.elementAt(index);
                    final quantity = cartViewModel.items[item]!;
                    final price =
                        (double.tryParse(item.salePrice) ?? 0.0) * quantity;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFECECEC)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Image.network(
                              item.itemImg,
                              width: 52,
                              height: 52,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE8F5),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Icon(Icons.water_drop,
                                    color: _accent, size: 22),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'RS ${(double.tryParse(item.salePrice) ?? 0.0).toStringAsFixed(2)} × $quantity',
                                  style: const TextStyle(
                                      color: Color(0xFF888888), fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'RS ${price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: _navy,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }

  // ── ADDRESS CARD (half width) ──
  // ── ADDRESS CARD — full width ──
  Widget _buildAddressCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                      color: Color(0xFF2E7D32), shape: BoxShape.circle),
                  child: const Icon(Icons.location_on,
                      size: 11, color: Colors.white),
                ),
                const SizedBox(width: 8),
                const Text('Delivery Address',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                        letterSpacing: 0.3)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          // Field
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _addressController,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A)),
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Enter your delivery address...',
                hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                prefixIcon:
                    const Icon(Icons.home_outlined, color: _accent, size: 18),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _accent, width: 1.5)),
              ),
            ),
          ),
        ],
      ),
    );
  }

// ── COUPON CARD — full width ──
  Widget _buildCouponCard(CartViewModel cartViewModel) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                      color: Color(0xFFF9A825), shape: BoxShape.circle),
                  child: const Icon(Icons.local_offer,
                      size: 11, color: Colors.white),
                ),
                const SizedBox(width: 8),
                const Text('Coupon Code',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                        letterSpacing: 0.3)),
                const SizedBox(width: 6),
                // Optional tag
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFFE082)),
                  ),
                  child: const Text('Optional',
                      style: TextStyle(
                          fontSize: 9,
                          color: Color(0xFFF9A825),
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          // Field + button row
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponController,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF1A1A1A)),
                        decoration: InputDecoration(
                          hintText: 'Enter coupon code...',
                          hintStyle:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                          prefixIcon: const Icon(
                              Icons.confirmation_number_outlined,
                              color: _accent,
                              size: 18),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 13),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE0E0E0))),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE0E0E0))),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: _accent, width: 1.5)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Apply button
                    ElevatedButton(
                      onPressed: cartViewModel.isApplyingCoupon
                          ? null
                          : () => cartViewModel.applyCoupon(
                              _couponController.text, context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        textStyle: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                        elevation: 0,
                      ),
                      child: cartViewModel.isApplyingCoupon
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Apply'),
                    ),
                  ],
                ),
                // Discount applied state
                if (cartViewModel.appliedCouponCode != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: const Color(0xFFA5D6A7)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: Colors.green, size: 15),
                        const SizedBox(width: 8),
                        Text(
                          'RS ${cartViewModel.couponDiscount.toStringAsFixed(2)} discount applied!',
                          style: const TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                              fontSize: 12),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            cartViewModel.removeCoupon();
                            _couponController.clear();
                          },
                          child: const Text('Remove',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w500)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── PAYMENT METHOD CARD ──
  Widget _buildPaymentCard() {
    return _sectionCard(
      title: 'Payment Method',
      dotColor: const Color(0xFFF9A825),
      dotIcon: Icons.credit_card_outlined,
      child: Column(
        children: [
          _paymentTile(
            value: PaymentMethod.cod,
            label: 'Cash on Delivery',
            icon: Icons.attach_money_rounded,
            iconBg: const Color(0xFFE8F5E9),
            iconColor: const Color(0xFF2E7D32),
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                _paymentMethod = val;
                _jalCardController.clear();
              });
            },
          ),
          _paymentTile(
            value: PaymentMethod.jalCard,
            label: 'JAL Card',
            icon: Icons.card_membership_rounded,
            iconBg: const Color(0xFFE8F0FB),
            iconColor: _accent,
            onChanged: (val) async {
              if (val == null) return;
              setState(() {
                _paymentMethod = val;
                _jalCardController.clear();
              });
              await _autoFillJalCard(context);
            },
          ),
          _paymentTile(
            value: PaymentMethod.creditCard,
            label: 'Credit Card',
            icon: Icons.credit_card,
            iconBg: const Color(0xFFF5F5F5),
            iconColor: Colors.grey,
            onChanged: null,
            disabled: true,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _paymentTile({
    required PaymentMethod value,
    required String label,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required Function(PaymentMethod?)? onChanged,
    bool disabled = false,
    bool isLast = false,
  }) {
    final isSelected = _paymentMethod == value;
    return Opacity(
      opacity: disabled ? 0.4 : 1.0,
      child: InkWell(
        onTap: disabled ? null : () => onChanged?.call(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : const Border(bottom: BorderSide(color: Color(0xFFF5F5F5))),
            color: isSelected ? const Color(0xFFF0F5FF) : Colors.transparent,
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: iconBg, borderRadius: BorderRadius.circular(9)),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: disabled ? Colors.grey : const Color(0xFF1A1A1A),
                  ),
                ),
              ),
              if (disabled)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Soon',
                      style: TextStyle(fontSize: 10, color: Colors.grey)),
                )
              else
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? _navy : Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: _navy,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── JAL CARD FIELD ──
  Widget _buildJalField() {
    final bool isJalSelected = _paymentMethod == PaymentMethod.jalCard;
    if (!isJalSelected) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: TextField(
        controller: _jalCardController,
        enabled: !_isLoadingJalCard,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          labelText: 'JAL Card Number',
          hintText: _isLoadingJalCard
              ? 'Fetching card...'
              : 'Auto-filled or enter manually',
          prefixIcon: const Icon(Icons.card_membership_rounded, color: _accent),
          suffixIcon: _isLoadingJalCard
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: _accent)))
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _accent, width: 1.5)),
        ),
      ),
    );
  }

  // ── EMPTY BOTTLES CARD ──
  Widget _buildEmptyBottlesCard() {
    return _sectionCard(
      title: 'Empty Bottles',
      dotColor: const Color(0xFF7B1FA2),
      dotIcon: Icons.recycling,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Bottle icons preview
            SizedBox(
              width: 80,
              height: 40,
              child: Stack(
                children: List.generate(
                  emptyBottleCount > 4 ? 4 : emptyBottleCount,
                  (index) => Positioned(
                    left: index * 14.0,
                    child: Image.asset(
                      'assets/images/empty_bottle.png',
                      width: 38,
                      height: 38,
                    ),
                  ),
                ),
              ),
            ),
            const Expanded(
              child: Text(
                'Return Bottles',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1A1A)),
              ),
            ),
            // Counter
            Row(
              children: [
                _counterBtn(
                  icon: Icons.remove,
                  onTap: () => setState(() => emptyBottleCount =
                      emptyBottleCount > 0 ? emptyBottleCount - 1 : 0),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '$emptyBottleCount',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A)),
                  ),
                ),
                _counterBtn(
                  icon: Icons.add,
                  onTap: () => setState(() => emptyBottleCount =
                      emptyBottleCount < 9 ? emptyBottleCount + 1 : 9),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _counterBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: _navy, width: 1.5),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: _navy, size: 16),
      ),
    );
  }

  // ── BOTTOM BAR ──
  Widget _buildBottomBar(BuildContext context) {
    return Consumer<CartViewModel>(
      builder: (context, cartViewModel, _) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                offset: const Offset(0, -2),
                blurRadius: 12,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Strikethrough if discount applied
              if (cartViewModel.originalTotal != cartViewModel.totalPrice)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal',
                          style: TextStyle(fontSize: 13, color: Colors.grey)),
                      Text(
                        'RS ${cartViewModel.originalTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Grand Total',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A))),
                  Text(
                    'RS ${cartViewModel.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2E7D32)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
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
                              'Please enter JAL-Card code or select Cash on Delivery.'),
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
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Place Order'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13)),
                    textStyle: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
