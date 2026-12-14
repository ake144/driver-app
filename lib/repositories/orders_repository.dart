import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/order_models.dart';

class OrdersRepository {
  final ApiClient _apiClient = ApiClient();

  // Get all assigned orders for driver
  Future<List<Order>> getAssignedOrders({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
      };

      final response = await _apiClient.get(
        'orders/assigned',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? (response.data['data'] ?? response.data['orders'] ?? [])
            : response.data;

        return (data as List)
            .map((order) => Order.fromJson(order as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch orders: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      }
      final body = e.response?.data;
      final message = body is Map
          ? (body['error'] ??
              body['message'] ??
              'Failed to load assigned orders')
          : 'Failed to load assigned orders';
      throw Exception(message);
    } catch (e) {
      rethrow;
    }
  }

  // Get single order details
  Future<Order> getOrderDetails(String orderId) async {
    try {
      final response = await _apiClient.get('orders/assigned/$orderId');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return Order.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch order: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      final body = e.response?.data;
      final message = body is Map
          ? (body['error'] ?? body['message'] ?? 'Failed to fetch order')
          : 'Failed to fetch order: ${e.message}';
      throw Exception(message);
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Update order status
  Future<Order> updateOrderStatus(String orderId, String newStatus,
      {String? code}) async {
    try {
      final response = await _apiClient.put(
        'orders/$orderId/status',
        data: {
          'status': newStatus,
          if (code != null) 'code': code,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return Order.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update order: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      final serverError = e.response?.data is Map
          ? (e.response?.data['error'] as String?)
          : null;
      throw Exception(serverError ?? 'Failed to update order: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Accept order (PENDING -> ACCEPTED)
  Future<Order> acceptOrder(String orderId) async {
    return updateOrderStatus(orderId, 'ACCEPTED');
  }

  // Pick up order (ACCEPTED -> PICKED_UP)
  Future<Order> pickupOrder(String orderId) async {
    return updateOrderStatus(orderId, 'PICKED_UP');
  }

  // Start delivery (PICKED_UP -> ON_THE_WAY)
  Future<Order> startDelivery(String orderId) async {
    return updateOrderStatus(orderId, 'ON_THE_WAY');
  }

  // Complete delivery (ON_THE_WAY -> DELIVERED)
  Future<Order> completeDelivery(
    String orderId, {
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await _apiClient.put(
        'orders/$orderId/complete',
        data: {
          'status': 'DELIVERED',
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return Order.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception(
            'Failed to complete delivery: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to complete delivery: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get orders statistics for dashboard
  Future<OrderStats> getOrderStats() async {
    try {
      final response = await _apiClient.get('orders/stats');

      if (response.statusCode == 200) {
        return OrderStats.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch stats: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      final body = e.response?.data;
      final message = body is Map
          ? (body['error'] ??
              body['message'] ??
              'Failed to fetch order statistics')
          : 'Failed to fetch order statistics: ${e.message}';
      throw Exception(message);
    } catch (e) {
      rethrow;
    }
  }
}

class OrderStats {
  final int total;
  final int pending;
  final int accepted;
  final int pickedUp;
  final int onTheWay;
  final int delivered;
  final int cancelled;
  final double totalEarnings;

  OrderStats({
    required this.total,
    required this.pending,
    required this.accepted,
    required this.pickedUp,
    required this.onTheWay,
    required this.delivered,
    required this.cancelled,
    required this.totalEarnings,
  });

  factory OrderStats.fromJson(Map<String, dynamic> json) {
    return OrderStats(
      total: json['total'] ?? 0,
      pending: json['pending'] ?? 0,
      accepted: json['accepted'] ?? 0,
      pickedUp: json['pickedUp'] ?? json['picked_up'] ?? 0,
      onTheWay: json['onTheWay'] ?? json['on_the_way'] ?? 0,
      delivered: json['delivered'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
      totalEarnings:
          (json['totalEarnings'] ?? json['total_earnings'] ?? 0).toDouble(),
    );
  }
}
