import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/kyc_models.dart';
import '../repositories/kyc_repository.dart';

class KYCController extends GetxController {
  final KYCRepository _kycRepository = KYCRepository();

  // Observables
  var kycSubmission = Rx<KYCSubmission?>(null);
  var documents = <KYCDocument>[].obs;
  var isLoading = false.obs;
  var isUploading = false.obs;
  var isSaving = false.obs;
  var errorMessage = Rx<String?>(null);
  var uploadProgress = 0.0.obs;

  // Local documents to be uploaded
  var selectedDocuments = <LocalKYCDocument>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadKYCStatus();
  }

  // Load KYC status
  Future<void> loadKYCStatus() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      kycSubmission.value = await _kycRepository.getKYCStatus();
      if (kycSubmission.value != null) {
        documents.value = kycSubmission.value!.documents;
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Upload document
  Future<bool> uploadDocument(
    String documentType,
    String filePath, {
    String? documentNumber,
  }) async {
    try {
      isUploading.value = true;
      errorMessage.value = null;

      final document = await _kycRepository.uploadDocument(
        documentType,
        filePath,
        documentNumber: documentNumber,
      );

      // Add to documents list
      documents.add(document);

      Get.showSnackbar(GetSnackBar(
        message: '${document.typeLabel} uploaded successfully!',
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to upload document',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  // Add document to local queue
  void addDocumentToQueue(LocalKYCDocument doc) {
    selectedDocuments.add(doc);
  }

  // Remove document from local queue
  void removeDocumentFromQueue(int index) {
    if (index >= 0 && index < selectedDocuments.length) {
      selectedDocuments.removeAt(index);
    }
  }

  // Upload all queued documents
  Future<bool> uploadQueuedDocuments() async {
    if (selectedDocuments.isEmpty) {
      errorMessage.value = 'Please select at least one document';
      return false;
    }

    try {
      isUploading.value = true;
      errorMessage.value = null;

      for (int i = 0; i < selectedDocuments.length; i++) {
        final doc = selectedDocuments[i];
        uploadProgress.value = (i + 1) / selectedDocuments.length;

        await uploadDocument(
          doc.type,
          doc.filePath,
          documentNumber: doc.documentNumber,
        );
      }

      selectedDocuments.clear();
      uploadProgress.value = 0;

      Get.showSnackbar(const GetSnackBar(
        message: 'All documents uploaded!',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  // Submit KYC for review
  Future<bool> submitKYC() async {
    try {
      isSaving.value = true;
      errorMessage.value = null;

      kycSubmission.value = await _kycRepository.submitKYC();

      Get.showSnackbar(const GetSnackBar(
        message: 'KYC submitted for review!',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to submit KYC',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Resubmit KYC after rejection
  Future<bool> resubmitKYC() async {
    try {
      isSaving.value = true;
      errorMessage.value = null;

      kycSubmission.value = await _kycRepository.resubmitKYC();

      Get.showSnackbar(const GetSnackBar(
        message: 'KYC resubmitted for review!',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to resubmit KYC',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Delete uploaded document
  Future<bool> deleteDocument(String documentId) async {
    try {
      await _kycRepository.deleteDocument(documentId);

      documents.removeWhere((doc) => doc.id == documentId);

      Get.showSnackbar(const GetSnackBar(
        message: 'Document deleted',
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to delete document',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    }
  }

  // Get status color
  Color getStatusColor(String status) {
    switch (status) {
      case 'APPROVED':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'REJECTED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get status icon
  IconData getStatusIcon(String status) {
    switch (status) {
      case 'APPROVED':
        return Icons.check_circle;
      case 'PENDING':
        return Icons.schedule;
      case 'REJECTED':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  // Clear error
  void clearError() {
    errorMessage.value = null;
  }
}
