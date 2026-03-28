class Message {
  final int? id;
  final String? staffMessage;
  final String? customerMessage;
  final String? file;
  final DateTime? timestamp;
  final String? senderType;

  Message({
    this.id,
    this.staffMessage,
    this.customerMessage,
    this.file,
    this.timestamp,
    this.senderType,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      staffMessage: json['message'],
      customerMessage: json['customer_message'],
      file: json['file'],
      timestamp: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      senderType: json['sender_type'],
    );
  }
}
