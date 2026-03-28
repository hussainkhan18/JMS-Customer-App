import 'package:flutter/material.dart';

/// ========================================================================
/// JAL CARD BACK WIDGET
/// ========================================================================
///
/// Features:
/// ✅ Logo image background
/// ✅ Professional shadows
/// ✅ Clean design
///

class JalCardBack extends StatelessWidget {
  final bool isValid;

  const JalCardBack({
    super.key,
    required this.isValid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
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
                    'assets/images/card_back.png',
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
