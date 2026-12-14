class LoginRequest {
  final String phone;
  final String password;

  LoginRequest({
    required this.phone,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'password': password,
  };
}

class LoginResponse {
  final String token;
  final String refreshToken;
  final Driver driver;

  LoginResponse({
    required this.token,
    required this.refreshToken,
    required this.driver,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] ?? json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      driver: Driver.fromJson(json['user'] ?? json['driver'] ?? {}),
    );
  }
}

class Driver {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? address;
  final String? profileImage;
  final String userType;
  final bool isActive;
  final KYCStatus? kycStatus;
  final double totalEarnings;
  final double currentBalance;
  final DateTime createdAt;
  final DateTime updatedAt;

  Driver({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.address,
    this.profileImage,
    required this.userType,
    required this.isActive,
    this.kycStatus,
    this.totalEarnings = 0.0,
    this.currentBalance = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: (json['id'] ?? '').toString(),
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      profileImage: json['image'] ?? json['profileImage'],
      // The backend's User model returns the field as `role` (upper-case,
      // e.g. "DRIVER"/"CUSTOMER"/"ADMIN"); `userType` is kept as a fallback
      // only in case an older backend response still uses it.
      userType: (json['role'] ?? json['userType'] ?? 'DRIVER').toString(),
      isActive: json['isActive'] ?? false,
      kycStatus: json['kycStatus'] != null
          ? KYCStatus.fromJson(json['kycStatus'])
          : null,
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'address': address,
    'profileImage': profileImage,
    'role': userType,
    'isActive': isActive,
    'totalEarnings': totalEarnings,
    'currentBalance': currentBalance,
  };
}

class KYCStatus {
  final String id;
  final String status; // PENDING, APPROVED, REJECTED
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  KYCStatus({
    required this.id,
    required this.status,
    this.rejectionReason,
    this.approvedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isApproved => status == 'APPROVED';
  bool get isPending => status == 'PENDING';
  bool get isRejected => status == 'REJECTED';

  factory KYCStatus.fromJson(Map<String, dynamic> json) {
    return KYCStatus(
      id: (json['id'] ?? '').toString(),
      status: json['status'] ?? 'PENDING',
      rejectionReason: json['rejectionReason'],
      approvedAt: json['approvedAt'] != null
          ? DateTime.parse(json['approvedAt'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
