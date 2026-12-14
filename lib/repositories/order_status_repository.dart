import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/order_models.dart';
import '../models/order_status_models.dart';

class OrderStatusRepository {
  final ApiClient _apiClient = ApiClient();

  // Update order status
  Future<Order> updateOrderStatus(OrderStatusUpdate update) async {
    try {
      final response = await _apiClient.put(
        'orders/${update.orderId}/status',
        data: update.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return Order.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update status: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to update status: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Submit delivery proof
  Future<DeliveryProof> submitDeliveryProof(
    String orderId,
    String imagePath, {
    double? latitude,
    double? longitude,
    String? recipientName,
    String? recipientPhone,
    String? notes,
  }) async {
    throw Exception('Delivery proof is not available yet.');
  }

  // Record location checkpoint
  Future<void> recordLocationCheckpoint(
    String orderId,
    double latitude,
    double longitude, {
    double? accuracy,
    double? altitude,
    double? speed,
  }) async {
    throw Exception('Location checkpoints are not available yet.');
  }

  // Get status update history
  Future<List<StatusUpdateHistory>> getStatusHistory(String orderId) async {
    throw Exception('Status history is not available yet.');
  }

  // Get delivery proof
  Future<DeliveryProof> getDeliveryProof(String orderId) async {
    throw Exception('Delivery proof is not available yet.');
  }
}
