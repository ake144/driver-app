import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/order_models.dart';
import '../repositories/orders_repository.dart';

class OrdersController extends GetxController {
  final OrdersRepository _ordersRepository = OrdersRepository();

  // Observables
  var orders = <Order>[].obs;
  var isLoading = false.obs;
  var errorMessage = Rx<String?>(null);
  var selectedFilter = Rx<String?>(null);
  var orderStats = Rx<OrderStats?>(null);

  int currentPage = 1;
  int itemsPerPage = 20;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
    loadStats();
  }

  // Load assigned orders
  Future<void> loadOrders({String? status}) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      orders.value = await _ordersRepository.getAssignedOrders(
        status: status,
        page: currentPage,
        limit: itemsPerPage,
      );

      selectedFilter.value = status;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Load order statistics
  Future<void> loadStats() async {
    try {
      orderStats.value = await _ordersRepository.getOrderStats();
    } catch (e) {
      print('Error loading stats: $e');
    }
  }

  Future<Order> getOrderDetails(String orderId) async {
    final fetchedOrder = await _ordersRepository.getOrderDetails(orderId);
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index >= 0) {
      orders[index] = fetchedOrder;
    } else {
      orders.add(fetchedOrder);
    }
    return fetchedOrder;
  }

  // Refresh orders
  Future<void> refreshOrders() async {
    currentPage = 1;
    await loadOrders(status: selectedFilter.value);
  }

  // Load more orders (pagination)
  Future<void> loadMore() async {
    try {
      currentPage++;
      final moreOrders = await _ordersRepository.getAssignedOrders(
        status: selectedFilter.value,
        page: currentPage,
        limit: itemsPerPage,
      );
      orders.addAll(moreOrders);
    } catch (e) {
      errorMessage.value = e.toString();
      currentPage--;
    }
  }

  // Accept order
  Future<bool> acceptOrder(String orderId) async {
    try {
      isLoading.value = true;
      final updatedOrder = await _ordersRepository.acceptOrder(orderId);

      final index = orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        orders[index] = updatedOrder;
      }

      Get.showSnackbar(const GetSnackBar(
        message: 'Order accepted!',
        backgroundColor: Color.fromARGB(255, 16, 185, 129),
        duration: Duration(seconds: 2),
      ));

      await loadStats();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to accept order',
        backgroundColor: const Color.fromARGB(255, 239, 68, 68),
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Pickup order
  Future<bool> pickupOrder(String orderId) async {
    try {
      isLoading.value = true;
      final updatedOrder = await _ordersRepository.pickupOrder(orderId);

      final index = orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        orders[index] = updatedOrder;
      }

      Get.showSnackbar(const GetSnackBar(
        message: 'Order picked up!',
        backgroundColor: Color.fromARGB(255, 16, 185, 129),
        duration: Duration(seconds: 2),
      ));

      await loadStats();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to pickup order',
        backgroundColor: const Color.fromARGB(255, 239, 68, 68),
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Start delivery
  Future<bool> startDelivery(String orderId) async {
    try {
      isLoading.value = true;
      final updatedOrder = await _ordersRepository.startDelivery(orderId);

      final index = orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        orders[index] = updatedOrder;
      }

      Get.showSnackbar(const GetSnackBar(
        message: 'Delivery started!',
        backgroundColor: Color.fromARGB(255, 16, 185, 129),
        duration: Duration(seconds: 2),
      ));

      await loadStats();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to start delivery',
        backgroundColor: const Color.fromARGB(255, 239, 68, 68),
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Complete delivery
  Future<bool> completeDelivery(
    String orderId, {
    double? latitude,
    double? longitude,
  }) async {
    try {
      isLoading.value = true;
      final updatedOrder = await _ordersRepository.completeDelivery(
        orderId,
        latitude: latitude,
        longitude: longitude,
      );

      final index = orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        orders[index] = updatedOrder;
      }

      Get.showSnackbar(const GetSnackBar(
        message: 'Delivery completed!',
        backgroundColor: Color.fromARGB(255, 16, 185, 129),
        duration: Duration(seconds: 2),
      ));

      await loadStats();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to complete delivery',
        backgroundColor: const Color.fromARGB(255, 239, 68, 68),
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update order status (generic method)
  Future<bool> updateOrderStatus(String orderId, String newStatus,
      {String? code}) async {
    try {
      isLoading.value = true;
      final updatedOrder = await _ordersRepository
          .updateOrderStatus(orderId, newStatus, code: code);

      final index = orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        orders[index] = updatedOrder;
      }

      Get.showSnackbar(GetSnackBar(
        message: newStatus == 'DELIVERED'
            ? 'Delivery confirmed!'
            : 'Order updated successfully!',
        backgroundColor: const Color.fromARGB(255, 16, 185, 129),
        duration: const Duration(seconds: 2),
      ));

      await loadStats();
      return true;
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      errorMessage.value = message;
      Get.showSnackbar(GetSnackBar(
        message: message,
        backgroundColor: const Color.fromARGB(255, 239, 68, 68),
        duration: const Duration(seconds: 3),
      ));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Filter orders by status
  void filterByStatus(String? status) {
    currentPage = 1;
    loadOrders(status: status);
  }

  // Clear errors
  void clearError() {
    errorMessage.value = null;
  }

  // Get color for status
  String getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return '#F59E0B'; // Amber
      case 'ACCEPTED':
        return '#3B82F6'; // Blue
      case 'PICKED_UP':
        return '#8B5CF6'; // Purple
      case 'ON_THE_WAY':
        return '#06B6D4'; // Cyan
      case 'DELIVERED':
        return '#10B981'; // Green
      case 'CANCELLED':
        return '#EF4444'; // Red
      default:
        return '#6B7280'; // Gray
    }
  }
}
