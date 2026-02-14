import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';

class PaymentState extends Equatable {
  final FormzSubmissionStatus status;
  final String? error;
  final double totalAmount;
  final double cashAmount;
  final double cardAmount;
  final double bankAmount;
  final String? transactionId;

  const PaymentState({
    this.status = FormzSubmissionStatus.initial,
    this.error,
    this.totalAmount = 0,
    this.cashAmount = 0,
    this.cardAmount = 0,
    this.bankAmount = 0,
    this.transactionId,
  });

  double get paidAmount => cashAmount + cardAmount + bankAmount;
  double get remainingAmount => totalAmount - paidAmount;
  bool get isFullyPaid => remainingAmount == 0 && totalAmount > 0;

  PaymentState copyWith({
    FormzSubmissionStatus? status,
    String? error,
    double? totalAmount,
    double? cashAmount,
    double? cardAmount,
    double? bankAmount,
    String? transactionId,
  }) {
    return PaymentState(
      status: status ?? this.status,
      error: error,
      totalAmount: totalAmount ?? this.totalAmount,
      cashAmount: cashAmount ?? this.cashAmount,
      cardAmount: cardAmount ?? this.cardAmount,
      bankAmount: bankAmount ?? this.bankAmount,
      transactionId: transactionId ?? this.transactionId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        error,
        totalAmount,
        cashAmount,
        cardAmount,
        bankAmount,
        transactionId,
      ];
}
