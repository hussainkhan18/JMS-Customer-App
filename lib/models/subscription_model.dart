class SubscriptionRequest {
  final int customerId;
  final int itemId;
  final int buyingQuantity;
  final String timeStart;
  final String timeEnd;
  final String address;
  final String? notes;
  final String? day_of_week;
  final int? day_of_month;
  final String paymentType;

  SubscriptionRequest({
    required this.customerId,
    required this.itemId,
    required this.buyingQuantity,
    required this.timeStart,
    required this.timeEnd,
    required this.address,
    this.notes,
    this.day_of_week,
    this.day_of_month,
    required this.paymentType,
  });

  Map<String, dynamic> toJson() {
    final data = {
      "customer_id": customerId,
      "item_id": itemId,
      "buying_quantity": buyingQuantity,
      "time_start": timeStart,
      "time_end": timeEnd,
      "address": address,
      "payment_type": paymentType,
    };
    if (day_of_week != null) data["day_of_week"] = day_of_week!;
    if (day_of_month != null) data["day_of_month"] = day_of_month!;
    if (notes != null) data["notes"] = notes!;
    return data;
  }
}

class Subscription {
  final int id;
  final int itemId;
  final String itemName;
  final int customerId;
  final int buyingQuantity;
  final String frequency;
  final String timeStart;
  final String timeEnd;

  final String? dayOfWeek; // matches API: day_of_week
  final int? dayOfMonth; // matches API: day_of_month
  final String? address;
  final String? notes;

  final String status;
  final String createdAt; // matches API: created_at
  final String updatedAt; // matches API: updated_at

  Subscription({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.customerId,
    required this.buyingQuantity,
    required this.frequency,
    required this.timeStart,
    required this.timeEnd,
    this.dayOfWeek,
    this.dayOfMonth,
    this.address,
    this.notes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      itemId: json['item_id'] is int
          ? json['item_id']
          : int.tryParse(json['item_id'].toString()) ?? 0,

      // item can be null, so keep it safe
      itemName: (json['item']?['name'] ?? '').toString(),

      customerId: json['customer_id'] is int
          ? json['customer_id']
          : int.tryParse(json['customer_id'].toString()) ?? 0,
      buyingQuantity: json['buying_quantity'] is int
          ? json['buying_quantity']
          : int.tryParse(json['buying_quantity'].toString()) ?? 0,

      frequency: (json['frequency'] ?? '').toString(),
      timeStart: (json['time_start'] ?? '').toString(),
      timeEnd: (json['time_end'] ?? '').toString(),

      // correct keys from API
      dayOfWeek: json['day_of_week']?.toString(),

      // day_of_month can be int or null (or sometimes string in some APIs)
      dayOfMonth: json['day_of_month'] == null
          ? null
          : int.tryParse(json['day_of_month'].toString()),

      address: json['address']?.toString(),
      notes: json['notes']?.toString(),

      status: (json['status'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      updatedAt: (json['updated_at'] ?? '').toString(),
    );
  }
}
