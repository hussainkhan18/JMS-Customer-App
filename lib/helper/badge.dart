// helper/badge.dart
import 'package:flutter/material.dart';

class Badge extends StatelessWidget {
  final Widget child;
  final bool show;
  final int? count;
  final Color color;

  const Badge({
    super.key,
    required this.child,
    required this.show,
    this.count,
    this.color = Colors.red,
  });

  @override
  Widget build(BuildContext context) {
    if (!show) return child;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
            child: count == null
                ? null
                : Center(
                    child: Text(
                      count! > 99 ? '99+' : count!.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
