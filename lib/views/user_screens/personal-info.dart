import 'package:flutter/material.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/views/user_screens/edit_profile_screen.dart';
import 'package:provider/provider.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  static const Color _navyBlue = Color(0xFF1A3D6E);
  static const Color _accentBlue = Color(0xFF1A73B0);

  @override
  void initState() {
    super.initState();
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    userViewModel.loadUserFromPreferences();
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _navyBlue),
        title: const Text(
          'Personal Info',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        centerTitle: false,
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(context, userViewModel),
    );
  }

  Widget _buildBody(BuildContext context, UserViewModel userViewModel) {
    final user = userViewModel.currentUser!;

    return RefreshIndicator(
      onRefresh: () async {
        await userViewModel.loadUserFromPreferences();
        setState(() {});
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          children: [
            // ── Profile Card ──
            _buildProfileCard(context, user, userViewModel),
            const SizedBox(height: 12),

            // ── Contact Details Card ──
            _buildSectionCard(
              title: 'Contact Details',
              fields: [
                _FieldData(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: user.email,
                ),
                _FieldData(
                  icon: Icons.phone_outlined,
                  label: 'Phone Number',
                  value: user.phoneNumber,
                ),
                _FieldData(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: user.address,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Account Details Card ──
            _buildSectionCard(
              title: 'Account Details',
              fields: [
                _FieldData(
                  icon: Icons.person_outline,
                  label: 'Name',
                  value: user.name,
                ),
                _FieldData(
                  icon: Icons.category_outlined,
                  label: 'Category',
                  value: user.category,
                ),
                _FieldData(
                  icon: Icons.badge_outlined,
                  label: 'ID Card No',
                  value: user.idCardNo,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(
      BuildContext context, user, UserViewModel userViewModel) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _navyBlue,
              boxShadow: [
                BoxShadow(
                  color: _navyBlue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: user.profile_image != null &&
                      user.profile_image!.isNotEmpty
                  ? Image.network(
                      // ✅ Full URL check
                      user.profile_image!.startsWith('http')
                          ? '${user.profile_image}?t=${DateTime.now().millisecondsSinceEpoch}'
                          : 'https://jalmanagementsystem.com/public/uploads/${user.profile_image}?t=${DateTime.now().millisecondsSinceEpoch}',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person,
                        size: 28,
                        color: Colors.white,
                      ),
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : const Icon(
                              Icons.person,
                              size: 28,
                              color: Colors.white,
                            ),
                    )
                  : const Icon(Icons.person, size: 28, color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),

          // Name
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 8, bottom: 8, top: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBDD3F5)),
              ),
              child: Text(
                user.name.isNotEmpty
                    ? user.name[0].toUpperCase() + user.name.substring(1)
                    : '',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _navyBlue,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Edit FAB
          GestureDetector(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfilePage(userId: user.id ?? 0),
                ),
              );
              if (result == true) {
                await userViewModel.loadUserFromPreferences();
                setState(() {});
              }
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _navyBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _navyBlue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.edit_outlined,
                  size: 17, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<_FieldData> fields,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _accentBlue,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),

          // Fields
          ...fields.asMap().entries.map((entry) {
            final isLast = entry.key == fields.length - 1;
            return _buildFieldRow(entry.value, isLast: isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildFieldRow(_FieldData field, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFF5F5F5))),
      ),
      child: Row(
        children: [
          // Icon box
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0FB),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(field.icon, size: 17, color: _accentBlue),
          ),
          const SizedBox(width: 12),

          // Label + Value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFAAAAAA),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  field.value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Helper class for field data
class _FieldData {
  final IconData icon;
  final String label;
  final String value;

  const _FieldData({
    required this.icon,
    required this.label,
    required this.value,
  });
}
