import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';
import '../../../services/loan_calculator_service.dart';

class ActiveLoansTab extends StatelessWidget {
  final List<Map<String, dynamic>> savedCalculations;
  final bool isLoading;
  final VoidCallback onRefresh;

  const ActiveLoansTab({
    super.key,
    required this.savedCalculations,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (savedCalculations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calculate_outlined, size: 80, color: Colors.grey[300]),
            SizedBox(height: 2.h),
            Text(
              'No saved calculations',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Calculate and save a loan to see it here',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.builder(
        padding: EdgeInsets.all(4.w),
        itemCount: savedCalculations.length,
        itemBuilder: (context, index) {
          final calculation = savedCalculations[index];
          return _LoanCard(
            calculation: calculation,
            onDelete: () async {
              await LoanCalculatorService().deleteCalculation(
                calculation['id'],
              );
              onRefresh();
            },
          );
        },
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Map<String, dynamic> calculation;
  final VoidCallback onDelete;

  const _LoanCard({required this.calculation, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final principalAmount = (calculation['principal_amount'] as num).toDouble();
    final monthlyPayment = (calculation['monthly_payment'] as num).toDouble();
    final totalCost = (calculation['total_cost'] as num).toDouble();
    final interestRate = (calculation['interest_rate'] as num).toDouble();
    final termMonths = calculation['term_months'] as int;

    return Container(
      margin: EdgeInsets.only(bottom: 3.h),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  calculation['calculation_name'] ?? 'Unnamed Calculation',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: () => _showDeleteDialog(context),
                icon: const Icon(Icons.delete_outline),
                color: Colors.red,
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Principal Amount
          _buildInfoRow(
            'Loan Amount',
            CurrencyConstants.formatUGX(principalAmount),
            Colors.blue,
          ),
          SizedBox(height: 1.h),

          // Interest Rate & Term
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(
                  'Interest Rate',
                  '${interestRate.toStringAsFixed(1)}% APR',
                  Colors.orange,
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildInfoRow(
                  'Term',
                  '$termMonths months',
                  Colors.purple,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Monthly Payment Card
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withAlpha(204),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Payment',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      CurrencyConstants.formatUGX(monthlyPayment),
                      style: GoogleFonts.inter(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total Cost',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      CurrencyConstants.formatUGX(totalCost),
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (calculation['lender_name'] != null) ...[
            SizedBox(height: 2.h),
            Row(
              children: [
                const Icon(Icons.account_balance, size: 16, color: Colors.grey),
                SizedBox(width: 2.w),
                Text(
                  calculation['lender_name'],
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12.sp, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Calculation'),
            content: const Text(
              'Are you sure you want to delete this calculation?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onDelete();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }
}