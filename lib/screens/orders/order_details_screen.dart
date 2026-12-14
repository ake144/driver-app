import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/orders_controller.dart';
import '../../models/order_models.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({Key? key}) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final ordersController = Get.find<OrdersController>();
  late String orderId;
  Order? order;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    orderId = arguments is Map
        ? (arguments['orderId'] ?? '').toString()
        : (arguments ?? '').toString();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    try {
      // Find order from controller
      final foundOrder = ordersController.orders.firstWhereOrNull(
        (o) => o.id == orderId,
      );

      if (foundOrder != null) {
        setState(() {
          order = foundOrder;
          isLoading = false;
        });
      } else {
        final fetchedOrder = await ordersController.getOrderDetails(orderId);
        setState(() {
          order = fetchedOrder;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  Future<void> _updateOrderStatus(String newStatus, {String? code}) async {
    final result = await ordersController.updateOrderStatus(orderId, newStatus,
        code: code);

    if (result) {
      // Reload order details
      _loadOrderDetails();
    }
  }

  Future<void> _promptForDeliveryCode() async {
    final codeController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final code = await Get.dialog<String>(
      AlertDialog(
        title: const Text('Confirm Delivery'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                  'Ask the customer for the 6-digit code from their order confirmation SMS.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: codeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: '000000',
                ),
                validator: (value) {
                  if (value == null || value.trim().length != 6) {
                    return 'Enter the 6-digit code';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Get.back(result: codeController.text.trim());
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (code != null && code.isNotEmpty) {
      await _updateOrderStatus('DELIVERED', code: code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order?.orderNumber ?? _shortOrderId()}'),
        elevation: 0,
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading order details...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          : order == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(
                            errorMessage ??
                                'Unable to load this assigned delivery',
                            textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                            onPressed: _loadOrderDetails,
                            child: const Text('Try again')),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Card
                      _buildStatusCard(),
                      const SizedBox(height: 24),

                      // Customer Info
                      _buildSection(
                        'Customer Information',
                        [
                          _buildInfoRow('Name', order!.customerName ?? 'N/A'),
                          _buildInfoRow('Email', order!.customerEmail ?? 'N/A'),
                          _buildInfoRow('Phone', order!.customerPhone ?? 'N/A'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Delivery Address
                      _buildSection(
                        'Delivery Address',
                        [
                          _buildInfoRow(
                              'Address', order!.deliveryAddress ?? 'N/A'),
                          _buildInfoRow('City', order!.deliveryCity ?? 'N/A'),
                          _buildInfoRow(
                              'Zip Code', order!.deliveryZipCode ?? 'N/A'),
                          _buildInfoRow(
                              'Country', order!.deliveryCountry ?? 'N/A'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Order Items
                      _buildItemsSection(),
                      const SizedBox(height: 24),

                      // Payment Info
                      if (order!.paymentInfo != null)
                        _buildSection(
                          'Payment Information',
                          [
                            _buildInfoRow('Method', order!.paymentInfo!.method),
                            _buildInfoRow('Status', order!.paymentInfo!.status),
                            _buildInfoRow(
                                'Amount', 'AED ${order!.paymentInfo!.amount}'),
                          ],
                        ),
                      const SizedBox(height: 24),

                      // Order Summary
                      _buildOrderSummary(),
                      const SizedBox(height: 24),

                      // Action Buttons
                      _buildActionButtons(),
                    ],
                  ),
                ),
    );
  }

  String _shortOrderId() {
    if (orderId.isEmpty) return 'Delivery';
    return orderId.length > 8 ? orderId.substring(0, 8) : orderId;
  }

  Widget _buildStatusCard() {
    return Card(
      color: _getStatusColor(order!.status).withAlpha(25),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Status',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _getStatusColor(order!.status),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  order!.statusLabel,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: _getStatusColor(order!.status),
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection() {
    final items = order!.items ?? [];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Items (${items.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final item = items[index];
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Qty: ${item.quantity}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'AED ${(item.price * item.quantity).toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  'AED ${order!.totalAmount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'AED ${order!.totalAmount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (order!.isPending)
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => _updateOrderStatus('ACCEPTED'),
              child: const Text('Accept Order'),
            ),
          ),
        if (order!.isAccepted) ...[
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => _updateOrderStatus('PICKED_UP'),
              child: const Text('Pickup Order'),
            ),
          ),
        ],
        if (order!.isPickedUp) ...[
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => _updateOrderStatus('ON_THE_WAY'),
              child: const Text('Start Delivery'),
            ),
          ),
        ],
        if (order!.isOnTheWay) ...[
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _promptForDeliveryCode,
              child: const Text('Complete Delivery'),
            ),
          ),
        ],
        if (!order!.isDelivered && !order!.isCancelled) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: () {
                Get.dialog(
                  AlertDialog(
                    title: const Text('Cancel Order'),
                    content: const Text(
                        'Are you sure you want to cancel this order?'),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: const Text('No'),
                      ),
                      TextButton(
                        onPressed: () {
                          Get.back();
                          _updateOrderStatus('CANCELLED');
                        },
                        child: const Text('Yes, Cancel',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Cancel Order'),
            ),
          ),
        ],
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'ACCEPTED':
        return Colors.blue;
      case 'PICKED_UP':
        return Colors.purple;
      case 'ON_THE_WAY':
        return Colors.cyan;
      case 'DELIVERED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
