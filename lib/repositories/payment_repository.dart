import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/payment_models.dart';

class PaymentRepository {
  final ApiClient _apiClient = ApiClient();

  // Get payment statistics
  Future<PaymentStats> getPaymentStats() async {
    try {
      final response = await _apiClient.get('payments/stats');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return PaymentStats.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch stats: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      // Return default stats for endpoint not found or server errors
      print('Error loading payment stats: ${e.message}');
      return PaymentStats(
        totalEarnings: 0.0,
        availableBalance: 0.0,
        pendingBalance: 0.0,
        totalWithdrawn: 0.0,
        totalDeliveries: 0,
        thisMonthDeliveries: 0,
        thisMonthEarnings: 0.0,
      );
    } catch (e) {
      print('Error loading payment stats: $e');
      return PaymentStats(
        totalEarnings: 0.0,
        availableBalance: 0.0,
        pendingBalance: 0.0,
        totalWithdrawn: 0.0,
        totalDeliveries: 0,
        thisMonthDeliveries: 0,
        thisMonthEarnings: 0.0,
      );
    }
  }

  // Get transaction history
  Future<List<Transaction>> getTransactions({
    String? type,
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (type != null) 'type': type,
        if (status != null) 'status': status,
      };

      final response = await _apiClient.get(
        'payments/transactions',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? (response.data['data'] ?? response.data['transactions'] ?? [])
            : response.data;

        return (data as List)
            .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch transactions: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      // Return empty list for endpoint not found or server errors
      print('Error loading transactions: ${e.message}');
      return [];
    } catch (e) {
      print('Error loading transactions: $e');
      return [];
    }
  }

  // Get withdrawal history
  Future<List<Withdrawal>> getWithdrawals({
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
        'payments/withdrawals',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? (response.data['data'] ?? response.data['withdrawals'] ?? [])
            : response.data;

        return (data as List)
            .map((item) => Withdrawal.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch withdrawals: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch withdrawals: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Request withdrawal
  Future<Withdrawal> requestWithdrawal(WithdrawalRequest request) async {
    try {
      final response = await _apiClient.post(
        'payments/withdrawals/request',
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return Withdrawal.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to request withdrawal: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final message = e.response?.data['message'] ?? 'Invalid request';
        throw Exception(message);
      }
      throw Exception('Failed to request withdrawal: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Cancel withdrawal
  Future<Withdrawal> cancelWithdrawal(String withdrawalId) async {
    try {
      final response = await _apiClient.post(
        'payments/withdrawals/$withdrawalId/cancel',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return Withdrawal.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to cancel withdrawal: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to cancel withdrawal: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get single transaction details
  Future<Transaction> getTransactionDetails(String transactionId) async {
    try {
      final response = await _apiClient.get('payments/transactions/$transactionId');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return Transaction.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch transaction: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch transaction: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }
}
