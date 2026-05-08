class JalCardResponse {
  final bool status;
  final String customerName;
  final List<JalCard> data;

  JalCardResponse({
    required this.status,
    required this.customerName,
    required this.data,
  });

  factory JalCardResponse.fromJson(Map<String, dynamic> json) {
    return JalCardResponse(
      status: json['status'] ?? false,
      customerName: json['customer_name'] ?? '',
      data: json['data'] != null
          ? (json['data'] as List).map((e) => JalCard.fromJson(e)).toList()
          : [],
    );
  }
}

class JalCard {
  final int id;
  final String cardNo;
  final double amount;
  final double expense;
  final int customerId;
  final String expiredDate;
  final int createdBy;
  final int isActive;
  final String createdAt;
  final String updatedAt;
  final Customer? customer;

  JalCard({
    required this.id,
    required this.cardNo,
    required this.amount,
    required this.expense,
    required this.customerId,
    required this.expiredDate,
    required this.createdBy,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.customer,
  });

  factory JalCard.fromJson(Map<String, dynamic> json) {
    return JalCard(
      id: int.tryParse(json['id'].toString()) ?? 0,
      cardNo: json['card_no']?.toString() ?? '',
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      expense: double.tryParse(json['expense'].toString()) ?? 0.0,
      customerId: int.tryParse(json['customer_id'].toString()) ?? 0,
      expiredDate: json['expired_date'] ?? '',
      createdBy: int.tryParse(json['created_by'].toString()) ?? 0,
      isActive: int.tryParse(json['is_active'].toString()) ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      customer:
          json['customer'] != null ? Customer.fromJson(json['customer']) : null,
    );
  }

  // ✅ Helper methods for card display

  /// Get formatted card number (XXXX XXXX XXXX XXXX)
  String get formattedCardNo {
    if (cardNo.length < 10) return cardNo;

    // Pad to 16 digits if needed
    final padded = cardNo.padLeft(16, '0');

    return '${padded.substring(0, 4)} '
        '${padded.substring(4, 8)} '
        '${padded.substring(8, 12)} '
        '${padded.substring(12, 16)}';
  }

  /// Get wallet balance (amount - expense)
  double get walletBalance => amount - expense;

  String get amountBalance => amount.toStringAsFixed(1);

  /// Get formatted wallet balance
  String get formattedWalletBalance => walletBalance.toStringAsFixed(2);

  /// Get formatted expiry date (DD MMM YYYY)
  String get formattedExpiryDate {
    try {
      final date = DateTime.parse(expiredDate);
      final months = [
        'JAN',
        'FEB',
        'MAR',
        'APR',
        'MAY',
        'JUN',
        'JUL',
        'AUG',
        'SEP',
        'OCT',
        'NOV',
        'DEC'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  /// Check if card is expired
  bool get isExpired {
    try {
      final date = DateTime.parse(expiredDate);
      return date.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  /// Check if card is active and not expired
  bool get isValid => isActive == 1 && !isExpired;
}

class Customer {
  final int id;
  final String name;

  Customer({
    required this.id,
    required this.name,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
    );
  }
}
