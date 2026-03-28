// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jms/helper/style.dart' as style;
import 'package:jms/helper/snackbar_helper.dart';
import 'package:jms/models/user_model.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:jms/view_models/subs_view_model.dart';
import 'package:provider/provider.dart';

enum PaymentType { jalCard, cash, creditCard }

class Subscription extends StatefulWidget {
  const Subscription({super.key});

  @override
  State<Subscription> createState() => _SubscriptionState();
}

class _SubscriptionState extends State<Subscription> {
  String? tabID;
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  Item? selectedProduct;
  String? selectedDay;
  String? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  PaymentType _paymentType = PaymentType.jalCard;

  @override
  void initState() {
    super.initState();

    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    final user = userViewModel.currentUser;
    final vm = Provider.of<SubscriptionViewModel>(context, listen: false);

    // Initialize tabID to 'Daily' by default
    tabID = 'Daily';

    vm.fetchItems(user?.referralCode ?? '');
    vm.fetchSubscriptions(user?.referralCode ?? '').then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          // Set tab to the first active subscription if available, otherwise keep 'Daily'
          if (vm.activeSubscriptions.isNotEmpty) {
            tabID = vm.activeSubscriptions[0];
          }
        });
      });
    });
  }

  @override
  void dispose() {
    quantityController.dispose();
    addressController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<SubscriptionViewModel>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text('Subscription'),
        centerTitle: false,
        titleTextStyle: style.pageTitle(),
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(vm),
    );
  }

  Widget _buildBody(SubscriptionViewModel vm) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    _tabBar(vm),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: _buildForm(vm),
                      ),
                    ),
                    _subscribeButton(vm),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tabBar(SubscriptionViewModel vm) {
    final subscriptionTypes = ['Daily', 'Weekly', 'Monthly'];

    return Container(
      decoration: style.bottomBorder(),
      child: Row(
        children: subscriptionTypes.map((val) {
          return Expanded(child: _buildSingleSegment(val));
        }).toList(),
      ),
    );
  }

  Widget _buildSingleSegment(String val) {
    final bool isSelected = val == tabID;
    return InkWell(
      onTap: () => setState(() => tabID = val),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? style.appColor : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          val,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'medium',
            color: isSelected ? style.appColor : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildForm(SubscriptionViewModel vm) {
    if (tabID == null) {
      return const SizedBox();
    }
    switch (tabID) {
      case 'Daily':
        return _dailyForm(vm);
      case 'Weekly':
        return _weeklyForm(vm);
      case 'Monthly':
        return _monthlyForm(vm);
      default:
        return const SizedBox();
    }
  }

  Widget _dailyForm(SubscriptionViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Select Product'),
        _productDropdown(vm),
        _fieldLabel('Add Quantity'),
        _textField(quantityController, 'Enter quantity'),
        _fieldLabel('Select Timing Range'),
        _timeRangePicker(),
        _fieldLabel('Delivery Address *'),
        _textField(addressController, 'Enter delivery address'),
        _fieldLabel('Payment Method *'),
        _buildPaymentMethod(),
        _fieldLabel('Notes (Optional)'),
        _textField(notesController, 'Enter notes (optional)'),
      ],
    );
  }

  Widget _weeklyForm(SubscriptionViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Select Product'),
        _productDropdown(vm),
        _fieldLabel('Add Quantity'),
        _textField(quantityController, 'Enter quantity'),
        _fieldLabel('Select Day'),
        DropdownButtonFormField<String>(
          initialValue: selectedDay,
          decoration: _dropdownStyle(),
          hint: const Text('Select day'),
          items: [
            'Monday',
            'Tuesday',
            'Wednesday',
            'Thursday',
            'Friday',
            'Saturday',
            'Sunday'
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (val) => setState(() => selectedDay = val),
        ),
        const SizedBox(height: 16),
        _fieldLabel('Select Timing Range'),
        _timeRangePicker(),
        _fieldLabel('Delivery Address *'),
        _textField(addressController, 'Enter delivery address'),
        _fieldLabel('Payment Method *'),
        _buildPaymentMethod(),
        _fieldLabel('Notes (Optional)'),
        _textField(notesController, 'Enter notes (optional)'),
      ],
    );
  }

  Widget _monthlyForm(SubscriptionViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Select Product'),
        _productDropdown(vm),
        _fieldLabel('Add Quantity'),
        _textField(quantityController, 'Enter quantity'),
        _fieldLabel('Select Date'),
        DropdownButtonFormField<String>(
          initialValue: selectedDate,
          decoration: _dropdownStyle(),
          hint: const Text('Select date (1st - 31st)'),
          items: List.generate(
            31,
            (index) => DropdownMenuItem(
              value: '${index + 1}',
              child: Text('${index + 1}${_getOrdinalSuffix(index + 1)}'),
            ),
          ),
          onChanged: (val) => setState(() => selectedDate = val),
        ),
        const SizedBox(height: 16),
        _fieldLabel('Select Timing Range'),
        _timeRangePicker(),
        _fieldLabel('Delivery Address *'),
        _textField(addressController, 'Enter delivery address'),
        _fieldLabel('Payment Method *'),
        _buildPaymentMethod(),
        _fieldLabel('Notes (Optional)'),
        _textField(notesController, 'Enter notes (optional)'),
      ],
    );
  }

  Widget _productDropdown(SubscriptionViewModel vm) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<Item>(
        initialValue: selectedProduct,
        decoration: _dropdownStyle(),
        hint: const Text('Select product'),
        items: vm.items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item.name),
                ))
            .toList(),
        onChanged: (val) => setState(() => selectedProduct = val),
      ),
    );
  }

  Widget _textField(TextEditingController controller, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: controller,
        keyboardType: controller == quantityController
            ? TextInputType.number
            : TextInputType.text,
        inputFormatters: controller == quantityController
            ? [FilteringTextInputFormatter.digitsOnly]
            : [],
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontFamily: 'medium', fontSize: 14),
      ),
    );
  }

  Widget _timeRangePicker() {
    String timeLabel = 'Select time range';
    if (startTime != null && endTime != null) {
      timeLabel = '${startTime!.format(context)} - ${endTime!.format(context)}';
    }

    return InkWell(
      onTap: () async {
        final start = await showTimePicker(
          context: context,
          initialTime: startTime ?? TimeOfDay.now(),
        );
        if (start != null) {
          final end = await showTimePicker(
            context: context,
            initialTime: endTime ?? start,
          );
          if (end != null) {
            setState(() {
              startTime = start;
              endTime = end;
            });
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, color: Colors.grey),
            const SizedBox(width: 8),
            Text(timeLabel, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  InputDecoration _dropdownStyle() {
    return InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  Widget _buildPaymentMethod() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Material(
        elevation: 0.5,
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RadioListTile<PaymentType>(
                activeColor: style.appColor,
                title: const Row(
                  children: [
                    Icon(Icons.card_membership_rounded, color: style.appColor),
                    SizedBox(width: 8),
                    Text('JAL-Card',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                value: PaymentType.jalCard,
                groupValue: _paymentType,
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _paymentType = val);
                },
              ),
              RadioListTile<PaymentType>(
                activeColor: Colors.green,
                title: const Row(
                  children: [
                    Icon(Icons.attach_money, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Cash On Delivery',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                value: PaymentType.cash,
                groupValue: _paymentType,
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _paymentType = val);
                },
              ),
              RadioListTile<PaymentType>(
                value: PaymentType.creditCard,
                groupValue: _paymentType,
                onChanged: null, // 🔥 DISABLED / FROZEN
                title: const Row(
                  children: [
                    Icon(Icons.credit_card, color: Colors.grey),
                    SizedBox(width: 8),
                    Text(
                      'Credit Card',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getOrdinalSuffix(int number) {
    if (number >= 11 && number <= 13) return 'th';
    switch (number % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  Widget _subscribeButton(SubscriptionViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: style.appColor,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            elevation: 2,
          ),
          onPressed: vm.isLoading ? null : _onSubscribe,
          child: const Text(
            'Subscribe',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'medium',
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  void _onSubscribe() async {
    debugPrint("Btn tapped");

    final vm = Provider.of<SubscriptionViewModel>(context, listen: false);
    final userVM = Provider.of<UserViewModel>(context, listen: false);

    if (selectedProduct == null ||
        quantityController.text.isEmpty ||
        startTime == null ||
        endTime == null ||
        addressController.text.isEmpty ||
        (tabID == 'Weekly' && selectedDay == null) ||
        (tabID == 'Monthly' && selectedDate == null)) {
      showWarningSnackbar(
        context,
        'Please fill all required fields',
      );
      return;
    }

    final customerId = userVM.currentUser?.id;
    if (customerId == null) {
      showErrorSnackbar(
        context,
        'User not logged in',
      );
      return;
    }

    String timeStart =
        "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}";
    String timeEnd =
        "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}";

    // Validate time range - start time must be different from end time
    if (timeStart == timeEnd) {
      showWarningSnackbar(
        context,
        'Start time and end time must be different',
      );
      return;
    }

    // Validate that end time is after start time
    final startTimeMinutes = startTime!.hour * 60 + startTime!.minute;
    final endTimeMinutes = endTime!.hour * 60 + endTime!.minute;

    if (endTimeMinutes <= startTimeMinutes) {
      showWarningSnackbar(
        context,
        'End time must be after start time',
      );
      return;
    }

    // Convert payment type enum to API string value
    final paymentTypeValue =
        _paymentType == PaymentType.jalCard ? 'jal_card' : 'cash';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      bool success = false;

      if (tabID == 'Daily') {
        success = await vm.createDailySubscription(
          customerId: customerId,
          itemId: selectedProduct!.id!,
          quantity: int.parse(quantityController.text),
          timeStart: timeStart,
          timeEnd: timeEnd,
          address: addressController.text,
          paymentType: paymentTypeValue,
          notes: notesController.text.isEmpty ? null : notesController.text,
        );
      } else if (tabID == 'Weekly') {
        success = await vm.createWeeklySubscription(
          customerId: customerId,
          itemId: selectedProduct!.id!,
          quantity: int.parse(quantityController.text),
          dayOfWeek: selectedDay!.toLowerCase(),
          timeStart: timeStart,
          timeEnd: timeEnd,
          address: addressController.text,
          paymentType: paymentTypeValue,
          notes: notesController.text.isEmpty ? null : notesController.text,
        );
      } else if (tabID == 'Monthly') {
        success = await vm.createMonthlySubscription(
          customerId: customerId,
          itemId: selectedProduct!.id!,
          quantity: int.parse(quantityController.text),
          dayOfMonth: int.parse(selectedDate!),
          timeStart: timeStart,
          timeEnd: timeEnd,
          address: addressController.text,
          paymentType: paymentTypeValue,
          notes: notesController.text.isEmpty ? null : notesController.text,
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }

      if (success) {
        setState(() {
          selectedProduct = null;
          quantityController.clear();
          addressController.clear();
          notesController.clear();
          startTime = null;
          endTime = null;
          selectedDay = null;
          selectedDate = null;
          _paymentType = PaymentType.jalCard;
        });

        showSuccessSnackbar(
          context,
          'Subscription created successfully!',
        );
      } else {
        showErrorSnackbar(
          context,
          'Failed to create subscription. Please try again.',
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
      }
      showErrorSnackbar(
        context,
        'Error: ${e.toString()}',
      );
    }
  }
}
