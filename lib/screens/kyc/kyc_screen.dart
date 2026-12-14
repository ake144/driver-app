import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/kyc_controller.dart';
import '../../models/kyc_models.dart';

class KYCScreen extends StatefulWidget {
  const KYCScreen({Key? key}) : super(key: key);

  @override
  State<KYCScreen> createState() => _KYCScreenState();
}

class _KYCScreenState extends State<KYCScreen> {
  final kycController = Get.put(KYCController());
  final ImagePicker _imagePicker = ImagePicker();

  final documentTypes = [
    'PASSPORT',
    'DRIVING_LICENSE',
    'ID_CARD',
    'PROOF_OF_ADDRESS',
    'BANK_STATEMENT',
  ];

  final documentTypeLabels = {
    'PASSPORT': 'Passport',
    'DRIVING_LICENSE': 'Driving License',
    'ID_CARD': 'ID Card',
    'PROOF_OF_ADDRESS': 'Proof of Address',
    'BANK_STATEMENT': 'Bank Statement',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Verification'),
        elevation: 0,
      ),
      body: Obx(() {
        if (kycController.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading KYC status...',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final submission = kycController.kycSubmission.value;

        if (submission == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
                const SizedBox(height: 16),
                Text(
                  'Failed to load KYC status',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: kycController.loadKYCStatus,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: kycController.loadKYCStatus,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Card
                  _buildStatusCard(context, submission),
                  const SizedBox(height: 24),

                  // Error Message
                  if (kycController.errorMessage.value != null)
                    _buildErrorCard(context),
                  const SizedBox(height: 16),

                  // Requirements
                  _buildRequirementsSection(context),
                  const SizedBox(height: 24),

                  // Upload Section
                  if (!submission.isApproved) ...[
                    _buildUploadSection(context),
                    const SizedBox(height: 24),
                  ],

                  // Uploaded Documents
                  _buildDocumentsSection(context),
                  const SizedBox(height: 24),

                  // Action Buttons
                  if (!submission.isApproved) _buildActionButtons(context),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStatusCard(BuildContext context, KYCSubmission submission) {
    final color = kycController.getStatusColor(submission.overallStatus);
    final icon = kycController.getStatusIcon(submission.overallStatus);

    return Card(
      color: color.withAlpha(25),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 32, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verification Status',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        submission.statusLabel,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (submission.isRejected) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withAlpha(100)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rejection Reason',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      submission.rejectionReason ?? 'Not specified',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.red[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (submission.isPending) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your KYC is being reviewed. This may take 2-3 business days.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (submission.isApproved) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your KYC has been verified. You can now accept all orders.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.green[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withAlpha(25),
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              kycController.errorMessage.value!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Required Documents',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRequirement('A valid ID (Passport, Driving License, or ID Card)'),
              const SizedBox(height: 8),
              _buildRequirement('Proof of Address (Utility Bill or Bank Statement)'),
              const SizedBox(height: 8),
              _buildRequirement('Clear photos of all documents'),
              const SizedBox(height: 8),
              _buildRequirement('Readable text without glare'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequirement(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('✓ ', style: TextStyle(color: Colors.green, fontSize: 16)),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[700],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Documents',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => _showDocumentPicker(context),
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Add Document'),
          ),
        ),
        const SizedBox(height: 16),
        // Selected documents preview
        Obx(() {
          if (kycController.selectedDocuments.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  'No documents selected',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ),
            );
          }

          return Column(
            children: List.generate(
              kycController.selectedDocuments.length,
              (index) => _buildSelectedDocumentCard(context, index),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSelectedDocumentCard(BuildContext context, int index) {
    final doc = kycController.selectedDocuments[index];
    final fileName = doc.filePath.split('/').last;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.description_outlined),
        title: Text(
          documentTypeLabels[doc.type] ?? doc.type,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => kycController.removeDocumentFromQueue(index),
        ),
      ),
    );
  }

  void _showDocumentPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Document Type',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: documentTypes.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final type = documentTypes[index];
                  return ListTile(
                    title: Text(documentTypeLabels[type] ?? type),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Get.back();
                      _pickDocument(type);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDocument(String documentType) async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (file != null) {
        // Show dialog to enter document number if needed
        if (documentType == 'PASSPORT' ||
            documentType == 'DRIVING_LICENSE' ||
            documentType == 'ID_CARD') {
          _showDocumentNumberDialog(documentType, file.path);
        } else {
          kycController.addDocumentToQueue(
            LocalKYCDocument(
              type: documentType,
              filePath: file.path,
            ),
          );
        }
      }
    } catch (e) {
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to pick image: ${e.toString()}',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
    }
  }

  void _showDocumentNumberDialog(String documentType, String filePath) {
    final controller = TextEditingController();
    final label = documentType == 'PASSPORT'
        ? 'Passport Number'
        : documentType == 'DRIVING_LICENSE'
            ? 'License Number'
            : 'ID Number';

    Get.dialog(
      AlertDialog(
        title: Text('Enter $label'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              kycController.addDocumentToQueue(
                LocalKYCDocument(
                  type: documentType,
                  filePath: filePath,
                  documentNumber: controller.text.isNotEmpty
                      ? controller.text
                      : null,
                ),
              );
              Get.back();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection(BuildContext context) {
    return Obx(() {
      if (kycController.documents.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Uploaded Documents',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...kycController.documents.map(
            (doc) => _buildDocumentCard(context, doc),
          ),
        ],
      );
    });
  }

  Widget _buildDocumentCard(BuildContext context, KYCDocument doc) {
    final color = kycController.getStatusColor(doc.status);
    final icon = kycController.getStatusIcon(doc.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.typeLabel,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              doc.status,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!doc.isApproved)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => kycController.deleteDocument(doc.id),
                  ),
              ],
            ),
            if (doc.isRejected) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha(25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Reason: ${doc.rejectionReason ?? 'Not specified'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red[600],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Obx(() {
      final submission = kycController.kycSubmission.value;
      if (submission == null) return const SizedBox.shrink();

      if (submission.isNotSubmitted || submission.isRejected) {
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: kycController.isUploading.value ||
                        kycController.selectedDocuments.isEmpty
                    ? null
                    : () => kycController.uploadQueuedDocuments(),
                child: kycController.isUploading.value
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                        strokeWidth: 2,
                      ),
                    )
                    : const Text('Upload Documents'),
              ),
            ),
            if (kycController.documents.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: kycController.isSaving.value
                      ? null
                      : () => kycController.submitKYC(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: kycController.isSaving.value
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          strokeWidth: 2,
                        ),
                      )
                      : const Text('Submit for Review'),
                ),
              ),
            ],
          ],
        );
      }

      return const SizedBox.shrink();
    });
  }
}
