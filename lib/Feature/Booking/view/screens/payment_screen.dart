import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:go_router/go_router.dart';
import 'package:bs/Feature/home/models/home_schedule_model.dart';
import 'package:bs/Feature/Booking/cubit/payment_cubit.dart';
import 'package:bs/Feature/Booking/cubit/payment_state.dart';
import 'package:bs/Feature/Booking/models/create_payment_model.dart';

class PaymentScreen extends StatefulWidget {
  final HomeScheduleModel appointment;

  const PaymentScreen({super.key, required this.appointment});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _totalAmountController = TextEditingController();
  final _cashController = TextEditingController(text: '0');
  final _cardController = TextEditingController(text: '0');
  final _bankController = TextEditingController(text: '0');
  final _descriptionController = TextEditingController();

  double get totalAmount => double.tryParse(_totalAmountController.text) ?? 0;
  double get cashAmount => double.tryParse(_cashController.text) ?? 0;
  double get cardAmount => double.tryParse(_cardController.text) ?? 0;
  double get bankAmount => double.tryParse(_bankController.text) ?? 0;
  double get paidAmount => cashAmount + cardAmount + bankAmount;
  double get remainingAmount => totalAmount - paidAmount;

  @override
  void dispose() {
    _totalAmountController.dispose();
    _cashController.dispose();
    _cardController.dispose();
    _bankController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const mint = Color(0xFFAEC6C1);
    const bg = Color(0xFFF6F8F7);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: mint,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Payment',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: BlocListener<PaymentCubit, PaymentState>(
        listener: (context, state) {
          if (state.status == FormzSubmissionStatus.success) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Payment Successful'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your payment has been processed successfully.'),
                    const SizedBox(height: 16),
                    Text('Total Paid: \$${totalAmount.toStringAsFixed(2)}'),
                    if (cashAmount > 0)
                      Text('Cash: \$${cashAmount.toStringAsFixed(2)}'),
                    if (cardAmount > 0)
                      Text('Card: \$${cardAmount.toStringAsFixed(2)}'),
                    if (bankAmount > 0)
                      Text('Bank Transfer: \$${bankAmount.toStringAsFixed(2)}'),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.pop();
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else if (state.status == FormzSubmissionStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error ?? 'Payment failed'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<PaymentCubit, PaymentState>(
          builder: (context, paymentState) {
            final isProcessing =
                paymentState.status == FormzSubmissionStatus.inProgress;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Appointment Details Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Appointment Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _detailRow('Client Name', widget.appointment.name),
                        const SizedBox(height: 12),
                        _detailRow('Service', widget.appointment.service),
                        const SizedBox(height: 12),
                        _detailRow('Time', widget.appointment.timeText),
                        const SizedBox(height: 12),
                        _detailRow('Status',
                            widget.appointment.status.name.toUpperCase()),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Total Amount Input
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _totalAmountController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d*')),
                          ],
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixText: '\$ ',
                            hintText: 'Enter total amount',
                            filled: true,
                            fillColor: const Color(0xFFF6F8F7),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Payment Methods Input
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Split Payment',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _paymentMethodInput(
                          controller: _cashController,
                          label: 'Cash',
                          icon: Icons.money,
                        ),
                        const SizedBox(height: 12),
                        _paymentMethodInput(
                          controller: _cardController,
                          label: 'Card',
                          icon: Icons.credit_card,
                        ),
                        const SizedBox(height: 12),
                        _paymentMethodInput(
                          controller: _bankController,
                          label: 'Bank Transfer',
                          icon: Icons.account_balance,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Description Input
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Enter payment description (optional)',
                            filled: true,
                            fillColor: const Color(0xFFF6F8F7),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Payment Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: remainingAmount == 0 && totalAmount > 0
                          ? const Color(0xFF2ECC71).withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: remainingAmount == 0 && totalAmount > 0
                            ? const Color(0xFF2ECC71)
                            : Colors.orange,
                      ),
                    ),
                    child: Column(
                      children: [
                        _summaryRow('Total Amount:',
                            '\$${totalAmount.toStringAsFixed(2)}'),
                        const SizedBox(height: 8),
                        _summaryRow('Paid Amount:',
                            '\$${paidAmount.toStringAsFixed(2)}'),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Remaining:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '\$${remainingAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: remainingAmount == 0 && totalAmount > 0
                                    ? const Color(0xFF2ECC71)
                                    : remainingAmount < 0
                                        ? Colors.red
                                        : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        if (remainingAmount != 0 && totalAmount > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            remainingAmount > 0
                                ? 'Please add \$${remainingAmount.toStringAsFixed(2)} more'
                                : 'Overpaid by \$${(-remainingAmount).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: remainingAmount > 0
                                  ? Colors.orange
                                  : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Pay Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mint,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: (isProcessing ||
                              remainingAmount != 0 ||
                              totalAmount <= 0)
                          ? null
                          : _processPayment,
                      child: isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.black),
                              ),
                            )
                          : const Text(
                              'Complete Payment',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Cancel Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Colors.black12),
                      ),
                      onPressed: () => context.pop(),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _paymentMethodInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFAEC6C1), size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 120,
          child: TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixText: '\$ ',
              filled: true,
              fillColor: const Color(0xFFF6F8F7),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Future<void> _processPayment() async {
    final payload = Cretepaymentmodel(
      appointmentId: widget.appointment.id,
      cashAmount: cashAmount.toInt(),
      btAmount: bankAmount.toInt(),
      cpAmount: cardAmount.toInt(),
      description: _descriptionController.text.trim().isEmpty
          ? 'Payment for ${widget.appointment.name}'
          : _descriptionController.text.trim(),
    );

    print('🔵 Payment Screen - Processing payment...');
    print('📦 Appointment ID: ${widget.appointment.id}');
    print('💰 Total: $totalAmount, Cash: $cashAmount, Card: $cardAmount, Bank: $bankAmount');
    
    context.read<PaymentCubit>().createPayment(payload);
  }
}
