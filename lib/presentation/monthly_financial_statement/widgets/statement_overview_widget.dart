import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';

class StatementOverviewWidget extends StatelessWidget {
  final List<Map<String, dynamic>> statements;
  final bool isLoading;
  final VoidCallback onRefresh;
  final Function(Map<String, dynamic>) onStatementSelected;

  const StatementOverviewWidget({
    super.key,
    required this.statements,
    required this.isLoading,
    required this.onRefresh,
    required this.onStatementSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (statements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: 80, color: Colors.grey[300]),
            SizedBox(height: 2.h),
            Text(
              'No statements available',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Generate your first monthly statement',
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
        itemCount: statements.length,
        itemBuilder: (context, index) {
          final statement = statements[index];
          return _StatementCard(
            statement: statement,
            onTap: () => onStatementSelected(statement),
          );
        },
      ),
    );
  }
}

class _StatementCard extends StatelessWidget {
  final Map<String, dynamic> statement;
  final VoidCallback onTap;

  const _StatementCard({required this.statement, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final totalIncome = (statement['total_income'] as num).toDouble();
    final totalExpenses = (statement['total_expenses'] as num).toDouble();
    final totalSavings = (statement['total_savings'] as num).toDouble();
    final netCashFlow = (statement['net_cash_flow'] as num).toDouble();

    final periodStart = DateTime.parse(statement['period_start']);
    final periodEnd = DateTime.parse(statement['period_end']);

    final isPositive = netCashFlow >= 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getMonthName(periodStart.month)} ${periodStart.year}',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${periodStart.day}/${periodStart.month} - ${periodEnd.day}/${periodEnd.month}',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
              ],
            ),
            SizedBox(height: 3.h),

            // Net Cash Flow
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors:
                      isPositive
                          ? [Colors.green.shade400, Colors.green.shade600]
                          : [Colors.red.shade400, Colors.red.shade600],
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
                        'Net Cash Flow',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        CurrencyConstants.formatUGX(netCashFlow.abs()),
                        style: GoogleFonts.inter(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    isPositive ? Icons.trending_up : Icons.trending_down,
                    size: 40,
                    color: Colors.white,
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),

            // Summary Grid
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Income',
                    totalIncome,
                    Colors.blue,
                    Icons.arrow_downward,
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: _buildSummaryItem(
                    'Expenses',
                    totalExpenses,
                    Colors.orange,
                    Icons.arrow_upward,
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: _buildSummaryItem(
                    'Savings',
                    totalSavings,
                    Colors.green,
                    Icons.savings_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    double amount,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 10.sp, color: Colors.grey[700]),
          ),
          SizedBox(height: 0.5.h),
          Text(
            CurrencyConstants.formatUGX(amount),
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}