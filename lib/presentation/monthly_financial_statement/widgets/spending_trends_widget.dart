import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';

class SpendingTrendsWidget extends StatelessWidget {
  final List<Map<String, dynamic>> statements;

  const SpendingTrendsWidget({Key? key, required this.statements}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (statements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.trending_up_outlined, size: 80, color: Colors.grey[300]),
            SizedBox(height: 2.h),
            Text(
              'No trend data',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Generate statements to see trends',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    // Calculate averages
    double totalIncome = 0;
    double totalExpenses = 0;
    double totalSavings = 0;

    for (final statement in statements) {
      totalIncome += (statement['total_income'] as num).toDouble();
      totalExpenses += (statement['total_expenses'] as num).toDouble();
      totalSavings += (statement['total_savings'] as num).toDouble();
    }

    final avgIncome = totalIncome / statements.length;
    final avgExpenses = totalExpenses / statements.length;
    final avgSavings = totalSavings / statements.length;
    final savingsRate =
        totalIncome > 0 ? (totalSavings / totalIncome * 100) : 0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Summary Cards
          _buildAverageCard('Average Income', avgIncome, Colors.blue),
          SizedBox(height: 2.h),
          _buildAverageCard('Average Expenses', avgExpenses, Colors.red),
          SizedBox(height: 2.h),
          _buildAverageCard('Average Savings', avgSavings, Colors.green),
          SizedBox(height: 2.h),

          // Savings Rate
          Container(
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
                  'Savings Rate',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  '${savingsRate.toStringAsFixed(1)}%',
                  style: GoogleFonts.inter(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Trend Chart
          Text(
            'Monthly Trends',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 2.h),

          Container(
            height: 40.h,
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
            child: _buildTrendChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildAverageCard(String label, double amount, Color color) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.grey[700]),
          ),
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

  Widget _buildTrendChart() {
    final sortedStatements = List<Map<String, dynamic>>.from(statements)
      ..sort((a, b) => a['period_start'].compareTo(b['period_start']));

    final incomeSpots = <FlSpot>[];
    final expenseSpots = <FlSpot>[];
    final savingsSpots = <FlSpot>[];

    for (var i = 0; i < sortedStatements.length; i++) {
      final statement = sortedStatements[i];
      incomeSpots.add(
        FlSpot(i.toDouble(), (statement['total_income'] as num).toDouble()),
      );
      expenseSpots.add(
        FlSpot(i.toDouble(), (statement['total_expenses'] as num).toDouble()),
      );
      savingsSpots.add(
        FlSpot(i.toDouble(), (statement['total_savings'] as num).toDouble()),
      );
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 &&
                    value.toInt() < sortedStatements.length) {
                  final date = DateTime.parse(
                    sortedStatements[value.toInt()]['period_start'],
                  );
                  return Text(
                    '${date.month}/${date.year.toString().substring(2)}',
                    style: GoogleFonts.inter(fontSize: 10.sp),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: incomeSpots,
            color: Colors.blue,
            barWidth: 3,
            dotData: FlDotData(show: true),
          ),
          LineChartBarData(
            spots: expenseSpots,
            color: Colors.red,
            barWidth: 3,
            dotData: FlDotData(show: true),
          ),
          LineChartBarData(
            spots: savingsSpots,
            color: Colors.green,
            barWidth: 3,
            dotData: FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}