class KYCDocument {
  final String id;
  final String type; // PASSPORT, DRIVING_LICENSE, ID_CARD, PROOF_OF_ADDRESS, BANK_STATEMENT
  final String? documentNumber;
  final String? imageUrl;
  final String status; // PENDING, APPROVED, REJECTED
  final String? rejectionReason;
  final DateTime? expiryDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  KYCDocument({
    required this.id,
    required this.type,
    this.documentNumber,
    this.imageUrl,
    required this.status,
    this.rejectionReason,
    this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
  });

  String get typeLabel {
    switch (type) {
      case 'PASSPORT':
        return 'Passport';
      case 'DRIVING_LICENSE':
        return 'Driving License';
      case 'ID_CARD':
        return 'ID Card';
      case 'PROOF_OF_ADDRESS':
        return 'Proof of Address';
      case 'BANK_STATEMENT':
        return 'Bank Statement';
      default:
        return type;
    }
  }

  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';
  bool get isPending => status == 'PENDING';

  factory KYCDocument.fromJson(Map<String, dynamic> json) {
    return KYCDocument(
      id: json['id'] ?? '',
      type: json['type'] ?? 'ID_CARD',
      documentNumber: json['documentNumber'],
      imageUrl: json['imageUrl'],
      status: json['status'] ?? 'PENDING',
      rejectionReason: json['rejectionReason'],
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class KYCSubmission {
  final String id;
  final String driverId;
  final List<KYCDocument> documents;
  final String overallStatus; // NOT_SUBMITTED, PENDING, APPROVED, REJECTED
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime? submittedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  KYCSubmission({
    required this.id,
    required this.driverId,
    required this.documents,
    required this.overallStatus,
    this.rejectionReason,
    this.approvedAt,
    this.submittedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isApproved => overallStatus == 'APPROVED';
  bool get isRejected => overallStatus == 'REJECTED';
  bool get isPending => overallStatus == 'PENDING';
  bool get isNotSubmitted => overallStatus == 'NOT_SUBMITTED';

  String get statusLabel {
    switch (overallStatus) {
      case 'APPROVED':
        return 'Verified';
      case 'PENDING':
        return 'Under Review';
      case 'REJECTED':
        return 'Rejected';
      case 'NOT_SUBMITTED':
        return 'Not Submitted';
      default:
        return overallStatus;
    }
  }

  factory KYCSubmission.fromJson(Map<String, dynamic> json) {
    return KYCSubmission(
      id: json['id'] ?? '',
      driverId: json['driverId'] ?? '',
      documents: json['documents'] != null
          ? (json['documents'] as List)
              .map((d) => KYCDocument.fromJson(d))
              .toList()
          : [],
      overallStatus: json['overallStatus'] ?? json['status'] ?? 'NOT_SUBMITTED',
      rejectionReason: json['rejectionReason'],
      approvedAt: json['approvedAt'] != null
          ? DateTime.parse(json['approvedAt'])
          : null,
      submittedAt: json['submittedAt'] != null
          ? DateTime.parse(json['submittedAt'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class LocalKYCDocument {
  final String type;
  final String filePath;
  final String? documentNumber;

  LocalKYCDocument({
    required this.type,
    required this.filePath,
    this.documentNumber,
  });
}
