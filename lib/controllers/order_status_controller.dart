import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../models/order_models.dart';
import '../models/order_status_models.dart';
import '../repositories/order_status_repository.dart';

class OrderStatusController extends GetxController {
  final OrderStatusRepository _repository = OrderStatusRepository();

  // Observables
  var currentOrder = Rx<Order?>(null);
  var isUpdating = false.obs;
  var isCapturingLocation = false.obs;
  var errorMessage = Rx<String?>(null);
  var currentLocation = Rx<LocationData?>(null);
  var statusHistory = <StatusUpdateHistory>[].obs;
  var deliveryProof = Rx<DeliveryProof?>(null);

  // Get current location
  Future<LocationData?> getCurrentLocation() async {
    try {
      isCapturingLocation.value = true;
      errorMessage.value = null;

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Location permission denied forever. Enable in settings.');
      }

      // Get current position
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      currentLocation.value = LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        speed: position.speed,
        timestamp: DateTime.now(),
      );

      return currentLocation.value;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to capture location: ${errorMessage.value}',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
      return null;
    } finally {
      isCapturingLocation.value = false;
    }
  }

  // Update order status
  Future<bool> updateOrderStatus(
    Order order,
    String newStatus, {
    String? notes,
    double? latitude,
    double? longitude,
  }) async {
    try {
      isUpdating.value = true;
      errorMessage.value = null;

      final update = OrderStatusUpdate(
        orderId: order.id,
        newStatus: newStatus,
        notes: notes,
        latitude: latitude ?? currentLocation.value?.latitude,
        longitude: longitude ?? currentLocation.value?.longitude,
      );

      final updatedOrder = await _repository.updateOrderStatus(update);
      currentOrder.value = updatedOrder;

      Get.showSnackbar(GetSnackBar(
        message: 'Status updated to ${_getStatusLabel(newStatus)}',
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to update status',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  // Submit delivery proof
  Future<bool> submitDeliveryProof(
    String orderId,
    String imagePath, {
    String? recipientName,
    String? recipientPhone,
    String? notes,
  }) async {
    errorMessage.value = 'Delivery proof is not available yet.';
    Get.showSnackbar(const GetSnackBar(
      message: 'Delivery proof is not available yet.',
      backgroundColor: Colors.orange,
      duration: Duration(seconds: 3),
    ));
    return false;
  }

  // Load status history
  Future<void> loadStatusHistory(String orderId) async {
    errorMessage.value = 'Status history is not available yet.';
  }

  // Get status label
  String _getStatusLabel(String status) {
    switch (status) {
      case 'PENDING':
        return 'Pending';
      case 'ACCEPTED':
        return 'Accepted';
      case 'PICKED_UP':
        return 'Picked Up';
      case 'ON_THE_WAY':
        return 'On The Way';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  // Get status color
  Color getStatusColor(String status) {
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

  // Clear error
  void clearError() {
    errorMessage.value = null;
  }
}
