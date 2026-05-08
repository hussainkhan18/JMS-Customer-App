import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jms/models/user_model.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/views/login_signup_screens/otp_verify_page.dart';
import 'package:jms/widgets/pass_field.dart';
import 'package:provider/provider.dart';
import '../../helper/style.dart' as style;

class SignupPage extends StatefulWidget {
  const SignupPage({super.key, Title? title});
  final String title = '';
  static const String page_id = 'Register';

  @override
  State<SignupPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  bool isloading = false;
  bool isGettingLocation = false;
  bool isPickingImage = false;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController idCardNoController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController referralCodeController = TextEditingController();

  String _selectedCategory = 'domestic';
  double? _latitude;
  double? _longitude;

  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;

  // ── same appColor blue ──
  static const Color _blue = Color(0xFF1A3A5C);
  static const Color _bgColor = Color(0xFFEFF3F8);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserViewModel>().clearZones();
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    locationController.dispose();
    phoneNumberController.dispose();
    idCardNoController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    referralCodeController.dispose();
    super.dispose();
  }

  // ── ALL LOGIC SAME ─────────────────────────────────────

  Future<void> _getCurrentLocation() async {
    setState(() => isGettingLocation = true);

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => isGettingLocation = false);
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => isGettingLocation = false);
      return Future.error('Location permissions are permanently denied.');
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
      locationController.text = 'Lat: $_latitude, Long: $_longitude';
      isGettingLocation = false;
    });
  }

  Future<void> _pickImage() async {
    setState(() => isPickingImage = true);
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _pickedImage = image);
    setState(() => isPickingImage = false);
  }

  Future<void> _fetchZones() async {
    final code = referralCodeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter Referral Code first")),
      );
      return;
    }
    await context.read<UserViewModel>().fetchZonesByReferralCode(code);
    final err = context.read<UserViewModel>().zonesError;
    if (err != null && err.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> registerCustomer() async {
    final userViewModel = context.read<UserViewModel>();

    if (_formKey.currentState!.validate()) {
      final selectedZoneId = userViewModel.selectedZoneId;
      if (selectedZoneId == null || selectedZoneId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fetch and select a Zone")),
        );
        return;
      }

      String selectedZoneName = "";
      try {
        final z = userViewModel.zones.firstWhere(
          (zone) => zone.id.toString() == selectedZoneId,
        );
        selectedZoneName = z.name;
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Selected zone not found. Fetch zones again.")),
        );
        return;
      }

      setState(() => isloading = true);

      User user = User(
        name: nameController.text,
        address: addressController.text,
        phoneNumber: phoneNumberController.text,
        category: _selectedCategory,
        idCardNo: idCardNoController.text,
        email: emailController.text,
        password: passwordController.text,
        confirmPassword: confirmPasswordController.text,
        referralCode: referralCodeController.text,
        zoneId: selectedZoneName,
        latitude: _latitude.toString(),
        longitude: _longitude.toString(),
        profile_image: _pickedImage?.path,
      );

      String result = await userViewModel.registerUser(user, _pickedImage);
      setState(() => isloading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result),
          backgroundColor:
              result.contains("successful") ? Colors.green : Colors.red,
        ),
      );

      if (result.contains('Registration successful')) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OtpVerifyPage(email: emailController.text.trim()),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please correct the errors in the form")),
      );
    }
  }

  // ── BUILD ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bgColor,
        iconTheme: const IconThemeData(color: _blue),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── PAGE HEADER ──────────────────────────────
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _blue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      'assets/images/app_icon_one.png',
                      width: 26,
                      height: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Account',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: _blue,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Sign up to access JWDS',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── SECTION 1: Personal Details ──────────────
              _buildSectionCard(
                step: 1,
                title: 'Personal Details',
                children: [
                  _buildImagePickerTile(),
                  const SizedBox(height: 12),
                  _buildTextField(nameController, 'Name', Icons.person_outline),
                  const SizedBox(height: 12),
                  _buildTextField(
                      addressController, 'Address', Icons.home_outlined),
                  const SizedBox(height: 12),
                  _buildTextField(phoneNumberController, 'Phone Number',
                      Icons.phone_outlined),
                  const SizedBox(height: 12),
                  _buildCategoryDropdown(),
                  const SizedBox(height: 12),
                  _buildTextField(idCardNoController, 'ID Card No',
                      Icons.credit_card_outlined),
                ],
              ),

              const SizedBox(height: 12),

              // ── SECTION 2: Account Credentials ──────────
              _buildSectionCard(
                step: 2,
                title: 'Account Credentials',
                children: [
                  _buildTextField(
                      emailController, 'Email', Icons.email_outlined,
                      isEmail: true),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: passwordController,
                    label: 'Password',
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Password is required';
                      if (value.length < 6)
                        return 'Password must be at least 6 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: confirmPasswordController,
                    label: 'Confirm Password',
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Confirm Password is required';
                      if (value.length < 6)
                        return 'Must be at least 6 characters';
                      if (value.trim() != passwordController.text.trim())
                        return 'Passwords do not match';
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── SECTION 3: Zone & Location ───────────────
              _buildSectionCard(
                step: 3,
                title: 'Zone & Location',
                children: [
                  _buildReferralAndFetchZones(),
                  const SizedBox(height: 12),
                  _buildZoneDropdown(),
                  const SizedBox(height: 12),
                  _buildLocationField(),
                ],
              ),

              const SizedBox(height: 24),

              // ── CREATE ACCOUNT BUTTON ────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isloading ? null : registerCustomer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: _blue.withOpacity(0.5),
                  ),
                  child: isloading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'CREATE ACCOUNT',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // ── SIGN IN ROW ──────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account?",
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(left: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Sign in',
                      style: TextStyle(
                        color: _blue,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── SECTION CARD WRAPPER ───────────────────────────────
  Widget _buildSectionCard({
    required int step,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade100),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _blue,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$step',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _blue,
                  ),
                ),
              ],
            ),
          ),
          // Section content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  // ── IMAGE PICKER TILE ──────────────────────────────────
  Widget _buildImagePickerTile() {
    return GestureDetector(
      onTap: isPickingImage ? null : _pickImage,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            // Preview or placeholder
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _pickedImage != null
                  ? Image.file(
                      File(_pickedImage!.path),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 48,
                      height: 48,
                      color: Colors.grey.shade100,
                      child: const Icon(Icons.person_outline,
                          color: Colors.grey, size: 24),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _pickedImage != null
                        ? 'Profile image selected'
                        : 'Select Profile Image',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _pickedImage != null ? _blue : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _pickedImage != null
                        ? 'Tap to change'
                        : 'Tap to pick from gallery',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            isPickingImage
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child:
                        CircularProgressIndicator(strokeWidth: 2, color: _blue),
                  )
                : Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  // ── TEXT FIELD ─────────────────────────────────────────
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isEmail = false,
    bool obscureText = false,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      onChanged: onChanged,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
      decoration: style.inputTextFieldDecoration(label, icon),
      validator: (value) {
        if (value == null || value.isEmpty) return '$label is required';
        if (isEmail && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
          return 'Please enter a valid email address';
        }
        return null;
      },
    );
  }

  // ── CATEGORY DROPDOWN ──────────────────────────────────
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      decoration:
          style.inputTextFieldDecoration('Category', Icons.category_outlined),
      items: const [
        DropdownMenuItem(value: 'domestic', child: Text('Domestic')),
        DropdownMenuItem(value: 'commercial', child: Text('Commercial')),
        DropdownMenuItem(value: 'corporate', child: Text('Corporate')),
      ],
      onChanged: (value) => setState(() => _selectedCategory = value!),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Category is required';
        return null;
      },
    );
  }

  // ── REFERRAL + FETCH ZONES ─────────────────────────────
  Widget _buildReferralAndFetchZones() {
    final userVM = context.watch<UserViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          referralCodeController,
          'Referral Code',
          Icons.card_giftcard_outlined,
          onChanged: (_) => context.read<UserViewModel>().clearZones(),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: userVM.isZonesLoading ? null : _fetchZones,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _blue),
              foregroundColor: _blue,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: userVM.isZonesLoading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child:
                        CircularProgressIndicator(strokeWidth: 2, color: _blue),
                  )
                : const Text(
                    'Fetch Zones',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
          ),
        ),
        if (userVM.zonesError != null && userVM.zonesError!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(userVM.zonesError!,
              style: const TextStyle(color: Colors.red, fontSize: 12)),
        ],
      ],
    );
  }

  // ── ZONE DROPDOWN ──────────────────────────────────────
  Widget _buildZoneDropdown() {
    final userVM = context.watch<UserViewModel>();
    return DropdownButtonFormField<String>(
      initialValue: userVM.selectedZoneId,
      decoration: style.inputTextFieldDecoration('Zone', Icons.map_outlined),
      items: userVM.zones
          .map((z) => DropdownMenuItem<String>(
                value: z.id.toString(),
                child: Text(z.name),
              ))
          .toList(),
      onChanged: (v) => userVM.setSelectedZoneId(v),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Zone is required';
        return null;
      },
    );
  }

  // ── LOCATION FIELD ─────────────────────────────────────
  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: locationController,
          readOnly: true,
          decoration: style.inputTextFieldDecoration(
              'Location', Icons.location_on_outlined),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Location is required';
            return null;
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isGettingLocation ? null : _getCurrentLocation,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _blue),
              foregroundColor: _blue,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: isGettingLocation
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child:
                        CircularProgressIndicator(strokeWidth: 2, color: _blue),
                  )
                : const Icon(Icons.my_location, size: 16),
            label: Text(
              isGettingLocation
                  ? 'Getting Location...'
                  : 'Get Current Location',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
