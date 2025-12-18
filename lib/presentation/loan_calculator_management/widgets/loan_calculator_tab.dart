import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';
import '../../../services/loan_calculator_service.dart';

class LoanCalculatorTab extends StatefulWidget {
  final Function(Map<String, dynamic>) onCalculationChanged;
  final VoidCallback onRefresh;

  const LoanCalculatorTab({
    super.key,
    required this.onCalculationChanged,
    required this.onRefresh,
  });

  @override
  State<LoanCalculatorTab> createState() => _LoanCalculatorTabState();
}

class _LoanCalculatorTabState extends State<LoanCalculatorTab> {
  final _loanService = LoanCalculatorService();
  final _formKey = GlobalKey<FormState>();

  double _loanAmount = 5000000; // UGX 5M
  double _interestRate = 15.0; // 15% APR
  int _loanTerm = 12; // 12 months
  double _processingFee = 0;
  double _insuranceCost = 0;

  Map<String, dynamic>? _calculationResult;
  bool _isCalculating = false;
  bool _showAdvanced = false;

  Future<void> _calculateLoan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isCalculating = true);
    try {
      final result = await _loanService.calculateLoan(
        principalAmount: _loanAmount,
        interestRate: _interestRate,
        termMonths: _loanTerm,
        processingFee: _processingFee,
        insuranceCost: _insuranceCost,
      );

      setState(() {
        _calculationResult = result;
        _isCalculating = false;
      });

      widget.onCalculationChanged(result);
    } catch (e) {
      setState(() => _isCalculating = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Calculation error: $e')));
      }
    }
  }

  Future<void> _saveCalculation() async {
    if (_calculationResult == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please calculate first')));
      return;
    }

    final name = await showDialog<String>(
      context: context,
      builder:
          (context) => _SaveCalculationDialog(
            defaultName:
                'Loan ${CurrencyConstants.formatUGX(_loanAmount)} @ ${_interestRate.toStringAsFixed(1)}%',
          ),
    );

    if (name == null) return;

    try {
      await _loanService.saveLoanCalculation(
        calculationName: name,
        principalAmount: _loanAmount,
        interestRate: _interestRate,
        termMonths: _loanTerm,
        processingFee: _processingFee,
        insuranceCost: _insuranceCost,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Calculation saved successfully')),
        );
        widget.onRefresh();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Loan Amount Slider
            _buildSliderSection(
              label: 'Loan Amount (UGX)',
              value: _loanAmount,
              min: 100000,
              max: 50000000,
              divisions: 499,
              onChanged: (value) => setState(() => _loanAmount = value),
              displayValue: CurrencyConstants.formatUGX(_loanAmount),
            ),
            SizedBox(height: 3.h),

            // Interest Rate Slider
            _buildSliderSection(
              label: 'Interest Rate (% per year)',
              value: _interestRate,
              min: 5.0,
              max: 35.0,
              divisions: 60,
              onChanged: (value) => setState(() => _interestRate = value),
              displayValue: '${_interestRate.toStringAsFixed(1)}%',
            ),
            SizedBox(height: 3.h),

            // Loan Term Slider
            _buildSliderSection(
              label: 'Loan Term (months)',
              value: _loanTerm.toDouble(),
              min: 3,
              max: 60,
              divisions: 57,
              onChanged: (value) => setState(() => _loanTerm = value.round()),
              displayValue: '$_loanTerm months',
            ),
            SizedBox(height: 2.h),

            // Advanced Options Toggle
            TextButton.icon(
              onPressed: () => setState(() => _showAdvanced = !_showAdvanced),
              icon: Icon(_showAdvanced ? Icons.expand_less : Icons.expand_more),
              label: const Text('Advanced Options'),
            ),

            if (_showAdvanced) ...[
              SizedBox(height: 2.h),
              _buildTextField(
                label: 'Processing Fee (UGX)',
                value: _processingFee.toString(),
                onChanged:
                    (value) => setState(
                      () => _processingFee = double.tryParse(value) ?? 0,
                    ),
              ),
              SizedBox(height: 2.h),
              _buildTextField(
                label: 'Insurance Cost (UGX)',
                value: _insuranceCost.toString(),
                onChanged:
                    (value) => setState(
                      () => _insuranceCost = double.tryParse(value) ?? 0,
                    ),
              ),
            ],

            SizedBox(height: 3.h),

            // Calculate Button
            ElevatedButton(
              onPressed: _isCalculating ? null : _calculateLoan,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                padding: EdgeInsets.symmetric(vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child:
                  _isCalculating
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                        'Calculate',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
            ),

            if (_calculationResult != null) ...[
              SizedBox(height: 3.h),
              _buildResultCard(),
              SizedBox(height: 2.h),
              OutlinedButton.icon(
                onPressed: _saveCalculation,
                icon: const Icon(Icons.save),
                label: const Text('Save Calculation'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSliderSection({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Function(double) onChanged,
    required String displayValue,
  }) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  displayValue,
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required Function(String) onChanged,
  }) {
    return TextField(
      controller: TextEditingController(text: value),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      keyboardType: TextInputType.number,
      onChanged: onChanged,
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withAlpha(204),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Monthly Payment',
            style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.white70),
          ),
          SizedBox(height: 1.h),
          Text(
            CurrencyConstants.formatUGX(
              double.parse(_calculationResult!['monthly_payment']),
            ),
            style: GoogleFonts.inter(
              fontSize: 28.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildResultItem(
                'Total Interest',
                CurrencyConstants.formatUGX(
                  double.parse(_calculationResult!['total_interest']),
                ),
              ),
              _buildResultItem(
                'Total Cost',
                CurrencyConstants.formatUGX(
                  double.parse(_calculationResult!['total_cost']),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12.sp, color: Colors.white70),
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _SaveCalculationDialog extends StatefulWidget {
  final String defaultName;

  const _SaveCalculationDialog({required this.defaultName});

  @override
  State<_SaveCalculationDialog> createState() => _SaveCalculationDialogState();
}

class _SaveCalculationDialogState extends State<_SaveCalculationDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.defaultName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save Calculation'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Calculation Name',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}