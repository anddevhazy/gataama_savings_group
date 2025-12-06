import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TaxDashboardWidget extends StatelessWidget {
  final Map<String, dynamic> summary;
  final VoidCallback onRefresh;

  const TaxDashboardWidget({
    super.key,
    required this.summary,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final potentialSavings =
        (summary['total_potential_savings'] as num?)?.toDouble() ?? 0.0;
    final harvestedBenefits =
        (summary['harvested_benefits'] as num?)?.toDouble() ?? 0.0;
    final opportunitiesCount = summary['opportunities_count'] as int? ?? 0;
    final strategiesCount = summary['strategies_count'] as int? ?? 0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSavingsSummaryCard(
            context,
            potentialSavings,
            harvestedBenefits,
          ),
          SizedBox(height: 20.h),
          _buildMetricsRow(
            context,
            opportunitiesCount,
            strategiesCount,
          ),
          SizedBox(height: 20.h),
          _buildTaxCalendar(context),
          SizedBox(height: 20.h),
          _buildQuickActions(context),
        ],
      ),
    );
  }

  Widget _buildSavingsSummaryCard(
    BuildContext context,
    double potentialSavings,
    double harvestedBenefits,
  ) {
    return Container(
      padding: EdgeInsets.all(24.w),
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
          Row(
            children: [
              Icon(Icons.account_balance_wallet,
                  color: Colors.white, size: 32.sp),
              SizedBox(width: 12.w),
              Text(
                'Tax Savings',
                style: GoogleFonts.inter(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          _buildSavingsItem(
            label: 'Potential Savings',
            value: '\$${potentialSavings.toStringAsFixed(2)}',
            icon: Icons.trending_up,
          ),
          SizedBox(height: 16.h),
          _buildSavingsItem(
            label: 'Harvested Benefits',
            value: '\$${harvestedBenefits.toStringAsFixed(2)}',
            icon: Icons.check_circle,
          ),
          SizedBox(height: 16.h),
          _buildSavingsItem(
            label: 'Total Tax Optimization',
            value:
                '\$${(potentialSavings + harvestedBenefits).toStringAsFixed(2)}',
            icon: Icons.savings,
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(51),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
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
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(
    BuildContext context,
    int opportunitiesCount,
    int strategiesCount,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.lightbulb,
            value: opportunitiesCount.toString(),
            label: 'Opportunities',
            color: const Color(0xFFFF9800),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.assignment,
            value: strategiesCount.toString(),
            label: 'Strategies',
            color: const Color(0xFF4CAF50),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32.sp),
          SizedBox(height: 12.h),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaxCalendar(BuildContext context) {
    final today = DateTime.now();
    final taxDeadline = DateTime(today.year, 4, 15);
    final daysUntilDeadline = taxDeadline.difference(today).inDays;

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
          Row(
            children: [
              Icon(Icons.calendar_today, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                'Tax Calendar',
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildCalendarItem(
            date: 'April 15, ${taxDeadline.year}',
            event: 'Tax Filing Deadline',
            daysLeft: daysUntilDeadline > 0 ? daysUntilDeadline : 0,
            isPast: daysUntilDeadline < 0,
          ),
          SizedBox(height: 8.h),
          _buildCalendarItem(
            date: 'December 31, ${today.year}',
            event: 'Year-End Tax Planning',
            daysLeft: DateTime(today.year, 12, 31).difference(today).inDays,
            isPast: false,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarItem({
    required String date,
    required String event,
    required int daysLeft,
    required bool isPast,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isPast ? Colors.grey.shade200 : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: isPast ? Colors.grey : const Color(0xFFFF9800),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  date,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          if (!isPast)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFF9800),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$daysLeft days',
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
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
            'Quick Actions',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16.h),
          _buildActionButton(
            icon: Icons.add_circle,
            label: 'Create Tax Strategy',
            color: const Color(0xFF4CAF50),
            onTap: () {
              // Navigate to create strategy
            },
          ),
          SizedBox(height: 8.h),
          _buildActionButton(
            icon: Icons.upload_file,
            label: 'Upload Tax Document',
            color: const Color(0xFF2196F3),
            onTap: () {
              // Navigate to upload document
            },
          ),
          SizedBox(height: 8.h),
          _buildActionButton(
            icon: Icons.analytics,
            label: 'View Tax Report',
            color: const Color(0xFFFF9800),
            onTap: () {
              // Navigate to tax report
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: color.withAlpha(26),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(77)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}