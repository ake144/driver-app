class OrderStatusUpdate {
  final String orderId;
  final String newStatus; // ACCEPTED, PICKED_UP, ON_THE_WAY, DELIVERED
  final String? notes;
  final double? latitude;
  final double? longitude;
  final String? proofImageUrl;
  final DateTime? estimatedDeliveryTime;

  OrderStatusUpdate({
    required this.orderId,
    required this.newStatus,
    this.notes,
    this.latitude,
    this.longitude,
    this.proofImageUrl,
    this.estimatedDeliveryTime,
  });

  Map<String, dynamic> toJson() => {
    'orderId': orderId,
    'status': newStatus,
    'notes': notes,
    'latitude': latitude,
    'longitude': longitude,
    'proofImageUrl': proofImageUrl,
    'estimatedDeliveryTime': estimatedDeliveryTime?.toIso8601String(),
  };
}

class DeliveryProof {
  final String id;
  final String orderId;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String? recipientName;
  final String? recipientPhone;
  final String? notes;
  final DateTime createdAt;

  DeliveryProof({
    required this.id,
    required this.orderId,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    this.recipientName,
    this.recipientPhone,
    this.notes,
    required this.createdAt,
  });

  factory DeliveryProof.fromJson(Map<String, dynamic> json) {
    return DeliveryProof(
      id: json['id'] ?? '',
      orderId: json['orderId'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      recipientName: json['recipientName'],
      recipientPhone: json['recipientPhone'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class LocationData {
  final double latitude;
  final double longitude;
  final double? accuracy;
  final double? altitude;
  final double? speed;
  final DateTime timestamp;

  LocationData({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.altitude,
    this.speed,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
    'altitude': altitude,
    'speed': speed,
    'timestamp': timestamp.toIso8601String(),
  };

  String get coordinates => '$latitude, $longitude';

  String get accuracyLabel {
    if (accuracy == null) return 'Unknown';
    if (accuracy! < 5) return 'Very High';
    if (accuracy! < 10) return 'High';
    if (accuracy! < 50) return 'Medium';
    return 'Low';
  }
}

class StatusUpdateHistory {
  final String id;
  final String orderId;
  final String previousStatus;
  final String newStatus;
  final LocationData? location;
  final String? notes;
  final DateTime updatedAt;

  StatusUpdateHistory({
    required this.id,
    required this.orderId,
    required this.previousStatus,
    required this.newStatus,
    this.location,
    this.notes,
    required this.updatedAt,
  });

  factory StatusUpdateHistory.fromJson(Map<String, dynamic> json) {
    return StatusUpdateHistory(
      id: json['id'] ?? '',
      orderId: json['orderId'] ?? '',
      previousStatus: json['previousStatus'] ?? '',
      newStatus: json['newStatus'] ?? '',
      location: json['location'] != null
          ? LocationData(
              latitude: (json['location']['latitude'] ?? 0).toDouble(),
              longitude: (json['location']['longitude'] ?? 0).toDouble(),
              accuracy: json['location']['accuracy']?.toDouble(),
              altitude: json['location']['altitude']?.toDouble(),
              speed: json['location']['speed']?.toDouble(),
              timestamp: DateTime.parse(json['location']['timestamp'] ?? DateTime.now().toIso8601String()),
            )
          : null,
      notes: json['notes'],
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
