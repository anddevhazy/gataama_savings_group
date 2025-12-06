import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/currency_constants.dart';

class AmountInputSection extends StatefulWidget {
  final Function(String) onAmountChanged;
  final String? groupId;

  const AmountInputSection({
    super.key,
    required this.onAmountChanged,
    this.groupId,
  });

  @override
  State<AmountInputSection> createState() => _AmountInputSectionState();
}

class _AmountInputSectionState extends State<AmountInputSection> {
  final TextEditingController _amountController = TextEditingController();
  double _serviceCharge = 10000.0;
  double _totalAmount = 0.0;
  bool _isLoadingFees = true;

  @override
  void initState() {
    super.initState();
    _loadServiceCharge();
  }

  Future<void> _loadServiceCharge() async {
    // Load service charge from group settings
    if (widget.groupId != null) {
      try {
        final response = await Supabase.instance.client
            .from('savings_groups')
            .select('service_charge_amount')
            .eq('id', widget.groupId!)
            .single();

        setState(() {
          _serviceCharge =
              (response['service_charge_amount'] as num?)?.toDouble() ??
                  10000.0;
          _isLoadingFees = false;
        });
      } catch (e) {
        setState(() {
          _serviceCharge = 10000.0;
          _isLoadingFees = false;
        });
      }
    } else {
      setState(() {
        _isLoadingFees = false;
      });
    }
  }

  void _calculateTotal(String amount) {
    if (amount.isEmpty) {
      setState(() {
        _totalAmount = 0.0;
      });
      widget.onAmountChanged('0');
      return;
    }

    final contribution = double.tryParse(amount) ?? 0.0;
    setState(() {
      _totalAmount = contribution + _serviceCharge;
    });
    widget.onAmountChanged(_totalAmount.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment Amount',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                      color: Theme.of(context).colorScheme.primary, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(CurrencyConstants.ugandanShilling.flag,
                        style: const TextStyle(fontSize: 16)),
                    SizedBox(width: 1.w),
                    Text(
                      CurrencyConstants.ugandanShilling.code,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Contribution Amount Input
          TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            onChanged: _calculateTotal,
            decoration: InputDecoration(
              labelText: 'Contribution Amount',
              prefixText: CurrencyConstants.ugandanShilling.symbol,
              hintText: '0',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.orange.shade700),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.red.shade700),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          // Fee Breakdown Card
          if (!_isLoadingFees)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt_long,
                          color: Colors.orange.shade700, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Payment Breakdown',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildFeeRow(
                    'Contribution',
                    _amountController.text.isEmpty
                        ? 0.0
                        : double.parse(_amountController.text),
                    false,
                  ),
                  const SizedBox(height: 8),
                  _buildFeeRow(
                    'Service Charge',
                    _serviceCharge,
                    false,
                  ),
                  const Divider(height: 16),
                  _buildFeeRow(
                    'Total Amount',
                    _totalAmount,
                    true,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.blue.shade700, size: 18),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Service charge of ${CurrencyConstants.ugandanShilling.format(_serviceCharge)} is applied to every payment',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          SizedBox(height: 2.h),
          _buildQuickAmountButtons(
              Theme.of(context), CurrencyConstants.ugandanShilling),
        ],
      ),
    );
  }

  Widget _buildFeeRow(String label, double amount, bool isTotal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.orange.shade900 : Colors.grey.shade700,
          ),
        ),
        Text(
          CurrencyConstants.ugandanShilling.format(amount),
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal ? Colors.orange.shade900 : Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAmountButtons(ThemeData theme, Currency currencyData) {
    final quickAmounts = _getQuickAmounts(_totalAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Select',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        SizedBox(height: 1.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: quickAmounts.map((amount) {
            return OutlinedButton(
              onPressed: () {
                _amountController.text = amount.toStringAsFixed(2);
                _calculateTotal(_amountController.text);
              },
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: 4.w,
                  vertical: 1.h,
                ),
              ),
              child: Text(
                '${currencyData.symbol} ${amount.toStringAsFixed(0)}',
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  List<double> _getQuickAmounts(double baseAmount) {
    return [baseAmount * 0.5, baseAmount, baseAmount * 1.5, baseAmount * 2];
  }
}
