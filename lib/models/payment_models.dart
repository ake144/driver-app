class Transaction {
  final String id;
  final String type; // ORDER_DELIVERY, BONUS, ADJUSTMENT, WITHDRAWAL
  final String status; // COMPLETED, PENDING, FAILED, CANCELLED
  final double amount;
  final String? description;
  final String? orderId;
  final String? referenceNumber;
  final DateTime createdAt;
  final DateTime? completedAt;

  Transaction({
    required this.id,
    required this.type,
    required this.status,
    required this.amount,
    this.description,
    this.orderId,
    this.referenceNumber,
    required this.createdAt,
    this.completedAt,
  });

  String get typeLabel {
    switch (type) {
      case 'ORDER_DELIVERY':
        return 'Order Delivery';
      case 'BONUS':
        return 'Bonus';
      case 'ADJUSTMENT':
        return 'Adjustment';
      case 'WITHDRAWAL':
        return 'Withdrawal';
      default:
        return type;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'COMPLETED':
        return 'Completed';
      case 'PENDING':
        return 'Pending';
      case 'FAILED':
        return 'Failed';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  bool get isCompleted => status == 'COMPLETED';
  bool get isPending => status == 'PENDING';
  bool get isFailed => status == 'FAILED';
  bool get isCancelled => status == 'CANCELLED';

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? '',
      type: json['type'] ?? 'ORDER_DELIVERY',
      status: json['status'] ?? 'PENDING',
      amount: (json['amount'] ?? 0).toDouble(),
      description: json['description'],
      orderId: json['orderId'],
      referenceNumber: json['referenceNumber'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
    );
  }
}

class Withdrawal {
  final String id;
  final double amount;
  final String status; // PENDING, APPROVED, PROCESSING, COMPLETED, REJECTED, CANCELLED
  final String? bankName;
  final String? accountNumber;
  final String? accountHolder;
  final String? rejectionReason;
  final DateTime requestedAt;
  final DateTime? processedAt;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Withdrawal({
    required this.id,
    required this.amount,
    required this.status,
    this.bankName,
    this.accountNumber,
    this.accountHolder,
    this.rejectionReason,
    required this.requestedAt,
    this.processedAt,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return 'Pending';
      case 'APPROVED':
        return 'Approved';
      case 'PROCESSING':
        return 'Processing';
      case 'COMPLETED':
        return 'Completed';
      case 'REJECTED':
        return 'Rejected';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';
  bool get isProcessing => status == 'PROCESSING';
  bool get isCompleted => status == 'COMPLETED';
  bool get isRejected => status == 'REJECTED';
  bool get isCancelled => status == 'CANCELLED';

  factory Withdrawal.fromJson(Map<String, dynamic> json) {
    return Withdrawal(
      id: json['id'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'PENDING',
      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      accountHolder: json['accountHolder'],
      rejectionReason: json['rejectionReason'],
      requestedAt: DateTime.parse(json['requestedAt'] ?? DateTime.now().toIso8601String()),
      processedAt: json['processedAt'] != null
          ? DateTime.parse(json['processedAt'])
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class PaymentStats {
  final double totalEarnings;
  final double availableBalance;
  final double pendingBalance;
  final double totalWithdrawn;
  final int totalDeliveries;
  final int thisMonthDeliveries;
  final double thisMonthEarnings;

  PaymentStats({
    required this.totalEarnings,
    required this.availableBalance,
    required this.pendingBalance,
    required this.totalWithdrawn,
    required this.totalDeliveries,
    required this.thisMonthDeliveries,
    required this.thisMonthEarnings,
  });

  factory PaymentStats.fromJson(Map<String, dynamic> json) {
    return PaymentStats(
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      availableBalance: (json['availableBalance'] ?? 0).toDouble(),
      pendingBalance: (json['pendingBalance'] ?? 0).toDouble(),
      totalWithdrawn: (json['totalWithdrawn'] ?? 0).toDouble(),
      totalDeliveries: json['totalDeliveries'] ?? 0,
      thisMonthDeliveries: json['thisMonthDeliveries'] ?? 0,
      thisMonthEarnings: (json['thisMonthEarnings'] ?? 0).toDouble(),
    );
  }
}

class WithdrawalRequest {
  final double amount;
  final String? notes;

  WithdrawalRequest({
    required this.amount,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'notes': notes,
  };
}
