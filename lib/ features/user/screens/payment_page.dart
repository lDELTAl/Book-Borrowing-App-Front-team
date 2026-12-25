import 'package:flutter/material.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';
import 'my_orders_page.dart';

class PaymentPage extends StatefulWidget {
  final double totalAmount;
  final String address;

  const PaymentPage(
      {super.key, required this.totalAmount, required this.address});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _transferCodeController = TextEditingController();
  bool _paymentCompleted = false;

  @override
  void dispose() {
    _amountController.dispose();
    _transferCodeController.dispose();
    super.dispose();
  }

  void _submitPayment() {
    if (!_formKey.currentState!.validate()) return;

    final completed = MyOrdersPage.completePayment(
      address: widget.address,
      transferCode: _transferCodeController.text.trim(),
    );
    if (!completed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Payment could not be completed because the requested stock is no longer available.',
            ),
          ),
        );
      return;
    }

    setState(() => _paymentCompleted = true);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Payment completed successfully'),
          duration: Duration(seconds: 2),
        ),
      );

    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) AppRouter.pop(context);
    });
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the amount to pay';
    }
    final enteredAmount = double.tryParse(value.trim());
    if (enteredAmount == null || enteredAmount <= 0) {
      return 'Please enter a valid amount';
    }
    if ((enteredAmount - widget.totalAmount).abs() > 0.001) {
      return 'The amount must be exactly $_formattedTotal';
    }
    return null;
  }

  String get _formattedTotal => '\$${widget.totalAmount.toStringAsFixed(2)}';

  String? _validateTransferCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the transfer code';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => AppRouter.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
        ),
        title: const Text(
          'Payment',
          style:
              TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.16)),
                ),
                child: Column(
                  children: [
                    const Text('Pay with Sham Cash',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 21,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Scan the QR code to make your payment',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset('assets/images/sham_cash_qr.jpg',
                          width: 250, height: 250, fit: BoxFit.cover),
                    ),
                    const SizedBox(height: 12),
                    const Text('Sham Cash QR',
                        style: TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text('Amount to pay',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _amountController,
                enabled: !_paymentCompleted,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: _validateAmount,
                decoration: InputDecoration(
                  hintText: 'Enter exactly $_formattedTotal',
                  prefixText: '\$ ',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.secondary)),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                  'Required amount: $_formattedTotal. You cannot pay more or less.',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 22),
              const Text('Transfer code',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _transferCodeController,
                enabled: !_paymentCompleted,
                keyboardType: TextInputType.text,
                validator: _validateTransferCode,
                decoration: InputDecoration(
                  hintText: 'Enter the transfer code',
                  prefixIcon: const Icon(Icons.confirmation_number_outlined),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.secondary)),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _paymentCompleted ? null : _submitPayment,
                  icon: Icon(_paymentCompleted
                      ? Icons.check_circle_outline
                      : Icons.payment),
                  label:
                      Text(_paymentCompleted ? 'Payment completed' : 'Pay now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.success,
                    disabledForegroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
