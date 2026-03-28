import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jms/models/user_model.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/views/login_signup_screens/login.dart';
import 'package:jms/widgets/pass_field.dart';
import 'package:jms/widgets/simple_btn.dart';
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
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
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

    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }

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

      // ✅ CHANGE: zoneId should contain zone NAME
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

        // ✅ IMPORTANT: passing NAME in zoneId (e.g., "Gulshan")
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
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please correct the errors in the form")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Let\'s get started',
                style: TextStyle(fontFamily: 'semi-bold', fontSize: 24),
              ),
              const Text(
                'Create account to see our top picks for you!',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 16),
              _buildImagePicker(),
              const SizedBox(height: 14),
              _buildTextField(nameController, 'Name', Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(
                  addressController, 'Address', Icons.home_outlined),
              const SizedBox(height: 16),
              _buildTextField(
                  phoneNumberController, 'Phone Number', Icons.phone_outlined),
              const SizedBox(height: 16),
              _buildCategoryDropdown(),
              const SizedBox(height: 16),
              _buildTextField(
                  idCardNoController, 'ID Card No', Icons.credit_card_outlined),
              const SizedBox(height: 16),
              _buildReferralAndFetchZones(),
              const SizedBox(height: 16),
              _buildZoneDropdown(),
              const SizedBox(height: 16),
              _buildTextField(emailController, 'Email', Icons.email_outlined,
                  isEmail: true),
              const SizedBox(height: 16),
              PasswordField(
                controller: passwordController,
                label: 'Password',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Confrim Password is required";
                  } else if (value.length < 6) {
                    return "Password must be at least 6 characters";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: confirmPasswordController,
                label: 'Confrim Password',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Password is required";
                  } else if (value.length < 6) {
                    return "Password must be at least 6 characters";
                  } else if (value.trim() != passwordController.text.trim()) {
                    return "Passwords do not match";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildLocationField(),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SimpleButton(
                  btnName: isloading
                      ? const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Creating Account',
                                style: TextStyle(
                                  fontFamily: 'medium',
                                  fontSize: 18,
                                  letterSpacing: 0.8,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        )
                      : const Text(
                          'Create Account',
                          style: TextStyle(
                            fontFamily: 'medium',
                            fontSize: 18,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                  onPressed: registerCustomer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscureText = false,
    bool isEmail = false,
    bool isPassword = false,
    bool isConfirmPassword = false,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      decoration: style.inputTextFieldDecoration(label, icon),
      obscureText: obscureText,
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label is required';
        }
        if (isEmail && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
          return 'Please enter a valid email address';
        }
        if (isPassword && value.length < 6) {
          return 'Password must be at least 6 characters long';
        }
        if (isConfirmPassword && value != passwordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      items: const [
        DropdownMenuItem(value: 'domestic', child: Text('Domestic')),
        DropdownMenuItem(value: 'commercial', child: Text('Commercial')),
        DropdownMenuItem(value: 'corporate', child: Text('Corporate')),
      ],
      onChanged: (value) {
        setState(() {
          _selectedCategory = value!;
        });
      },
      decoration:
          style.inputTextFieldDecoration('Category', Icons.category_outlined),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Category is required';
        }
        return null;
      },
    );
  }

  Widget _buildReferralAndFetchZones() {
    final userVM = context.watch<UserViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          referralCodeController,
          'Referral Code',
          Icons.card_giftcard_outlined,
          onChanged: (_) {
            context.read<UserViewModel>().clearZones();
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 320,
          child: SimpleButton(
            btnName: userVM.isZonesLoading
                ? const Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Fetching Zones',
                          style: TextStyle(
                            fontFamily: 'medium',
                            fontSize: 18,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : const Text(
                    'Fetch Zones',
                    style: TextStyle(
                      fontFamily: 'medium',
                      fontSize: 18,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
            onPressed: _fetchZones,
          ),
        ),
        if (userVM.zonesError != null && userVM.zonesError!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            userVM.zonesError!,
            style: const TextStyle(color: Colors.red),
          ),
        ],
      ],
    );
  }

  Widget _buildZoneDropdown() {
    final userVM = context.watch<UserViewModel>();

    return DropdownButtonFormField<String>(
      initialValue: userVM.selectedZoneId,
      items: userVM.zones
          .map(
            (z) => DropdownMenuItem<String>(
              value: z.id.toString(), // dropdown value is id
              child: Text(z.name), // show name
            ),
          )
          .toList(),
      onChanged: (v) => userVM.setSelectedZoneId(v),
      decoration: style.inputTextFieldDecoration('Zone', Icons.map_outlined),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Zone is required';
        }
        return null;
      },
    );
  }

  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: locationController,
          decoration: style.inputTextFieldDecoration(
              'Location', Icons.location_on_outlined),
          readOnly: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Location is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 8),
        SimpleButton(
          width: 320,
          btnName: isGettingLocation
              ? const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Geting Current Location',
                        style: TextStyle(
                          fontFamily: 'medium',
                          fontSize: 18,
                          letterSpacing: 0.8,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              : const Text(
                  'Get Current Location',
                  style: TextStyle(
                    fontFamily: 'medium',
                    fontSize: 18,
                    letterSpacing: 0.8,
                    color: Colors.white,
                  ),
                ),
          onPressed: _getCurrentLocation,
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pickedImage != null
            ? Image.file(File(_pickedImage!.path), height: 150, width: 150)
            : const Text('No image selected'),
        const SizedBox(height: 8),
        SizedBox(
          width: 320,
          child: SimpleButton(
            btnName: isPickingImage
                ? const Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Selecting Profile Image',
                          style: TextStyle(
                            fontFamily: 'medium',
                            fontSize: 18,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : const Text(
                    'Select Profile Image',
                    style: TextStyle(
                      fontFamily: 'medium',
                      fontSize: 18,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
            onPressed: _pickImage,
          ),
        ),
      ],
    );
  }
}
