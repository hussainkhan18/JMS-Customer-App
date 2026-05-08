// ============================================================
// jal_card_page.dart — full file with friendly error handling
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:jms/models/jal_card_model.dart';
import 'package:jms/services/api_service.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/widgets/jal_card_front.dart';
import 'package:jms/widgets/jal_card_back.dart';
import 'package:jms/helper/snackbar_helper.dart';
import 'package:provider/provider.dart';
import '/helper/style.dart' as style;

// ─────────────────────────────────────────────
// 🔧 Friendly Error Parser
// ─────────────────────────────────────────────
class _ErrorParser {
  static const _codeMessages = {
    'not_found': 'No JAL card is linked to your account yet.',
    'unauthorized': 'Your session has expired. Please log in again.',
    'unauthenticated': 'Your session has expired. Please log in again.',
    'forbidden': 'You don\'t have permission to view this.',
    'server_error': 'Our servers are having trouble. Try again shortly.',
    'internal_server_error':
        'Our servers are having trouble. Try again shortly.',
    'network_error': 'No internet connection. Check your network and retry.',
    'timeout': 'Request timed out. Please try again.',
    'bad_request': 'Something went wrong with your request.',
    'validation_error': 'Some information is missing or invalid.',
  };

  /// Returns { message, isEmptyState }
  static ({String message, bool isEmptyState}) parse(dynamic error) {
    final raw = error.toString().replaceAll('AppException: ', '').toLowerCase();

    for (final entry in _codeMessages.entries) {
      if (raw.contains(entry.key)) {
        final isEmptyState = entry.key == 'not_found';
        return (message: entry.value, isEmptyState: isEmptyState);
      }
    }

    // Network-level hints
    if (raw.contains('socketexception') || raw.contains('failed host lookup')) {
      return (
        message: 'No internet connection. Check your network and retry.',
        isEmptyState: false,
      );
    }
    if (raw.contains('timeoutexception')) {
      return (
        message: 'Request timed out. Please try again.',
        isEmptyState: false,
      );
    }

    return (
      message: 'Something unexpected happened. Please try again.',
      isEmptyState: false,
    );
  }
}

// ─────────────────────────────────────────────
// 📄 JalCardPage
// ─────────────────────────────────────────────
class JalCardPage extends StatefulWidget {
  const JalCardPage({super.key});

  @override
  State<JalCardPage> createState() => _JalCardPageState();
}

class _JalCardPageState extends State<JalCardPage>
    with TickerProviderStateMixin {
  final ApiService _apiService =
      ApiService(baseUrl: 'https://jalmanagementsystem.com/api');

  bool _isLoading = true;
  String? _errorMessage;
  bool _isEmptyState = false; // ← true when NOT_FOUND
  JalCardResponse? _cardResponse;
  int _selectedCardIndex = 0;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

    _fetchJalCard();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // 🔄 Fetch
  // ─────────────────────────────────────────────
  Future<void> _fetchJalCard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isEmptyState = false;
    });

    try {
      final userViewModel = Provider.of<UserViewModel>(context, listen: false);
      final customerId = userViewModel.currentUser?.id;

      if (customerId == null) {
        setState(() {
          _errorMessage = 'You\'re not logged in. Please log in and try again.';
          _isLoading = false;
        });
        return;
      }

      final response = await _apiService.getJalCard(customerId);

      setState(() {
        _cardResponse = JalCardResponse.fromJson(response);
        _isLoading = false;
      });

      if (_cardResponse!.data.isNotEmpty) {
        final activeIndex = _cardResponse!.data.indexWhere((c) => c.isValid);
        if (activeIndex != -1) _selectedCardIndex = activeIndex;
      }

      _fadeController.forward();
      _slideController.forward();
    } catch (e) {
      final parsed = _ErrorParser.parse(e);

      setState(() {
        _isLoading = false;
        _isEmptyState = parsed.isEmptyState;
        // Only set _errorMessage for real errors, not empty state
        _errorMessage = parsed.isEmptyState ? null : parsed.message;
      });

      // Show snackbar only for real errors
      if (!parsed.isEmptyState && mounted) {
        showErrorSnackbar(context, parsed.message);
      }
    }
  }

  // ─────────────────────────────────────────────
  // 🏗️ Build
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB),
      appBar: AppBar(
        title: const Text('My cards'),
        titleTextStyle: style.pageTitle(),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildLoading();
    if (_isEmptyState) return _buildEmptyState();
    if (_errorMessage != null) return _buildError();
    if (_cardResponse == null || _cardResponse!.data.isEmpty)
      return _buildEmptyState();
    return _buildCards();
  }

  // ─────────────────────────────────────────────
  // ⏳ Loading
  // ─────────────────────────────────────────────
  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0066FF).withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const CircularProgressIndicator(
              color: Color(0xFF0066FF),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Loading your cards…',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 15,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 🃏 Empty State  (no card linked — NOT an error)
  // ─────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.credit_card_off_rounded,
                size: 44,
                color: Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No card linked yet',
              style: TextStyle(
                color: Color(0xFF1A1F36),
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'You don\'t have a JAL card linked to your\naccount. Please contact support to get one.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),
            _buildActionButton(
              label: 'Refresh',
              icon: Icons.refresh_rounded,
              onPressed: _fetchJalCard,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // ❌ Error State  (network / server issue)
  // ─────────────────────────────────────────────
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.wifi_off_rounded, // feels more natural for most errors
                size: 44,
                color: Color(0xFFEF4444),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Couldn\'t load your cards',
              style: TextStyle(
                color: Color(0xFF1A1F36),
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),
            _buildActionButton(
              label: 'Try Again',
              icon: Icons.refresh_rounded,
              onPressed: _fetchJalCard,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // ✅ Cards
  // ─────────────────────────────────────────────
  Widget _buildCards() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome back,',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _cardResponse!.customerName,
                    style: const TextStyle(
                      color: Color(0xFF1A1F36),
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            FlippableCard(
              card: _cardResponse!.data[_selectedCardIndex],
              customerName: _cardResponse!.customerName,
            ),
            const SizedBox(height: 24),
            if (_cardResponse!.data.length > 1) ...[
              const SizedBox(height: 40),
              _buildCardSelector(),
            ],
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 🔘 Shared Action Button
  // ─────────────────────────────────────────────
  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0066FF).withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0066FF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2)),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // 🃏 Card Selector (multiple cards)
  // ─────────────────────────────────────────────
  Widget _buildCardSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'All Cards',
            style: TextStyle(
              color: Color(0xFF1A1F36),
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _cardResponse!.data.length,
            itemBuilder: (context, index) {
              final card = _cardResponse!.data[index];
              final isSelected = index == _selectedCardIndex;

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedCardIndex = index);
                  _slideController.reset();
                  _slideController.forward();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  width: 140,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF0066FF) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0066FF)
                          : const Color(0xFFE5E7EB),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? const Color(0xFF0066FF).withOpacity(0.15)
                            : Colors.black.withOpacity(0.04),
                        blurRadius: isSelected ? 16 : 8,
                        offset: Offset(0, isSelected ? 6 : 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Card ${index + 1}',
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white.withOpacity(0.9)
                                    : const Color(0xFF6B7280),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isSelected)
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.amountBalance,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1A1F36),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                            ),
                            if (!card.isValid) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Expired',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ============================================================
// FlippableCard — unchanged
// ============================================================
class FlippableCard extends StatefulWidget {
  final JalCard card;
  final String customerName;

  const FlippableCard({
    super.key,
    required this.card,
    required this.customerName,
  });

  @override
  State<FlippableCard> createState() => _FlippableCardState();
}

class _FlippableCardState extends State<FlippableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFlipping = false;
  bool _isRevealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() async {
    if (_isFlipping) return;
    setState(() => _isFlipping = true);
    await _controller.forward();
    await Future.delayed(const Duration(milliseconds: 1500));
    await _controller.reverse();
    setState(() => _isFlipping = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: _handleTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                final angle = _animation.value * pi;
                final transform = Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle);

                return Transform(
                  transform: transform,
                  alignment: Alignment.center,
                  child: angle < pi / 2
                      ? JalCardFront(
                          name: widget.customerName,
                          idNumber: widget.card.formattedCardNo,
                          wallet: widget.card.amountBalance,
                          validTill: widget.card.formattedExpiryDate,
                          isRevealed: _isRevealed,
                        )
                      : Transform(
                          transform: Matrix4.identity()..rotateY(pi),
                          alignment: Alignment.center,
                          child: JalCardBack(isValid: widget.card.isValid),
                        ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () => setState(() => _isRevealed = !_isRevealed),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isRevealed
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: const Color(0xFF6B7280),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  _isRevealed ? 'Hide Details' : 'Reveal Details',
                  style: const TextStyle(
                    color: Color(0xFF1A1F36),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
