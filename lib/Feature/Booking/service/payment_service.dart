import 'package:bs/Core/Util/api_end_points.dart';
import 'package:bs/core/network/api_result.dart';
import 'package:bs/core/network/dio_client.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

class PaymentService {
  Future<ApiResult> createPayment(Map<String, dynamic> payload) async {
    try {
      debugPrint('🔵 Payment Service - Endpoint: ${ApiEndPoints.createpayment}');
      debugPrint('🔵 Payment Service - Payload: $payload');
      
      final response = await DioClient().post(
        ApiEndPoints.createpayment,
        data: payload,
      );
      
      debugPrint('✅ Payment Service - Response: $response');
      return response;
    } on DioException catch (e) {
      debugPrint('❌ Payment Service - DioException caught');
      debugPrint('   Status Code: ${e.response?.statusCode}');
      debugPrint('   Response Data: ${e.response?.data}');
      debugPrint('   Error Message: ${e.message}');
      debugPrint('   Error Type: ${e.type}');
      
      final statusCode = e.response?.statusCode ?? 0;
      final errorData = e.response?.data;
      
      String errorMessage = 'Payment failed';
      
      if (errorData != null) {
        if (errorData is Map) {
          // Try common error field names
          errorMessage = errorData['message'] ?? 
                        errorData['error'] ?? 
                        errorData['detail'] ?? 
                        errorData.toString();
        } else {
          errorMessage = errorData.toString();
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      
      return ApiResult.failure(
        error: 'Error $statusCode: $errorMessage',
      );
    } catch (e) {
      debugPrint('❌ Payment Service - General Error: $e');
      return ApiResult.failure(error: e.toString());
    }
  }
}
