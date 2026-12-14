import '../models/kyc_models.dart';

class KYCRepository {
  // Get KYC submission status
  Future<KYCSubmission> getKYCStatus() async {
    throw Exception('KYC services are not available yet.');
  }

  // Upload single KYC document
  Future<KYCDocument> uploadDocument(
    String documentType,
    String filePath, {
    String? documentNumber,
  }) async {
    throw Exception('KYC services are not available yet.');
  }

  // Submit KYC (mark as ready for review)
  Future<KYCSubmission> submitKYC() async {
    throw Exception('KYC services are not available yet.');
  }

  // Resubmit KYC after rejection
  Future<KYCSubmission> resubmitKYC() async {
    throw Exception('KYC services are not available yet.');
  }

  // Delete uploaded document
  Future<void> deleteDocument(String documentId) async {
    throw Exception('KYC services are not available yet.');
  }
}
