import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';

class StatementDetailsWidget extends StatelessWidget {
  final Map<String, dynamic>? statement;

  const StatementDetailsWidget({super.key, this.statement});

  @override
  Widget build(BuildContext context) {
    if (statement == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.content_paste_search_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            SizedBox(height: 2.h),
            Text(
              'Select a statement',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Choose a statement from the overview to see details',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final categoryBreakdown =
        statement!['transaction_categories'] as Map<String, dynamic>? ?? {};
    final incomeBreakdown =
        statement!['income_sources'] as Map<String, dynamic>? ?? {};
    final loanObligations = statement!['loan_obligations'] as List? ?? [];

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Summary Cards
          _buildSummarySection(),
          SizedBox(height: 3.h),

          // Income Breakdown
          if (incomeBreakdown.isNotEmpty) ...[
            Text(
              'Income Sources',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2.h),
            _buildBreakdownCard(incomeBreakdown, Colors.blue),
            SizedBox(height: 3.h),
          ],

          // Category Breakdown
          if (categoryBreakdown.isNotEmpty) ...[
            Text(
              'Spending Categories',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2.h),
            _buildBreakdownCard(categoryBreakdown, Colors.orange),
            SizedBox(height: 3.h),
          ],

          // Loan Obligations
          if (loanObligations.isNotEmpty) ...[
            Text(
              'Loan Payments',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2.h),
            ...loanObligations.map((loan) => _LoanPaymentCard(loan: loan)),
          ],
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    final totalIncome = (statement!['total_income'] as num).toDouble();
    final totalExpenses = (statement!['total_expenses'] as num).toDouble();
    final totalSavings = (statement!['total_savings'] as num).toDouble();
    final totalLoanPayments =
        (statement!['total_loan_payments'] as num).toDouble();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard('Income', totalIncome, Colors.blue),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _buildSummaryCard('Expenses', totalExpenses, Colors.red),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard('Savings', totalSavings, Colors.green),
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: _buildSummaryCard(
                'Loans',
                totalLoanPayments,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String label, double amount, Color color) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 12.sp, color: Colors.grey[600]),
          ),
          SizedBox(height: 1.h),
          Text(
            CurrencyConstants.formatUGX(amount),
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard(Map<String, dynamic> breakdown, Color color) {
    final total = breakdown.values.fold<double>(
      0,
      (sum, value) => sum + (value as num).toDouble(),
    );

    return Container(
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
        children:
            breakdown.entries.map((entry) {
              final amount = (entry.value as num).toDouble();
              final percentage = total > 0 ? (amount / total * 100) : 0;

              return Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          CurrencyConstants.formatUGX(amount),
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: color.withAlpha(26),
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                            minHeight: 8,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}

class _LoanPaymentCard extends StatelessWidget {
  final Map<String, dynamic> loan;

  const _LoanPaymentCard({required this.loan});

  @override
  Widget build(BuildContext context) {
    final amount = (loan['amount'] as num).toDouble();
    final principal = (loan['principal'] as num).toDouble();
    final interest = (loan['interest'] as num).toDouble();
    final paymentDate = DateTime.parse(loan['payment_date']);

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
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
                'Payment',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${paymentDate.day}/${paymentDate.month}/${paymentDate.year}',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLoanItem('Principal', principal, Colors.green),
              _buildLoanItem('Interest', interest, Colors.orange),
              _buildLoanItem('Total', amount, Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoanItem(String label, double amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11.sp, color: Colors.grey[600]),
        ),
        Text(
          CurrencyConstants.formatUGX(amount),
          style: GoogleFonts.inter(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}