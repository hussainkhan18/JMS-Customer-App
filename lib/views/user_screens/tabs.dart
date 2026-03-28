import 'package:flutter/material.dart' hide Badge;
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/view_models/chat_view_model.dart';
import 'package:jms/views/user_screens/account.dart';
import 'package:jms/views/user_screens/cart.dart';
import 'package:jms/views/user_screens/chatscreen.dart';
import 'package:jms/views/user_screens/order.dart';
import 'package:jms/views/user_screens/shop.dart';
import 'package:jms/views/user_screens/subscription.dart';
import 'package:provider/provider.dart';
import '/helper/style.dart' as style;
import '/helper/badge.dart';

class UserTabs extends StatefulWidget {
  final int initialIndex;
  const UserTabs({super.key, this.initialIndex = 0});

  @override
  State<UserTabs> createState() => _UserTabsState();
}

class _UserTabsState extends State<UserTabs> {
  late int _currentIndex;
  // Single ChatViewModel instance that lives in the tab screen
  late ChatViewModel _chatViewModel;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    // Create ChatViewModel instance
    _chatViewModel = ChatViewModel();

    // Start polling for messages in background (even when not on chat tab)
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    final user = userViewModel.currentUser;
    if (user != null && user.id != null) {
      // Poll every 5 seconds in background
      _chatViewModel.startPolling(user.id!,
          interval: const Duration(seconds: 5));
    }
  }

  @override
  void dispose() {
    // Stop polling when tab screen is disposed
    _chatViewModel.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.currentUser;

    if (user == null || user.id == null) {
      return const Center(
        child: Text('Please log in', style: TextStyle(color: Colors.red)),
      );
    }

    return MultiProvider(
      providers: [
        // Provide the ChatViewModel to the entire tab tree
        ChangeNotifierProvider.value(value: _chatViewModel),
      ],
      child: DefaultTabController(
        length: 6,
        initialIndex: _currentIndex,
        child: Scaffold(
          backgroundColor: Colors.white,
          // Wrap TabBar with Consumer to reactively show/hide badge
          bottomNavigationBar: Consumer<ChatViewModel>(
            builder: (context, chatVM, child) {
              return TabBar(
                labelColor: style.appColor,
                unselectedLabelColor: const Color.fromARGB(255, 122, 122, 122),
                indicatorColor: Colors.transparent,
                labelStyle:
                    const TextStyle(fontFamily: 'regular', fontSize: 10),
                onTap: (index) {
                  setState(() => _currentIndex = index);
                },
                tabs: [
                  const Tab(
                      icon: Icon(Icons.storefront_outlined), text: 'Shop'),
                  const Tab(
                      icon: Icon(Icons.shopping_bag_outlined), text: 'Cart'),
                  const Tab(
                      icon: Icon(Icons.local_mall_outlined), text: 'Orders'),

                  // BADGE TAB - Shows red dot when there are unread messages
                  Badge(
                    show: chatVM.unreadCount > 0,
                    child: const Tab(
                      icon: Icon(Icons.message_outlined),
                      text: 'Chat',
                    ),
                  ),

                  const Tab(
                      icon: Icon(Icons.star_outline), text: 'Subscription'),
                  const Tab(icon: Icon(Icons.people_outline), text: 'Account'),
                ],
              );
            },
          ),
          body: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ShopPage(),
              CartPage(),
              const OrderPage(),
              // Chat screen uses the provided ChatViewModel
              ChatScreenWithBadge(
                customerId: user.id!,
                referralCode: user.referralCode ?? '7483',
              ),
              const Subscription(),
              AccountPage(),
            ],
          ),
        ),
      ),
    );
  }
}
