import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';
import '../../../services/loan_calculator_service.dart';

class LoanComparisonTab extends StatefulWidget {
  final Map<String, dynamic>? currentCalculation;

  const LoanComparisonTab({super.key, this.currentCalculation});

  @override
  State<LoanComparisonTab> createState() => _LoanComparisonTabState();
}

class _LoanComparisonTabState extends State<LoanComparisonTab> {
  final _loanService = LoanCalculatorService();

  List<Map<String, dynamic>> _lenders = [];
  List<Map<String, dynamic>> _comparisons = [];
  bool _isLoading = false;
  bool _isComparing = false;

  double _comparisonAmount = 5000000;
  int _comparisonTerm = 12;

  @override
  void initState() {
    super.initState();
    _loadLenders();
  }

  Future<void> _loadLenders() async {
    setState(() => _isLoading = true);
    try {
      final lenders = await _loanService.getLenders();
      setState(() {
        _lenders = lenders;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading lenders: $e')));
      }
    }
  }

  Future<void> _compareLenders() async {
    if (_lenders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No lenders available for comparison')),
      );
      return;
    }

    setState(() => _isComparing = true);
    try {
      final comparisons = await _loanService.compareLenders(
        amount: _comparisonAmount,
        termMonths: _comparisonTerm,
      );

      setState(() {
        _comparisons = comparisons;
        _isComparing = false;
      });
    } catch (e) {
      setState(() => _isComparing = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Comparison error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Comparison Parameters
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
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
                Text(
                  'Compare Lenders',
                  style: GoogleFonts.inter(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),

                // Amount Slider
                Text(
                  'Loan Amount: ${CurrencyConstants.formatUGX(_comparisonAmount)}',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Slider(
                  value: _comparisonAmount,
                  min: 100000,
                  max: 50000000,
                  divisions: 499,
                  onChanged:
                      (value) => setState(() => _comparisonAmount = value),
                ),

                SizedBox(height: 2.h),

                // Term Slider
                Text(
                  'Loan Term: $_comparisonTerm months',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Slider(
                  value: _comparisonTerm.toDouble(),
                  min: 3,
                  max: 60,
                  divisions: 57,
                  onChanged:
                      (value) =>
                          setState(() => _comparisonTerm = value.round()),
                ),

                SizedBox(height: 2.h),

                ElevatedButton(
                  onPressed: _isComparing ? null : _compareLenders,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child:
                      _isComparing
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                            'Compare Lenders',
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                ),
              ],
            ),
          ),

          if (_comparisons.isNotEmpty) ...[
            SizedBox(height: 3.h),
            Text(
              'Comparison Results',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2.h),

            ..._comparisons.asMap().entries.map((entry) {
              final index = entry.key;
              final comparison = entry.value;
              return _LenderComparisonCard(
                comparison: comparison,
                rank: index + 1,
                isBest: index == 0,
              );
            }),
          ] else if (!_isComparing) ...[
            SizedBox(height: 4.h),
            Center(
              child: Column(
                children: [
                  Icon(Icons.compare_arrows, size: 80, color: Colors.grey[300]),
                  SizedBox(height: 2.h),
                  Text(
                    'Compare loan offers',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Find the best loan terms for your needs',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LenderComparisonCard extends StatelessWidget {
  final Map<String, dynamic> comparison;
  final int rank;
  final bool isBest;

  const _LenderComparisonCard({
    required this.comparison,
    required this.rank,
    required this.isBest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color:
            isBest
                ? Theme.of(context).primaryColor.withAlpha(26)
                : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border:
            isBest
                ? Border.all(color: Theme.of(context).primaryColor, width: 2)
                : null,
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
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color:
                      isBest
                          ? Theme.of(context).primaryColor
                          : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: isBest ? Colors.white : Colors.grey[700],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comparison['lender_name'],
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      comparison['lender_type']
                          .toString()
                          .split('.')
                          .last
                          .toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (isBest)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.w,
                    vertical: 0.5.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'BEST',
                    style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem(
                'Monthly Payment',
                CurrencyConstants.formatUGX(
                  double.parse(comparison['monthly_payment']),
                ),
              ),
              _buildInfoItem(
                'Interest Rate',
                '${comparison['interest_rate'].toStringAsFixed(1)}%',
              ),
            ],
          ),

          SizedBox(height: 1.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem(
                'Total Cost',
                CurrencyConstants.formatUGX(
                  double.parse(comparison['total_cost']),
                ),
              ),
              _buildInfoItem(
                'Processing Fee',
                CurrencyConstants.formatUGX(
                  double.parse(comparison['processing_fee']),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11.sp, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}