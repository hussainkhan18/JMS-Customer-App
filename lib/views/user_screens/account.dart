import 'package:flutter/material.dart';
import 'package:jms/helper/style.dart' as style;
import 'package:jms/models/user_model.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/views/user_screens/help.dart';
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(color: style.appColor),
        title: const Text('Account'),
        centerTitle: false,
        titleTextStyle: style.pageTitle(),
      ),
      body: _buildBody(user),
    );
  }

  Widget _buildBody(User? user) {
    if (user == null) {
      return const Center(child: Text('No user data available'));
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.personalInfoPage);
            },
            child: _buildRow('Personal Info'),
          ),
          InkWell(
            onTap: () {
              _launchUrl();
            },
            child: _buildRow('About'),
          ),
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.helpPage);
            },
            child: _buildRow('Help'),
          ),
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.viewsubs);
            },
            child: _buildRow('View Subscriptions'),
          ),
          InkWell(
            onTap: () async {
              // ✅ Pehle navigate karo, phir logout karo
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.loginPage,
                (route) => false,
              );
              // Navigate hone ke baad logout
              final userViewModel =
                  Provider.of<UserViewModel>(context, listen: false);
              await userViewModel.logoutUser();
            },
            child: _buildRow('Logout'),
          ),
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.jalCardPage);
            },
            child: _buildRow('View JAL Card'),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String val) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(val),
          const Icon(Icons.keyboard_arrow_right, color: Colors.grey)
        ],
      ),
    );
  }
}
