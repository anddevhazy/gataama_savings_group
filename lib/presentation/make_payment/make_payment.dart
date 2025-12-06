import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/constants/currency_constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/amount_input_section.dart';
import './widgets/biometric_prompt_dialog.dart';
import './widgets/payment_method_card.dart';
import './widgets/payment_success_dialog.dart';
import './widgets/payment_summary_card.dart';
import './widgets/security_indicator.dart';

/// Make Payment screen for processing contributions
class MakePayment extends StatefulWidget {
  const MakePayment({super.key});

  @override
  State<MakePayment> createState() => _MakePaymentState();
}

class _MakePaymentState extends State<MakePayment> {
  final TextEditingController _amountController = TextEditingController();
  String _selectedPaymentMethod = '';
  bool _isProcessing = false;
  bool _showBiometricPrompt = false;

  // Mock data for group and payment - Updated with real currency
  final Map<String, dynamic> _groupData = {
    "groupName": "Tech Innovators Savings",
    "currentCycle": "Cycle 3 of 12",
    "requiredAmount": 50000.0, // Updated to UGX amount
    "currency": "UGX", // Changed from "\$" to currency code
    "recipientName": "Group Treasury Account",
    "processingTime": "Instant",
    "processingFee": 1000.0, // Updated to UGX
  };

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      "id": "bank",
      "name": "Bank Account",
      "icon": "account_balance",
      "isSaved": true,
    },
    {
      "id": "mobile_money",
      "name": "Mobile Money",
      "icon": "phone_android",
      "isSaved": true,
    },
    {
      "id": "card",
      "name": "Credit/Debit Card",
      "icon": "credit_card",
      "isSaved": false,
    },
    {"id": "apple_pay", "name": "Apple Pay", "icon": "apple", "isSaved": false},
    {
      "id": "google_pay",
      "name": "Google Pay",
      "icon": "payment",
      "isSaved": false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _amountController.text = (_groupData["requiredAmount"] as double)
        .toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  bool _isAmountValid() {
    final amount = double.tryParse(_amountController.text);
    return amount != null && amount > 0;
  }

  bool _canProceedToPayment() {
    return _selectedPaymentMethod.isNotEmpty && _isAmountValid();
  }

  void _handlePaymentMethodSelection(String methodId) {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedPaymentMethod = methodId;
    });
  }

  void _handlePayNow() {
    if (!_canProceedToPayment()) {
      _showErrorSnackBar(
        'Please select a payment method and enter a valid amount',
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _showBiometricPrompt = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => BiometricPromptDialog(
            onAuthenticate: _processBiometricAuth,
            onCancel: () {
              Navigator.pop(context);
              setState(() {
                _showBiometricPrompt = false;
              });
            },
            isProcessing: _isProcessing,
          ),
    );
  }

  void _processBiometricAuth() {
    setState(() {
      _isProcessing = true;
    });

    // Simulate biometric authentication and payment processing
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pop(context); // Close biometric dialog
        _processPayment();
      }
    });
  }

  void _processPayment() {
    // Simulate payment processing
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        final confirmationNumber =
            'PAY${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => PaymentSuccessDialog(
                confirmationNumber: confirmationNumber,
                onViewReceipt: () {
                  Navigator.pop(context);
                  _showReceiptBottomSheet(confirmationNumber);
                },
                onClose: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/group-details');
                },
              ),
        );
      }
    });
  }

  void _showReceiptBottomSheet(String confirmationNumber) {
    final theme = Theme.of(context);
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final fees = _groupData["processingFee"] as double;
    final total = amount + fees;
    final currencyCode = _groupData["currency"] as String;
    final currency = CurrencyConstants.getCurrencyByCode(currencyCode);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.9,
            expand: false,
            builder:
                (context, scrollController) => SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: EdgeInsets.all(6.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 12.w,
                            height: 0.5.h,
                            decoration: BoxDecoration(
                              color: theme.dividerColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Payment Receipt',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: CustomIconWidget(
                                iconName: 'close',
                                size: 6.w,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        _buildReceiptRow(
                          theme,
                          'Confirmation',
                          confirmationNumber,
                        ),
                        _buildReceiptRow(
                          theme,
                          'Date',
                          DateTime.now().toString().substring(0, 16),
                        ),
                        _buildReceiptRow(
                          theme,
                          'Group',
                          _groupData["groupName"] as String,
                        ),
                        _buildReceiptRow(
                          theme,
                          'Cycle',
                          _groupData["currentCycle"] as String,
                        ),
                        _buildReceiptRow(
                          theme,
                          'Currency',
                          '${currency.flag} ${currency.name} (${currency.code})',
                        ),
                        Divider(height: 4.h),
                        _buildReceiptRow(
                          theme,
                          'Amount',
                          CurrencyConstants.formatAmount(amount, currencyCode),
                        ),
                        _buildReceiptRow(
                          theme,
                          'Processing Fee',
                          CurrencyConstants.formatAmount(fees, currencyCode),
                        ),
                        _buildReceiptRow(
                          theme,
                          'Total',
                          CurrencyConstants.formatAmount(total, currencyCode),
                          isTotal: true,
                        ),
                        Divider(height: 4.h),
                        _buildReceiptRow(
                          theme,
                          'Payment Method',
                          _getPaymentMethodName(),
                        ),
                        _buildReceiptRow(
                          theme,
                          'Status',
                          'Completed',
                          statusColor: AppTheme.successLight,
                        ),
                        SizedBox(height: 3.h),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // Download receipt functionality
                              _showSuccessSnackBar(
                                'Receipt downloaded successfully',
                              );
                            },
                            icon: CustomIconWidget(
                              iconName: 'download',
                              size: 5.w,
                              color: theme.colorScheme.primary,
                            ),
                            label: const Text('Download Receipt'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 2.h),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }

  Widget _buildReceiptRow(
    ThemeData theme,
    String label,
    String value, {
    bool isTotal = false,
    Color? statusColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
              color:
                  statusColor ?? (isTotal ? theme.colorScheme.primary : null),
            ),
          ),
        ],
      ),
    );
  }

  String _getPaymentMethodName() {
    final method = _paymentMethods.firstWhere(
      (m) => (m["id"] as String) == _selectedPaymentMethod,
      orElse: () => {"name": "Unknown"},
    );
    return method["name"] as String;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorLight,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successLight,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final currencyCode = _groupData["currency"] as String;
    final currency = CurrencyConstants.getCurrencyByCode(currencyCode);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Make Payment',
        variant: CustomAppBarVariant.withBackButton,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Group info header
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                currency.flag,
                                style: const TextStyle(fontSize: 24),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  _groupData["groupName"] as String,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            _groupData["currentCycle"] as String,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 3.h),

                    // Amount input section - Updated with currency
                    AmountInputSection(
                      groupId: null,
                      onAmountChanged: (value) => setState(() {}),
                    ),
                    SizedBox(height: 3.h),

                    // Payment methods
                    Text(
                      'Select Payment Method',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ...(_paymentMethods).map((method) {
                      return PaymentMethodCard(
                        methodName: method["name"] as String,
                        methodIcon: method["icon"] as String,
                        isSelected:
                            _selectedPaymentMethod == (method["id"] as String),
                        isSaved: method["isSaved"] as bool,
                        onTap:
                            () => _handlePaymentMethodSelection(
                              method["id"] as String,
                            ),
                      );
                    }),
                    SizedBox(height: 3.h),

                    // Security indicator
                    const SecurityIndicator(),
                    SizedBox(height: 3.h),

                    // Payment summary - Updated with currency
                    if (_canProceedToPayment())
                      PaymentSummaryCard(
                        amount: amount,
                        fees: _groupData["processingFee"] as double,
                        currency: currencyCode,
                        recipientName: _groupData["recipientName"] as String,
                        processingTime: _groupData["processingTime"] as String,
                      ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ),

            // Pay Now button - Updated button text with proper formatting
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withValues(alpha: 0.1),
                    offset: const Offset(0, -2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _canProceedToPayment() && !_isProcessing
                            ? _handlePayNow
                            : null,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      disabledBackgroundColor: theme.colorScheme.onSurface
                          .withValues(alpha: 0.12),
                    ),
                    child:
                        _isProcessing
                            ? SizedBox(
                              height: 5.w,
                              width: 5.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  theme.colorScheme.onPrimary,
                                ),
                              ),
                            )
                            : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomIconWidget(
                                  iconName: 'lock',
                                  size: 5.w,
                                  color:
                                      _canProceedToPayment()
                                          ? theme.colorScheme.onPrimary
                                          : theme.colorScheme.onSurface
                                              .withValues(alpha: 0.38),
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  _canProceedToPayment()
                                      ? 'Pay Now - ${CurrencyConstants.formatAmount(amount + (_groupData["processingFee"] as double), currencyCode)}'
                                      : 'Select Payment Method',
                                ),
                              ],
                            ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentRoute: '/make-payment',
        onTap: (route) {
          if (route != '/make-payment') {
            Navigator.pushReplacementNamed(context, route);
          }
        },
      ),
    );
  }
}