import 'package:flutter/material.dart';
import 'package:jms/models/user_model.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key, Title? title});
  final String title = '';
  static const String page_id = 'Account';

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  static const Color _navyBlue = Color(0xFF1A3D6E);
  static const Color _accentBlue = Color(0xFF1A73B0);

  final Uri _url = Uri.parse('https://jalmanagementsystem.com/');

  Future<void> _launchUrl() async {
    if (!await launchUrl(_url)) {
      throw Exception('Could not launch $_url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: _navyBlue,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Account',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: user == null
          ? const Center(child: Text('No user data available'))
          : _buildBody(context, user, userViewModel),
    );
  }

  Widget _buildBody(
      BuildContext context, User user, UserViewModel userViewModel) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Group 1: Account ──
          _groupLabel('Account'),
          _buildCard([
            _MenuItem(
              icon: Icons.person_outline,
              label: 'Personal Info',
              iconBg: const Color(0xFFE8F0FB),
              iconColor: _accentBlue,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.personalInfoPage),
            ),
            _MenuItem(
              icon: Icons.schedule_outlined,
              label: 'View Subscriptions',
              iconBg: const Color(0xFFE8F5E9),
              iconColor: const Color(0xFF2E7D32),
              onTap: () => Navigator.pushNamed(context, AppRoutes.viewsubs),
            ),
            _MenuItem(
              icon: Icons.credit_card_outlined,
              label: 'View JAL Card',
              iconBg: const Color(0xFFFFF8E1),
              iconColor: const Color(0xFFF9A825),
              onTap: () => Navigator.pushNamed(context, AppRoutes.jalCardPage),
              isLast: true,
            ),
          ]),

          const SizedBox(height: 16),

          // ── Group 2: Support ──
          _groupLabel('Support'),
          _buildCard([
            _MenuItem(
              icon: Icons.info_outline,
              label: 'About',
              iconBg: const Color(0xFFE8F0FB),
              iconColor: _accentBlue,
              onTap: _launchUrl,
            ),
            _MenuItem(
              icon: Icons.help_outline,
              label: 'Help',
              iconBg: const Color(0xFFF3E5F5),
              iconColor: const Color(0xFF7B1FA2),
              onTap: () => Navigator.pushNamed(context, AppRoutes.helpPage),
              isLast: true,
            ),
          ]),

          const SizedBox(height: 16),

          // ── Logout ──
          _buildCard([
            _MenuItem(
              icon: Icons.logout_outlined,
              label: 'Logout',
              iconBg: const Color(0xFFFDECEA),
              iconColor: const Color(0xFFE53935),
              labelColor: const Color(0xFFE53935),
              onTap: () async {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.loginPage,
                  (route) => false,
                );
                final userViewModel =
                    Provider.of<UserViewModel>(context, listen: false);
                await userViewModel.logoutUser();
              },
              isLast: true,
            ),
          ]),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _groupLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF888888),
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildCard(List<_MenuItem> items) {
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
        children: items.map((item) => _buildRow(item)).toList(),
      ),
    );
  }

  Widget _buildRow(_MenuItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: item.isLast
              ? null
              : const Border(bottom: BorderSide(color: Color(0xFFF5F5F5))),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: item.iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, size: 18, color: item.iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: item.labelColor ?? const Color(0xFF1A1A1A),
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 13,
              color:
                  item.labelColor?.withOpacity(0.6) ?? const Color(0xFFBBBBBB),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper class
class _MenuItem {
  final IconData icon;
  final String label;
  final Color iconBg;
  final Color iconColor;
  final Color? labelColor;
  final VoidCallback onTap;
  final bool isLast;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.iconBg,
    required this.iconColor,
    this.labelColor,
    required this.onTap,
    this.isLast = false,
  });
}
