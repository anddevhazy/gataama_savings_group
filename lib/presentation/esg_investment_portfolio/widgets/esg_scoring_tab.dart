import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EsgScoringTab extends StatelessWidget {
  final Map<String, dynamic> portfolio;
  final List<dynamic> investments;

  const EsgScoringTab({
    super.key,
    required this.portfolio,
    required this.investments,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverallScore(context),
          SizedBox(height: 20.h),
          _buildScoreBreakdown(context),
          SizedBox(height: 20.h),
          _buildRatingDistribution(context),
          SizedBox(height: 20.h),
          _buildInvestmentRatings(context),
        ],
      ),
    );
  }

  Widget _buildOverallScore(BuildContext context) {
    final esgScore = (portfolio['esg_score'] as num?)?.toDouble() ?? 0.0;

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
        children: [
          Text(
            'Overall ESG Score',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 16.h),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120.w,
                height: 120.h,
                child: CircularProgressIndicator(
                  value: esgScore / 5.0,
                  strokeWidth: 12.w,
                  backgroundColor: Colors.white.withAlpha(77),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              Column(
                children: [
                  Text(
                    esgScore.toStringAsFixed(1),
                    style: GoogleFonts.inter(
                      fontSize: 36.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'out of 5.0',
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            _getScoreLabel(esgScore),
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  String _getScoreLabel(double score) {
    if (score >= 4.5) return 'Excellent';
    if (score >= 4.0) return 'Very Good';
    if (score >= 3.5) return 'Good';
    if (score >= 3.0) return 'Fair';
    return 'Needs Improvement';
  }

  Widget _buildScoreBreakdown(BuildContext context) {
    final environmental =
        (portfolio['carbon_offset_kg'] as num?)?.toDouble() ?? 0.0;
    final social =
        (portfolio['social_impact_score'] as num?)?.toDouble() ?? 0.0;
    final governance =
        (portfolio['governance_score'] as num?)?.toDouble() ?? 0.0;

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
            'ESG Score Breakdown',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16.h),
          _buildScoreBar(
            context,
            label: 'Environmental',
            value: environmental / 10000,
            color: const Color(0xFF4CAF50),
            icon: Icons.eco,
          ),
          SizedBox(height: 12.h),
          _buildScoreBar(
            context,
            label: 'Social',
            value: social / 100,
            color: const Color(0xFF2196F3),
            icon: Icons.people,
          ),
          SizedBox(height: 12.h),
          _buildScoreBar(
            context,
            label: 'Governance',
            value: governance / 100,
            color: const Color(0xFFFF9800),
            icon: Icons.gavel,
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBar(
    BuildContext context, {
    required String label,
    required double value,
    required Color color,
    required IconData icon,
  }) {
    final clampedValue = value.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: GoogleFonts.inter(fontSize: 14.sp),
            ),
            const Spacer(),
            Text(
              '${(clampedValue * 100).toStringAsFixed(0)}%',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: clampedValue,
            minHeight: 8.h,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingDistribution(BuildContext context) {
    final ratingCounts = <String, int>{};
    for (var investment in investments) {
      final rating = investment['esg_rating'] as String? ?? 'N/A';
      ratingCounts[rating] = (ratingCounts[rating] ?? 0) + 1;
    }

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
            'ESG Rating Distribution',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: ratingCounts.entries.map((entry) {
              return _buildRatingChip(entry.key, entry.value);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingChip(String rating, int count) {
    final color = _getRatingColor(rating);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating,
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRatingColor(String rating) {
    switch (rating) {
      case 'AAA':
        return const Color(0xFF4CAF50);
      case 'AA':
        return const Color(0xFF8BC34A);
      case 'A':
        return const Color(0xFFCDDC39);
      case 'BBB':
        return const Color(0xFFFFEB3B);
      case 'BB':
        return const Color(0xFFFFC107);
      case 'B':
        return const Color(0xFFFF9800);
      case 'CCC':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  Widget _buildInvestmentRatings(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Investment ESG Ratings',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        ...investments.map((investment) {
          return _buildInvestmentRatingCard(context, investment);
        }),
      ],
    );
  }

  Widget _buildInvestmentRatingCard(
      BuildContext context, Map<String, dynamic> investment) {
    final rating = investment['esg_rating'] as String? ?? 'N/A';
    final color = _getRatingColor(rating);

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
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              color: color.withAlpha(51),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                rating,
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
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
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Icon(Icons.eco,
                        size: 14.sp, color: const Color(0xFF4CAF50)),
                    SizedBox(width: 4.w),
                    Text(
                      'Carbon: ${investment['carbon_footprint'] ?? 0} kg',
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 16.sp,
            color: Colors.grey.shade400,
          ),
        ],
      ),
    );
  }
}