class Transaction {
  final String id;
  final String groupId;
  final String? userId;
  final String transactionType;
  final double amount;
  final String currency;
  final String status;
  final String? paymentMethod;
  final String? referenceNumber;
  final String? receiptUrl;
  final String? description;
  final String? processedBy;
  final DateTime transactionDate;
  final DateTime? processedAt;
  final String? notes;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.groupId,
    this.userId,
    required this.transactionType,
    required this.amount,
    this.currency = 'UGX',
    required this.status,
    this.paymentMethod,
    this.referenceNumber,
    this.receiptUrl,
    this.description,
    this.processedBy,
    required this.transactionDate,
    this.processedAt,
    this.notes,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      userId: json['user_id'] as String?,
      transactionType: json['transaction_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'UGX',
      status: json['status'] as String,
      paymentMethod: json['payment_method'] as String?,
      referenceNumber: json['reference_number'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      description: json['description'] as String?,
      processedBy: json['processed_by'] as String?,
      transactionDate: DateTime.parse(json['transaction_date'] as String),
      processedAt: json['processed_at'] != null
          ? DateTime.parse(json['processed_at'] as String)
          : null,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'user_id': userId,
      'transaction_type': transactionType,
      'amount': amount,
      'currency': currency,
      'status': status,
      'payment_method': paymentMethod,
      'reference_number': referenceNumber,
      'receipt_url': receiptUrl,
      'description': description,
      'processed_by': processedBy,
      'transaction_date': transactionDate.toIso8601String(),
      'processed_at': processedAt?.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
