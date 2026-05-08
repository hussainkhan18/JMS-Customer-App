import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jms/view_models/auth/otp_view_model.dart';
import 'package:jms/views/login_signup_screens/login.dart';
import 'package:provider/provider.dart';
import '../../helper/style.dart' as style;

class OtpVerifyPage extends StatefulWidget {
  final String email;

  const OtpVerifyPage({super.key, required this.email});

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends State<OtpVerifyPage> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late final OtpViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = OtpViewModel();
    _vm.init(); // same instance pe timer start hoga
  }

  @override
  void dispose() {
    _vm.dispose();
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  String get _otpValue => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    final success = await _vm.verifyOtp(widget.email, _otpValue);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_vm.successMessage ?? 'Email verified!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  Future<void> _resend() async {
    final message = await _vm.resendOtp(widget.email);

    if (!mounted) return;

    if (message != null) {
      for (final c in _controllers) c.clear();
      _focusNodes[0].requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _onChanged(String value, int index) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    // ❌ Auto verify removed — user must press Verify button
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(1, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: style.appColor),
        ),
        body: Consumer<OtpViewModel>(
          builder: (context, vm, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // ── Icon ──────────────────────────────────
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: style.appColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.mark_email_read_outlined,
                      color: style.appColor,
                      size: 28,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Verify your email',
                    style: TextStyle(fontFamily: 'semi-bold', fontSize: 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "We've sent a 6-digit OTP to",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  Text(
                    widget.email,
                    style: const TextStyle(
                      color: style.appColor,
                      fontFamily: 'semi-bold',
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── OTP Boxes ─────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      6,
                      (i) => _OtpBox(
                        controller: _controllers[i],
                        focusNode: _focusNodes[i],
                        onChanged: (v) => _onChanged(v, i),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Error Banner ──────────────────────────
                  if (vm.errorMessage != null) ...[
                    _MessageBanner(message: vm.errorMessage!, isError: true),
                    const SizedBox(height: 16),
                  ],

                  // ── Success Banner ────────────────────────
                  if (vm.successMessage != null) ...[
                    _MessageBanner(message: vm.successMessage!, isError: false),
                    const SizedBox(height: 16),
                  ],

                  // ── OTP Expired Banner ────────────────────
                  if (vm.isExpired &&
                      vm.errorMessage == null &&
                      vm.successMessage == null) ...[
                    _MessageBanner(
                      message: 'Your OTP has expired. Please resend a new one.',
                      isError: true,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Verifying Indicator ───────────────────
                  if (vm.isVerifying) ...[
                    const Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: style.appColor,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Verifying...',
                            style: TextStyle(
                              color: style.appColor,
                              fontFamily: 'medium',
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Verify Button ─────────────────────────
                  if (!vm.isVerifying) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: vm.isResending ? null : _verify,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: style.appColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              style.appColor.withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontFamily: 'semi-bold',
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── Timer + Resend ────────────────────────
                  Center(
                    child: vm.isResending
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: style.appColor,
                              strokeWidth: 2,
                            ),
                          )
                        : vm.canResend
                            // Timer khatam — resend button enable
                            ? OutlinedButton(
                                onPressed: vm.isVerifying ? null : _resend,
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: style.appColor, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 28, vertical: 10),
                                ),
                                child: const Text(
                                  'Resend OTP',
                                  style: TextStyle(
                                    color: style.appColor,
                                    fontFamily: 'semi-bold',
                                    fontSize: 15,
                                  ),
                                ),
                              )
                            // Timer chal raha — countdown show karo
                            : Column(
                                children: [
                                  Text(
                                    'Resend OTP in',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatTimer(vm.resendSeconds),
                                    style: const TextStyle(
                                      color: style.appColor,
                                      fontFamily: 'semi-bold',
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Reusable Widgets ───────────────────────────────────────────

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 52,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          fontSize: 20,
          fontFamily: 'semi-bold',
          color: Colors.black,
        ),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: style.appColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  final String message;
  final bool isError;

  const _MessageBanner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final color = isError ? Colors.red : Colors.green;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: color.shade700,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color.shade700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
