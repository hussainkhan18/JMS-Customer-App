import 'package:flutter/material.dart';

/// ========================================================================
/// TEST PAGE - PROOF THAT FITTEDBOX WORKS ON ALL SCREENS
/// ========================================================================
///
/// Yeh page tumhe LIVE dikhayega ke different screen sizes pe
/// text exact same position pe rehta hai
///
/// ========================================================================

class JalCardTestPage extends StatefulWidget {
  const JalCardTestPage({super.key});

  @override
  State<JalCardTestPage> createState() => _JalCardTestPageState();
}

class _JalCardTestPageState extends State<JalCardTestPage> {
  double screenWidth = 360; // Default

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JAL Card Position Test'),
        backgroundColor: Colors.blue[900],
      ),
      body: Column(
        children: [
          // ✅ Screen Size Selector
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Column(
              children: [
                Text(
                  'Test Different Screen Sizes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildScreenButton('iPhone SE', 320),
                    _buildScreenButton('Your Phone', 360),
                    _buildScreenButton('S23 Ultra', 412),
                    _buildScreenButton('iPad', 768),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Current Width: ${screenWidth.toInt()}px',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ✅ Info Box
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green),
            ),
            child: const Column(
              children: [
                Text(
                  '✅ OBSERVE:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Text position ALWAYS stays in same place relative to the card, no matter what screen size!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ✅ Card Preview in Constrained Width
          Expanded(
            child: Center(
              child: Container(
                width: screenWidth,
                padding: const EdgeInsets.all(16),
                child: _buildJalCard(),
              ),
            ),
          ),

          // ✅ Math Display
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                const Text(
                  'Position Calculation:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Text Position (left: 91px on 1303px canvas)',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ratio: 91 ÷ 1303 = 7.0%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Actual Position: ${(screenWidth * (91 / 1303)).toStringAsFixed(1)}px (7% from left)',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenButton(String label, double width) {
    final isSelected = screenWidth == width;
    return ElevatedButton(
      onPressed: () => setState(() => screenWidth = width),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue[900] : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10),
          ),
          Text(
            '${width.toInt()}px',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildJalCard() {
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 1303,
        height: 896,
        child: Stack(
          children: [
            // Background (placeholder since we don't have image here)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                  ),
                ),
              ),
            ),

            // Grid lines for reference
            Positioned.fill(
              child: CustomPaint(
                painter: GridPainter(),
              ),
            ),

            // ✅ Text at EXACT positions (your values)
            // NAME
            Positioned(
              left: 78,
              right: 91,
              top: 371,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(color: Colors.yellow, width: 2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Center(
                  child: Text(
                    'BISHARAT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 39,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            // ID NUMBER
            Positioned(
              left: 91,
              right: 39,
              top: 484,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(color: Colors.yellow, width: 2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Center(
                  child: Text(
                    '0000 1111 2222 3333',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 39,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            // WALLET
            Positioned(
              left: 117,
              width: 560,
              top: 591,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(color: Colors.yellow, width: 2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Center(
                  child: Text(
                    '4.265',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 39,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            // VALID TILL
            Positioned(
              right: 3,
              width: 560,
              top: 591,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(color: Colors.yellow, width: 2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Center(
                  child: Text(
                    '25 MAR 2027',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 39,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            // Position indicator (top-left reference)
            Positioned(
              left: 91,
              top: 484,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grid painter for visual reference
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1;

    // Vertical lines
    for (int i = 0; i < 10; i++) {
      final x = (size.width / 10) * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (int i = 0; i < 10; i++) {
      final y = (size.height / 10) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ========================================================================
/// HOW TO USE THIS TEST PAGE
/// ========================================================================
/// 
/// 1. Add this page to your app
/// 2. Navigate to it from anywhere
/// 3. Click different screen size buttons
/// 4. OBSERVE: Text position stays EXACTLY same relative to card!
/// 
/// Example navigation:
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (context) => JalCardTestPage()),
/// );
/// ```
/// 
/// ========================================================================