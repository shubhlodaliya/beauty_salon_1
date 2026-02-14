import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:bs/Feature/Booking/service/payment_service.dart';
import 'package:bs/core/network/api_result.dart';
import 'package:bs/core/network/api_result_service.dart';


class PaymentRepo {
  final paymentService = PaymentService();
  Future<RepoResult> createPayment({required Map<String, dynamic> payload}) async {
    try {
      debugPrint('🔵 Payment Repo - Sending payload: $payload');
      
      final result = await paymentService.createPayment(payload);

      if (result is ApiSuccess) {
        debugPrint("✅ Payment Repo Success Data: ${result.data}");
        return RepoResult.success(data: result.data);
      } else {
        final errorMsg = (result as ApiFailure).error;
        debugPrint('❌ Payment Repo Failure: $errorMsg');
        return RepoResult.failure(error: errorMsg);
      }
    } catch (e) {
      debugPrint('❌ Payment Repo Exception: $e');
      return RepoResult.failure(error: e.toString());
    }
  }
}
