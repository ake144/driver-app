class Order {
  final String id;
  final String orderNumber;
  final String customerId;
  final String? customerName;
  final String? customerEmail;
  final String? customerPhone;
  final String? deliveryAddress;
  final String? deliveryCity;
  final String? deliveryZipCode;
  final String? deliveryCountry;
  final double totalAmount;
  final String status; // PENDING, ACCEPTED, PICKED_UP, ON_THE_WAY, DELIVERED, CANCELLED
  final List<OrderItem>? items;
  final PaymentInfo? paymentInfo;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deliveryDate;
  final String? notes;

  Order({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.deliveryAddress,
    this.deliveryCity,
    this.deliveryZipCode,
    this.deliveryCountry,
    required this.totalAmount,
    required this.status,
    this.items,
    this.paymentInfo,
    required this.createdAt,
    required this.updatedAt,
    this.deliveryDate,
    this.notes,
  });

  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return 'Pending';
      case 'ACCEPTED':
        return 'Accepted';
      case 'PICKED_UP':
        return 'Picked Up';
      case 'ON_THE_WAY':
        return 'On The Way';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  bool get isPending => status == 'PENDING';
  bool get isAccepted => status == 'ACCEPTED';
  bool get isPickedUp => status == 'PICKED_UP';
  bool get isOnTheWay => status == 'ON_THE_WAY';
  bool get isDelivered => status == 'DELIVERED';
  bool get isCancelled => status == 'CANCELLED';

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      orderNumber: json['orderNumber'] ?? json['order_number'] ?? '',
      customerId: json['customerId'] ?? json['customer_id'] ?? '',
      customerName: json['customerName'] ?? json['customer_name'],
      customerEmail: json['customerEmail'] ?? json['customer_email'],
      customerPhone: json['customerPhone'] ?? json['customer_phone'],
      deliveryAddress: json['deliveryAddress'] ?? json['delivery_address'],
      deliveryCity: json['deliveryCity'] ?? json['delivery_city'],
      deliveryZipCode: json['deliveryZipCode'] ?? json['delivery_zip_code'],
      deliveryCountry: json['deliveryCountry'] ?? json['delivery_country'],
      totalAmount: (json['totalAmount'] ?? json['total_amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'PENDING',
      items: json['items'] != null
          ? (json['items'] as List)
              .map((item) => OrderItem.fromJson(item))
              .toList()
          : null,
      paymentInfo: json['paymentInfo'] != null
          ? PaymentInfo.fromJson(json['paymentInfo'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      deliveryDate: json['deliveryDate'] != null
          ? DateTime.parse(json['deliveryDate'])
          : null,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'orderNumber': orderNumber,
    'customerId': customerId,
    'customerName': customerName,
    'customerEmail': customerEmail,
    'customerPhone': customerPhone,
    'deliveryAddress': deliveryAddress,
    'deliveryCity': deliveryCity,
    'deliveryZipCode': deliveryZipCode,
    'deliveryCountry': deliveryCountry,
    'totalAmount': totalAmount,
    'status': status,
    'notes': notes,
  };
}

class OrderItem {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final String? image;

  OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.image,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? '',
      productId: json['productId'] ?? json['product_id'] ?? '',
      productName: json['productName'] ?? json['product_name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      image: json['image'],
    );
  }
}

class PaymentInfo {
  final String method; // CARD, CASH, WALLET
  final String status; // PENDING, COMPLETED, FAILED
  final double amount;
  final DateTime? paidAt;

  PaymentInfo({
    required this.method,
    required this.status,
    required this.amount,
    this.paidAt,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      method: json['method'] ?? 'CASH',
      status: json['status'] ?? 'PENDING',
      amount: (json['amount'] ?? 0).toDouble(),
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'])
          : null,
    );
  }
}
