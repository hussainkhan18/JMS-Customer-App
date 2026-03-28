import 'package:flutter/material.dart';
// import 'package:jms/routes/app_routes.dart';
import 'package:jms/view_models/subs_view_model.dart';
import 'package:jms/views/user_screens/tabs.dart';
import 'package:provider/provider.dart';
import '/helper/style.dart' as style;

class ViewSubs extends StatefulWidget {
  final int customerId;
  const ViewSubs({super.key, required this.customerId});

  @override
  State<ViewSubs> createState() => _ViewSubsState();
}

class _ViewSubsState extends State<ViewSubs> {
  String _selectedTab = 'Active';
  Set<int> _updatingSubscriptionIds =
      {}; // ✅ Track which subs are updating (int type)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint(
          'Navigating to ViewSubs with customerId: ${widget.customerId}');
      Provider.of<SubscriptionViewModel>(context, listen: false)
          .fetchSubscriptionsDetail(widget.customerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Subscriptions'),
        backgroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: style.pageTitle(),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: Colors.black),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserTabs(initialIndex: 0),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Consumer<SubscriptionViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.errorMessage.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "No subscriptions found.",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        viewModel.fetchSubscriptionsDetail(widget.customerId),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Retry'),
                  ),
                  if (viewModel.errorMessage.contains('No subscriptions found'))
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: ElevatedButton(
                        // ✅ CHANGE 1: Was Navigator.pushNamed(context, AppRoutes.subscriptionpage)
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const UserTabs(initialIndex: 4),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                        ),
                        child: const Text('Create a Subscription'),
                      ),
                    ),
                ],
              ),
            );
          }
          final subscriptions = _selectedTab == 'Active'
              ? viewModel.subscriptions
                  .where((sub) => sub.status == 'active')
                  .toList()
              : viewModel.subscriptions
                  .where((sub) => sub.status == 'inactive')
                  .toList();
          return Column(
            children: [
              Container(
                decoration: style.bottomBorder(),
                child: Row(
                  children: [
                    Expanded(child: _buildSingleSegment('Active')),
                    Expanded(child: _buildSingleSegment('Inactive')),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await Provider.of<SubscriptionViewModel>(context,
                            listen: false)
                        .fetchSubscriptionsDetail(widget.customerId);
                  },
                  child: subscriptions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'No ${_selectedTab.toLowerCase()} subscriptions found',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                // ✅ CHANGE 2: Was Navigator.pushNamed(context, AppRoutes.subscriptionpage)
                                onPressed: () {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const UserTabs(initialIndex: 4),
                                    ),
                                    (route) => false,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                ),
                                child: const Text('Create a Subscription'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(8.0),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: subscriptions.length,
                          itemBuilder: (context, index) {
                            final subscription = subscriptions[index];
                            return InkWell(
                              onTap: () {
                                // TODO: Navigate to SubscriptionDetailPage when implemented
                              },
                              child: Card(
                                elevation: 0,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Container(
                                  decoration: style.shadowContainer(
                                    startColor: Colors.white,
                                    endColor:
                                        const Color.fromRGBO(227, 242, 253, 1),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Subscription # ${index + 1}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Chip(
                                                  label: Text(
                                                    subscription.status
                                                        .capitalize(),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  backgroundColor:
                                                      subscription.status ==
                                                              'active'
                                                          ? Colors.green
                                                          : Colors.red,
                                                ),
                                                const SizedBox(width: 8),
                                                Switch(
                                                  value: subscription.status ==
                                                      'active',
                                                  activeThumbColor:
                                                      Colors.green,
                                                  inactiveTrackColor:
                                                      Colors.red,
                                                  onChanged:
                                                      _updatingSubscriptionIds
                                                              .contains(
                                                                  subscription
                                                                      .id)
                                                          ? null // ✅ Disable switch during update
                                                          : (value) async {
                                                              final newStatus =
                                                                  value
                                                                      ? 'active'
                                                                      : 'inactive';

                                                              // ✅ Save reference BEFORE async
                                                              final viewModel =
                                                                  Provider.of<
                                                                      SubscriptionViewModel>(
                                                                context,
                                                                listen: false,
                                                              );

                                                              setState(() {
                                                                _updatingSubscriptionIds.add(
                                                                    subscription
                                                                        .id);
                                                              });

                                                              try {
                                                                await viewModel
                                                                    .updateSubscriptionStatus(
                                                                  subscription
                                                                      .id,
                                                                  newStatus,
                                                                  widget
                                                                      .customerId,
                                                                );

                                                                // ✅ Only show snack if still mounted
                                                                if (mounted) {
                                                                  ScaffoldMessenger.of(
                                                                          context)
                                                                      .showSnackBar(
                                                                    SnackBar(
                                                                      content:
                                                                          Text(
                                                                        'Subscription status updated to ${newStatus.capitalize()}',
                                                                        style: const TextStyle(
                                                                            color:
                                                                                Colors.white),
                                                                      ),
                                                                      backgroundColor:
                                                                          Colors
                                                                              .green,
                                                                      // newStatus ==
                                                                      //         'active'
                                                                      //     ? Colors
                                                                      //         .green
                                                                      //     : Colors
                                                                      //         .red,
                                                                      duration: const Duration(
                                                                          seconds:
                                                                              3),
                                                                    ),
                                                                  );
                                                                }
                                                              } finally {
                                                                // ✅ Always remove from updating set
                                                                if (mounted) {
                                                                  setState(() {
                                                                    _updatingSubscriptionIds
                                                                        .remove(
                                                                            subscription.id);
                                                                  });
                                                                }
                                                              }
                                                            },
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                            'Subscription ID: ${subscription.id}'),
                                        Text('Item: ${subscription.itemName}'),
                                        Text(
                                            'Quantity: ${subscription.buyingQuantity}'),
                                        Text(
                                            'Frequency: ${subscription.frequency.capitalize()}'),
                                        if (subscription.dayOfWeek != null)
                                          Text(
                                              'Day of Week: ${subscription.dayOfWeek!.capitalize()}'),
                                        if (subscription.dayOfMonth != null)
                                          Text(
                                              'Day of Month: ${subscription.dayOfMonth}'),
                                        Text(
                                            'Time: ${subscription.timeStart} - ${subscription.timeEnd}'),
                                        if (subscription.address != null)
                                          Text(
                                              'Address: ${subscription.address}'),
                                        if (subscription.notes != null)
                                          Text('Notes: ${subscription.notes}'),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Created: ${_formatDate(subscription.createdAt)}',
                                          style: TextStyle(
                                              color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSingleSegment(String val) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = val;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: singleSegment(val),
        child: Text(
          val,
          textAlign: TextAlign.center,
          style: segmentText(val),
        ),
      ),
    );
  }

  BoxDecoration singleSegment(String val) {
    return BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: val == _selectedTab ? style.appColor : Colors.transparent,
          width: 2,
        ),
      ),
    );
  }

  TextStyle segmentText(String val) {
    return TextStyle(
      fontSize: 16,
      fontFamily: 'medium',
      color: val == _selectedTab ? style.appColor : Colors.grey,
    );
  }

  String _formatDate(String dateTime) {
    final parsedDate = DateTime.parse(dateTime);
    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
