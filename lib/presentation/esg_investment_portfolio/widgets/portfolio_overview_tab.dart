import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PortfolioOverviewTab extends StatelessWidget {
  final Map<String, dynamic> portfolio;
  final List<dynamic> investments;
  final Map<String, dynamic> stats;

  const PortfolioOverviewTab({
    super.key,
    required this.portfolio,
    required this.investments,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Portfolio value card
          _buildValueCard(context),
          SizedBox(height: 16.h),
          // Sector distribution pie chart
          _buildSectorDistribution(context),
          SizedBox(height: 16.h),
          // ESG metrics row
          _buildEsgMetrics(context),
          SizedBox(height: 16.h),
          // Investments list
          _buildInvestmentsList(context),
        ],
      ),
    );
  }

  Widget _buildValueCard(BuildContext context) {
    final totalValue = (stats['total_value'] as num?)?.toDouble() ?? 0.0;
    final investmentsCount = stats['investments_count'] as int? ?? 0;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Portfolio Value',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '\$${totalValue.toStringAsFixed(2)}',
            style: GoogleFonts.inter(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              _buildStatChip(
                icon: Icons.account_balance_wallet,
                label: '$investmentsCount',
                sublabel: 'Investments',
              ),
              SizedBox(width: 12.w),
              _buildStatChip(
                icon: Icons.trending_up,
                label: '${stats['esg_score'] ?? 0}',
                sublabel: 'ESG Score',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String sublabel,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(51),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20.sp),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                sublabel,
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectorDistribution(BuildContext context) {
    final sectorDistribution =
        stats['sector_distribution'] as Map<String, dynamic>? ?? {};

    if (sectorDistribution.isEmpty) {
      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Text(
            'No sector data available',
            style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.grey),
          ),
        ),
      );
    }

    final sections = sectorDistribution.entries.map((entry) {
      final percentage = (entry.value as num).toDouble();
      return PieChartSectionData(
        value: percentage,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 100,
        titleStyle: GoogleFonts.inter(
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        color: _getSectorColor(entry.key),
      );
    }).toList();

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
            'Sector Distribution',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            height: 200.h,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 8.h,
            children: sectorDistribution.entries.map((entry) {
              return _buildLegendItem(
                entry.key,
                _getSectorColor(entry.key),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getSectorColor(String sector) {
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

  Widget _buildLegendItem(String sector, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12.w,
          height: 12.h,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          sector.replaceAll('_', ' '),
          style: GoogleFonts.inter(fontSize: 12.sp),
        ),
      ],
    );
  }

  Widget _buildEsgMetrics(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.eco,
            label: 'Carbon Offset',
            value: '${stats['carbon_offset'] ?? 0} kg',
            color: const Color(0xFF4CAF50),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.people,
            label: 'Social Impact',
            value: '${stats['social_impact'] ?? 0}',
            color: const Color(0xFF2196F3),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.gavel,
            label: 'Governance',
            value: '${stats['governance_score'] ?? 0}',
            color: const Color(0xFFFF9800),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: 8.h),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10.sp,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),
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

  Widget _buildInvestmentsList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Investments',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        ...investments.map((investment) {
          return _buildInvestmentCard(context, investment);
        }),
      ],
    );
  }

  Widget _buildInvestmentCard(
      BuildContext context, Map<String, dynamic> investment) {
    final esgRating = investment['esg_rating'] as String? ?? 'N/A';
    final allocation =
        (investment['allocation_percentage'] as num?)?.toDouble() ?? 0.0;
    final value = (investment['current_value'] as num?)?.toDouble() ?? 0.0;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.h,
            decoration: BoxDecoration(
              color: _getSectorColor(investment['sector']).withAlpha(51),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                esgRating,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: _getSectorColor(investment['sector']),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  investment['investment_name'] ?? 'Unknown',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  (investment['sector'] as String?)?.replaceAll('_', ' ') ??
                      'Unknown',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${value.toStringAsFixed(2)}',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${allocation.toStringAsFixed(1)}%',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: const Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}