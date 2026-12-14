class DriverProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? address;
  final String? city;
  final String? country;
  final String? profileImage;
  final String userType;
  final bool isActive;
  final KYCInfo? kycInfo;
  final double totalEarnings;
  final double currentBalance;
  final String? bankAccount;
  final String? bankName;
  final DateTime createdAt;
  final DateTime updatedAt;

  DriverProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.address,
    this.city,
    this.country,
    this.profileImage,
    required this.userType,
    required this.isActive,
    this.kycInfo,
    this.totalEarnings = 0.0,
    this.currentBalance = 0.0,
    this.bankAccount,
    this.bankName,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  factory DriverProfile.fromJson(Map<String, dynamic> json) {
    return DriverProfile(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      city: json['city'],
      country: json['country'],
      profileImage: json['image'] ?? json['profileImage'],
      // Backend returns `role`, not `userType` — see auth_models.dart.
      userType: (json['role'] ?? json['userType'] ?? 'DRIVER').toString(),
      isActive: json['isActive'] ?? false,
      kycInfo:
          json['kycInfo'] != null ? KYCInfo.fromJson(json['kycInfo']) : null,
      totalEarnings: (json['totalEarnings'] ?? 0).toDouble(),
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      bankAccount: json['bankAccount'],
      bankName: json['bankName'],
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt:
          DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'country': country,
        'profileImage': profileImage,
        'role': userType,
        'isActive': isActive,
        'totalEarnings': totalEarnings,
        'currentBalance': currentBalance,
        'bankAccount': bankAccount,
        'bankName': bankName,
      };
}

class KYCInfo {
  final String id;
  final String status; // PENDING, APPROVED, REJECTED, NOT_SUBMITTED
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime? submittedAt;
  final List<String>? documentUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  KYCInfo({
    required this.id,
    required this.status,
    this.rejectionReason,
    this.approvedAt,
    this.submittedAt,
    this.documentUrls,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';
  bool get isNotSubmitted => status == 'NOT_SUBMITTED';

  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return 'Pending Review';
      case 'APPROVED':
        return 'Verified';
      case 'REJECTED':
        return 'Rejected';
      case 'NOT_SUBMITTED':
        return 'Not Submitted';
      default:
        return status;
    }
  }

  factory KYCInfo.fromJson(Map<String, dynamic> json) {
    return KYCInfo(
      id: json['id'] ?? '',
      status: json['status'] ?? 'NOT_SUBMITTED',
      rejectionReason: json['rejectionReason'],
      approvedAt: json['approvedAt'] != null
          ? DateTime.parse(json['approvedAt'])
          : null,
      submittedAt: json['submittedAt'] != null
          ? DateTime.parse(json['submittedAt'])
          : null,
      documentUrls: json['documentUrls'] != null
          ? List<String>.from(json['documentUrls'])
          : null,
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt:
          DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class UpdateProfileRequest {
  final String firstName;
  final String lastName;
  final String? phone;

  UpdateProfileRequest({
    required this.firstName,
    required this.lastName,
    this.phone,
  });

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
      };
}
