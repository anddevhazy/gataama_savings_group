import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:fl_chart/fl_chart.dart';

class RetirementCalculatorWidget extends StatelessWidget {
  final dynamic plan;
  final VoidCallback onUpdate;

  const RetirementCalculatorWidget({
    super.key,
    required this.plan,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final planName = plan['plan_name'] ?? 'Retirement Plan';
    final currentAge = plan['current_age'] ?? 30;
    final retirementAge = plan['retirement_age'] ?? 65;
    final currentSavings = (plan['current_savings'] ?? 0).toDouble();
    final monthlyContribution = (plan['monthly_contribution'] ?? 0).toDouble();
    final expectedReturn = (plan['expected_return_rate'] ?? 7.5).toDouble();
    final projectedAmount = (plan['projected_amount'] ?? 0).toDouble();

    final yearsToRetirement = retirementAge - currentAge;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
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
                  planName,
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1B365D),
                  ),
                ),
              ),
              IconButton(
                onPressed: onUpdate,
                icon: const Icon(Icons.edit, color: Color(0xFF00A19A)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Current Age', '$currentAge years', Icons.cake),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Retirement Age',
            '$retirementAge years',
            Icons.beach_access,
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Years to Retirement',
            '$yearsToRetirement years',
            Icons.timeline,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B365D), Color(0xFF00A19A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Projected Retirement Fund',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.white.withAlpha(230),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'UGX ${projectedAmount.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Growth Projection',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1B365D),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: LineChart(
              _buildChartData(
                currentAge,
                retirementAge,
                currentSavings,
                monthlyContribution,
                expectedReturn,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Current Savings',
                  'UGX ${currentSavings.toStringAsFixed(0)}',
                  const Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Monthly Contribution',
                  'UGX ${monthlyContribution.toStringAsFixed(0)}',
                  const Color(0xFF00A19A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Expected Return',
                  '${expectedReturn.toStringAsFixed(1)}%',
                  const Color(0xFF6B2C91),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Investment Period',
                  '$yearsToRetirement years',
                  const Color(0xFFFF6B35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF00A19A).withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF00A19A)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: const Color(0xFF6B7280),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1B365D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11.sp,
              color: color.withAlpha(204),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  LineChartData _buildChartData(
    int currentAge,
    int retirementAge,
    double currentSavings,
    double monthlyContribution,
    double expectedReturn,
  ) {
    final years = retirementAge - currentAge;
    final spots = <FlSpot>[];

    for (int i = 0; i <= years; i++) {
      final months = i * 12;
      final monthlyRate = expectedReturn / 12 / 100;
      final fvCurrentSavings = currentSavings * pow(1 + monthlyRate, months);
      final fvContributions =
          monthlyContribution *
          ((pow(1 + monthlyRate, months) - 1) / monthlyRate);
      final totalValue = fvCurrentSavings + fvContributions;

      spots.add(FlSpot(i.toDouble(), totalValue));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 500000,
        getDrawingHorizontalLine: (value) {
          return FlLine(color: const Color(0xFFE0E0E0), strokeWidth: 1);
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 5,
            getTitlesWidget: (value, meta) {
              return Text(
                '${currentAge + value.toInt()}',
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  color: const Color(0xFF6B7280),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 60,
            getTitlesWidget: (value, meta) {
              return Text(
                '${(value / 1000000).toStringAsFixed(0)}M',
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  color: const Color(0xFF6B7280),
                ),
              );
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: years.toDouble(),
      minY: 0,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: const Color(0xFF00A19A),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                const Color(0xFF00A19A).withAlpha(77),
                const Color(0xFF00A19A).withAlpha(0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}
