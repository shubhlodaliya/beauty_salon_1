import 'package:bloc/bloc.dart';
import 'package:bs/Feature/Booking/cubit/payment_state.dart';
import 'package:bs/Feature/Booking/models/create_payment_model.dart';
import 'package:bs/Feature/Booking/repo/payment_repo.dart';
import 'package:flutter/cupertino.dart';
import 'package:formz/formz.dart';
import 'package:bs/core/network/api_result_service.dart';

class PaymentCubit extends Cubit<PaymentState> {
  final PaymentRepo paymentRepo;

  PaymentCubit({required this.paymentRepo}) : super(const PaymentState());

  Future<void> createPayment(Cretepaymentmodel payload) async {
    try {
      debugPrint('🔵 Starting payment creation...');
      debugPrint('📦 Payload: ${payload.toJson()}');
      
      emit(state.copyWith(status: FormzSubmissionStatus.inProgress));

      RepoResult response = await paymentRepo.createPayment(
        payload: payload.toJson(),
      );

      if (response is RepoSuccess) {
        debugPrint('✅ Payment successful: ${response.data}');

        emit(state.copyWith(
          status: FormzSubmissionStatus.success,
          totalAmount: (payload.cashAmount + payload.btAmount + payload.cpAmount).toDouble(),
          cashAmount: payload.cashAmount.toDouble(),
          cardAmount: payload.cpAmount.toDouble(),
          bankAmount: payload.btAmount.toDouble(),
        ));
      } else if (response is RepoFailure) {
        debugPrint('❌ Payment failed: ${response.error}');
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            error: response.error,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Payment exception: $e');
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.failure,
          error: e.toString(),
        ),
      );
    }
  }

  void resetState() {
    emit(const PaymentState());
  }
}
