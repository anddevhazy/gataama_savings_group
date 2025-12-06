import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PerformanceAnalyticsTab extends StatelessWidget {
  final Map<String, dynamic> portfolio;
  final List<dynamic> investments;
  final List<dynamic> news;

  const PerformanceAnalyticsTab({
    super.key,
    required this.portfolio,
    required this.investments,
    required this.news,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPerformanceSummary(context),
          SizedBox(height: 20.h),
          _buildAllocationChart(context),
          SizedBox(height: 20.h),
          _buildEsgNews(context),
        ],
      ),
    );
  }

  Widget _buildPerformanceSummary(BuildContext context) {
    final totalValue = (portfolio['total_value'] as num?)?.toDouble() ?? 0.0;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Portfolio Performance',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPerformanceMetric(
                label: 'Total Value',
                value: '\$${totalValue.toStringAsFixed(2)}',
                change: '+12.5%',
                isPositive: true,
              ),
              _buildPerformanceMetric(
                label: 'YTD Return',
                value: '15.2%',
                change: '+2.1%',
                isPositive: true,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPerformanceMetric(
                label: 'Risk Level',
                value: 'Moderate',
                change: 'Stable',
                isPositive: true,
              ),
              _buildPerformanceMetric(
                label: 'Volatility',
                value: '8.5%',
                change: '-1.2%',
                isPositive: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetric({
    required String label,
    required String value,
    required String change,
    required bool isPositive,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12.sp,
            color: Colors.white70,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Icon(
              isPositive ? Icons.arrow_upward : Icons.arrow_downward,
              size: 12.sp,
              color: isPositive ? Colors.greenAccent : Colors.redAccent,
            ),
            SizedBox(width: 4.w),
            Text(
              change,
              style: GoogleFonts.inter(
                fontSize: 11.sp,
                color: isPositive ? Colors.greenAccent : Colors.redAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAllocationChart(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Asset Allocation',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            height: 200.h,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barGroups: _buildBarGroups(),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < investments.length) {
                          final inv = investments[value.toInt()];
                          return Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Text(
                              _getSectorShortName(inv['sector']),
                              style: GoogleFonts.inter(fontSize: 10.sp),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40.w,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}%',
                          style: GoogleFonts.inter(fontSize: 10.sp),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey.shade300,
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups() {
    return investments.asMap().entries.map((entry) {
      final index = entry.key;
      final investment = entry.value;
      final percentage =
          (investment['allocation_percentage'] as num?)?.toDouble() ?? 0.0;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: percentage,
            color: _getSectorColor(investment['sector']),
            width: 20.w,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  String _getSectorShortName(String? sector) {
    final names = {
      'renewable_energy': 'Renew',
      'clean_tech': 'Clean',
      'social_housing': 'House',
      'healthcare': 'Health',
      'education': 'Edu',
      'sustainable_agriculture': 'Agri',
      'green_transportation': 'Trans',
    };
    return names[sector] ?? 'Other';
  }

  Color _getSectorColor(String? sector) {
    final colors = {
      'renewable_energy': const Color(0xFF4CAF50),
      'clean_tech': const Color(0xFF2196F3),
      'social_housing': const Color(0xFFFF9800),
      'healthcare': const Color(0xFFE91E63),
      'education': const Color(0xFF9C27B0),
      'sustainable_agriculture': const Color(0xFF8BC34A),
      'green_transportation': const Color(0xFF00BCD4),
    };
    return colors[sector] ?? Colors.grey;
  }

  Widget _buildEsgNews(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ESG Market News',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        ...news.map((article) {
          return _buildNewsCard(context, article);
        }),
      ],
    );
  }

  Widget _buildNewsCard(BuildContext context, Map<String, dynamic> article) {
    final publishedDate = DateTime.tryParse(article['published_date'] ?? '');
    final formattedDate = publishedDate != null
        ? '${publishedDate.day}/${publishedDate.month}/${publishedDate.year}'
        : 'Unknown';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3).withAlpha(26),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  article['source'] ?? 'Unknown',
                  style: GoogleFonts.inter(
                    fontSize: 10.sp,
                    color: const Color(0xFF2196F3),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                formattedDate,
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            article['title'] ?? 'No title',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4.h),
          Text(
            article['summary'] ?? 'No summary available',
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              color: Colors.grey.shade700,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}