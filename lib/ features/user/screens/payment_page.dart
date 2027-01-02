import 'package:flutter/material.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/ network/api_client.dart';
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
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _transferCodeController.dispose();
    super.dispose();
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await MyOrdersPage.submitOrder(
        address: widget.address,
        transferCode: _transferCodeController.text.trim(),
      );
      if (!mounted) return;

      setState(() => _paymentCompleted = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: AppText(
              'Order submitted. Payment is awaiting administrator verification.',
            ),
            duration: Duration(seconds: 2),
          ),
        );

      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (mounted) AppRouter.pop(context);
      });
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException
          ? error.message
          : 'The order could not be submitted: $error';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: AppText(message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
        title: const AppText(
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
                    const AppText('Pay with Sham Cash',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 21,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const AppText('Scan the QR code to make your payment',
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
                    const AppText('Sham Cash QR',
                        style: TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const AppText('Expected transfer amount',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _amountController,
                enabled: !_paymentCompleted && !_isSubmitting,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: _validateAmount,
                decoration: InputDecoration(
                  hintText: AppStrings.translateCurrent(
                      'Enter exactly $_formattedTotal'),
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
              AppText(
                  'Estimated amount: $_formattedTotal. The server calculates the official order total.',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 22),
              const AppText('Transfer code',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _transferCodeController,
                enabled: !_paymentCompleted && !_isSubmitting,
                keyboardType: TextInputType.text,
                validator: _validateTransferCode,
                decoration: InputDecoration(
                  hintText:
                      AppStrings.translateCurrent('Enter the transfer code'),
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
                  onPressed: _paymentCompleted || _isSubmitting
                      ? null
                      : _submitPayment,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_paymentCompleted
                          ? Icons.check_circle_outline
                          : Icons.payment),
                  label: AppText(_isSubmitting
                      ? 'Submitting order...'
                      : _paymentCompleted
                          ? 'Order submitted'
                          : 'Submit order'),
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
