import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/payment_models.dart';
import '../repositories/payment_repository.dart';

class PaymentController extends GetxController {
  final PaymentRepository _paymentRepository = PaymentRepository();

  // Observables
  var stats = Rx<PaymentStats?>(null);
  var transactions = <Transaction>[].obs;
  var withdrawals = <Withdrawal>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var isSaving = false.obs;
  var errorMessage = Rx<String?>(null);
  var selectedTab = Rx<String>('transactions'); // transactions or withdrawals

  int transactionPage = 1;
  int withdrawalPage = 1;
  int itemsPerPage = 20;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  // Load initial data
  Future<void> loadData() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      // Load stats
      try {
        stats.value = await _paymentRepository.getPaymentStats();
      } catch (e) {
        print('Error loading stats: $e');
      }

      // Load transactions
      transactions.value = await _paymentRepository.getTransactions(
        page: transactionPage,
        limit: itemsPerPage,
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Load transactions
  Future<void> loadTransactions({String? type, String? status}) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;
      transactionPage = 1;

      transactions.value = await _paymentRepository.getTransactions(
        type: type,
        status: status,
        page: transactionPage,
        limit: itemsPerPage,
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Load more transactions
  Future<void> loadMoreTransactions() async {
    try {
      isLoadingMore.value = true;
      transactionPage++;

      final more = await _paymentRepository.getTransactions(
        page: transactionPage,
        limit: itemsPerPage,
      );
      transactions.addAll(more);
    } catch (e) {
      errorMessage.value = e.toString();
      transactionPage--;
    } finally {
      isLoadingMore.value = false;
    }
  }

  // Load withdrawals
  Future<void> loadWithdrawals({String? status}) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;
      withdrawalPage = 1;

      withdrawals.value = await _paymentRepository.getWithdrawals(
        status: status,
        page: withdrawalPage,
        limit: itemsPerPage,
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Load more withdrawals
  Future<void> loadMoreWithdrawals() async {
    try {
      isLoadingMore.value = true;
      withdrawalPage++;

      final more = await _paymentRepository.getWithdrawals(
        page: withdrawalPage,
        limit: itemsPerPage,
      );
      withdrawals.addAll(more);
    } catch (e) {
      errorMessage.value = e.toString();
      withdrawalPage--;
    } finally {
      isLoadingMore.value = false;
    }
  }

  // Request withdrawal
  Future<bool> requestWithdrawal(double amount, {String? notes}) async {
    try {
      isSaving.value = true;
      errorMessage.value = null;

      final request = WithdrawalRequest(amount: amount, notes: notes);
      final withdrawal = await _paymentRepository.requestWithdrawal(request);

      withdrawals.insert(0, withdrawal);

      // Reload stats
      try {
        stats.value = await _paymentRepository.getPaymentStats();
      } catch (e) {
        print('Error loading stats: $e');
      }

      Get.showSnackbar(const GetSnackBar(
        message: 'Withdrawal request submitted!',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to request withdrawal',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Cancel withdrawal
  Future<bool> cancelWithdrawal(String withdrawalId) async {
    try {
      isSaving.value = true;
      errorMessage.value = null;

      final updated = await _paymentRepository.cancelWithdrawal(withdrawalId);

      final index = withdrawals.indexWhere((w) => w.id == withdrawalId);
      if (index >= 0) {
        withdrawals[index] = updated;
      }

      Get.showSnackbar(const GetSnackBar(
        message: 'Withdrawal cancelled',
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to cancel withdrawal',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Refresh data
  Future<void> refresh() async {
    if (selectedTab.value == 'transactions') {
      await loadTransactions();
    } else {
      await loadWithdrawals();
    }
  }

  // Get status color
  Color getStatusColor(String status) {
    switch (status) {
      case 'COMPLETED':
      case 'APPROVED':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'PROCESSING':
        return Colors.blue;
      case 'FAILED':
      case 'REJECTED':
        return Colors.red;
      case 'CANCELLED':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  // Get transaction color by type
  Color getTransactionTypeColor(String type) {
    switch (type) {
      case 'ORDER_DELIVERY':
        return Colors.green;
      case 'BONUS':
        return Colors.blue;
      case 'WITHDRAWAL':
        return Colors.red;
      case 'ADJUSTMENT':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Clear error
  void clearError() {
    errorMessage.value = null;
  }
}
