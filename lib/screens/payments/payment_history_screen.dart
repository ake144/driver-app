import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/payment_controller.dart';
import '../../models/payment_models.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({Key? key}) : super(key: key);

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final paymentController = Get.put(PaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings & Payments'),
        elevation: 0,
      ),
      body: Obx(() {
        if (paymentController.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading payment details...',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: paymentController.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Stats Cards
                _buildStatsSection(context),

                // Tabs
                _buildTabsSection(context),

                // Content
                _buildContentSection(context),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              Get.toNamed('/home');
              break;
            case 1:
              Get.toNamed('/orders');
              break;
            case 3:
              Get.toNamed('/profile');
              break;
          }
        },
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    return Obx(() {
      final stats = paymentController.stats.value;
      if (stats == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Main Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Total Earnings',
                    'AED ${stats.totalEarnings.toStringAsFixed(2)}',
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Available',
                    'AED ${stats.availableBalance.toStringAsFixed(2)}',
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Secondary Stats
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'This Month',
                    'AED ${stats.thisMonthEarnings.toStringAsFixed(2)}',
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Deliveries',
                    '${stats.thisMonthDeliveries}',
                    Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Withdrawal Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _showWithdrawalDialog(context),
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('Request Withdrawal'),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabsSection(BuildContext context) {
    return Obx(() => Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () async {
                paymentController.selectedTab.value = 'transactions';
                await paymentController.loadTransactions();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: paymentController.selectedTab.value == 'transactions'
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  'Transactions',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: paymentController.selectedTab.value == 'transactions'
                        ? Theme.of(context).primaryColor
                        : Colors.grey[600],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () async {
                paymentController.selectedTab.value = 'withdrawals';
                await paymentController.loadWithdrawals();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: paymentController.selectedTab.value == 'withdrawals'
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  'Withdrawals',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: paymentController.selectedTab.value == 'withdrawals'
                        ? Theme.of(context).primaryColor
                        : Colors.grey[600],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildContentSection(BuildContext context) {
    return Obx(() {
      if (paymentController.selectedTab.value == 'transactions') {
        return _buildTransactionsTab(context);
      } else {
        return _buildWithdrawalsTab(context);
      }
    });
  }

  Widget _buildTransactionsTab(BuildContext context) {
    return Obx(() {
      if (paymentController.transactions.isEmpty) {
        return SizedBox(
          height: 300,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No transactions yet',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: List.generate(
            paymentController.transactions.length +
                (paymentController.isLoadingMore.value ? 1 : 0),
            (index) {
              if (index == paymentController.transactions.length) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: paymentController.loadMoreTransactions,
                      child: const Text('Load More'),
                    ),
                  ),
                );
              }

              final transaction = paymentController.transactions[index];
              return _buildTransactionCard(context, transaction);
            },
          ),
        ),
      );
    });
  }

  Widget _buildTransactionCard(BuildContext context, Transaction transaction) {
    final color = paymentController.getTransactionTypeColor(transaction.type);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(25),
          child: Icon(
            transaction.type == 'ORDER_DELIVERY'
                ? Icons.local_shipping
                : transaction.type == 'BONUS'
                    ? Icons.card_giftcard
                    : transaction.type == 'WITHDRAWAL'
                        ? Icons.account_balance_wallet
                        : Icons.tune,
            color: color,
          ),
        ),
        title: Text(
          transaction.typeLabel,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              transaction.statusLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: paymentController.getStatusColor(transaction.status),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _formatDate(transaction.createdAt),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: Text(
          'AED ${transaction.amount.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: transaction.type == 'WITHDRAWAL' ? Colors.red : Colors.green,
          ),
        ),
      ),
    );
  }

  Widget _buildWithdrawalsTab(BuildContext context) {
    return Obx(() {
      if (paymentController.withdrawals.isEmpty) {
        return SizedBox(
          height: 300,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No withdrawal requests',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: List.generate(
            paymentController.withdrawals.length +
                (paymentController.isLoadingMore.value ? 1 : 0),
            (index) {
              if (index == paymentController.withdrawals.length) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: paymentController.loadMoreWithdrawals,
                      child: const Text('Load More'),
                    ),
                  ),
                );
              }

              final withdrawal = paymentController.withdrawals[index];
              return _buildWithdrawalCard(context, withdrawal);
            },
          ),
        ),
      );
    });
  }

  Widget _buildWithdrawalCard(BuildContext context, Withdrawal withdrawal) {
    final color = paymentController.getStatusColor(withdrawal.status);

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AED ${withdrawal.amount.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withAlpha(25),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          withdrawal.statusLabel,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (withdrawal.isPending)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Get.dialog(
                        AlertDialog(
                          title: const Text('Cancel Withdrawal'),
                          content: const Text(
                            'Are you sure you want to cancel this withdrawal request?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Get.back(),
                              child: const Text('No'),
                            ),
                            TextButton(
                              onPressed: () {
                                Get.back();
                                paymentController.cancelWithdrawal(withdrawal.id);
                              },
                              child: const Text('Yes, Cancel',
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(withdrawal.requestedAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                if (withdrawal.bankName != null)
                  Text(
                    withdrawal.bankName!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
            if (withdrawal.isRejected && withdrawal.rejectionReason != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha(25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Reason: ${withdrawal.rejectionReason}',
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

  void _showWithdrawalDialog(BuildContext context) {
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    final stats = paymentController.stats.value;

    Get.dialog(
      AlertDialog(
        title: const Text('Request Withdrawal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (stats != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Balance:',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'AED ${stats.availableBalance.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount (AED)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          Obx(() => TextButton(
            onPressed: paymentController.isSaving.value
                ? null
                : () async {
                    if (amountController.text.isEmpty) {
                      Get.showSnackbar(const GetSnackBar(
                        message: 'Please enter amount',
                        backgroundColor: Colors.orange,
                      ));
                      return;
                    }

                    final amount = double.tryParse(amountController.text);
                    if (amount == null || amount <= 0) {
                      Get.showSnackbar(const GetSnackBar(
                        message: 'Please enter valid amount',
                        backgroundColor: Colors.orange,
                      ));
                      return;
                    }

                    if (stats != null && amount > stats.availableBalance) {
                      Get.showSnackbar(const GetSnackBar(
                        message: 'Insufficient balance',
                        backgroundColor: Colors.red,
                      ));
                      return;
                    }

                    final success = await paymentController.requestWithdrawal(
                      amount,
                      notes: notesController.text.isNotEmpty
                          ? notesController.text
                          : null,
                    );

                    if (success) {
                      Get.back();
                    }
                  },
            child: paymentController.isSaving.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Request'),
          )),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
