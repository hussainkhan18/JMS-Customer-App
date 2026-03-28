import 'package:flutter/material.dart';

/// ========================================================================
/// JAL CARD FRONT WIDGET - WITH REVEAL FEATURE
/// ========================================================================
///
/// Features:
/// ✅ Card details hidden with dots (••••)
/// ✅ Smooth reveal animation
/// ✅ Professional design
///

class JalCardFront extends StatefulWidget {
  final String name;
  final String idNumber;
  final String wallet;
  final String validTill;
  final bool isRevealed;

  const JalCardFront({
    super.key,
    required this.name,
    required this.idNumber,
    required this.wallet,
    required this.validTill,
    required this.isRevealed,
  });

  @override
  State<JalCardFront> createState() => _JalCardFrontState();
}

class _JalCardFrontState extends State<JalCardFront> {
  String _maskText(String text) {
    if (widget.isRevealed) return text;
    return '•' * (text.length > 8 ? 12 : 8);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            blurRadius: 24,
            offset: const Offset(0, 12),
            spreadRadius: 2,
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 1303,
          height: 896,
          child: Stack(
            children: [
              // Background Image
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/card_front.png',
                    fit: BoxFit.fill,
                  ),
                ),
              ),

              // NAME Field
              Positioned(
                left: 310,
                top: 378,
                child: _buildTextField(
                  value: _maskText(widget.name.toUpperCase()),
                  fontSize: 40,
                ),
              ),

              // ID NUMBER Field
              Positioned(
                left: 31,
                right: 30,
                top: 484,
                child: _buildTextField(
                  value: _maskText(widget.idNumber),
                  fontSize: 40,
                ),
              ),

              // WALLET Field
              Positioned(
                left: 155,
                width: 560,
                top: 589,
                child: _buildTextField(
                  value: _maskText(widget.wallet),
                  fontSize: 40,
                ),
              ),

              // VALID TILL Field
              Positioned(
                right: 7,
                width: 560,
                top: 591,
                child: _buildTextField(
                  value: _maskText(widget.validTill),
                  fontSize: 41,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String value,
    required double fontSize,
  }) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      child: Container(
        key: ValueKey<String>(value),
        alignment: Alignment.center,
        child: Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: widget.isRevealed ? 1.5 : 3.0,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.3),
                offset: const Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
