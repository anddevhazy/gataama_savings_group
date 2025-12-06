import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ImpactMetricsTab extends StatelessWidget {
  final Map<String, dynamic> portfolio;
  final List<dynamic> investments;

  const ImpactMetricsTab({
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
          _buildCarbonImpact(context),
          SizedBox(height: 20.h),
          _buildSocialImpact(context),
          SizedBox(height: 20.h),
          _buildCommunityContributions(context),
        ],
      ),
    );
  }

  Widget _buildCarbonImpact(BuildContext context) {
    final carbonOffset =
        (portfolio['carbon_offset_kg'] as num?)?.toDouble() ?? 0.0;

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
          Row(
            children: [
              Icon(Icons.eco, color: Colors.white, size: 32.sp),
              SizedBox(width: 12.w),
              Text(
                'Carbon Impact',
                style: GoogleFonts.inter(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(
            '${carbonOffset.toStringAsFixed(2)} kg',
            style: GoogleFonts.inter(
              fontSize: 36.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Total Carbon Offset',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 20.h),
          Divider(color: Colors.white.withAlpha(77)),
          SizedBox(height: 12.h),
          _buildEquivalenceCard(
            icon: Icons.park,
            label: 'Equivalent to',
            value: '${(carbonOffset / 20).toStringAsFixed(0)} trees planted',
          ),
          SizedBox(height: 8.h),
          _buildEquivalenceCard(
            icon: Icons.directions_car,
            label: 'Equivalent to',
            value: '${(carbonOffset / 4).toStringAsFixed(0)} km not driven',
          ),
        ],
      ),
    );
  }

  Widget _buildEquivalenceCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(51),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24.sp),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSocialImpact(BuildContext context) {
    final socialScore =
        (portfolio['social_impact_score'] as num?)?.toDouble() ?? 0.0;

    // Aggregate social metrics from investments
    int totalJobsCreated = 0;
    int totalPeopleServed = 0;
    int totalCommunitiesReached = 0;

    for (var investment in investments) {
      final metrics = investment['social_impact_metrics'];
      if (metrics is Map) {
        totalJobsCreated += (metrics['jobs_created'] as num?)?.toInt() ?? 0;
        totalPeopleServed += (metrics['patients_served'] as num?)?.toInt() ?? 0;
        totalPeopleServed +=
            (metrics['students_reached'] as num?)?.toInt() ?? 0;
        totalCommunitiesReached +=
            (metrics['communities_served'] as num?)?.toInt() ?? 0;
      }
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
          Row(
            children: [
              Icon(Icons.people, color: const Color(0xFF2196F3), size: 28.sp),
              SizedBox(width: 12.w),
              Text(
                'Social Impact',
                style: GoogleFonts.inter(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: _buildImpactMetricCard(
                  context,
                  icon: Icons.work,
                  value: totalJobsCreated.toString(),
                  label: 'Jobs Created',
                  color: const Color(0xFF4CAF50),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildImpactMetricCard(
                  context,
                  icon: Icons.groups,
                  value: totalPeopleServed.toString(),
                  label: 'People Served',
                  color: const Color(0xFF2196F3),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildImpactMetricCard(
                  context,
                  icon: Icons.location_city,
                  value: totalCommunitiesReached.toString(),
                  label: 'Communities',
                  color: const Color(0xFFFF9800),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildImpactMetricCard(
                  context,
                  icon: Icons.stars,
                  value: socialScore.toStringAsFixed(1),
                  label: 'Impact Score',
                  color: const Color(0xFF9C27B0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpactMetricCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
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
              fontSize: 24.sp,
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
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityContributions(BuildContext context) {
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
            'Community Contributions',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16.h),
          ...investments.where((inv) {
            final metrics = inv['social_impact_metrics'];
            return metrics is Map && metrics.isNotEmpty;
          }).map((investment) {
            return _buildContributionCard(context, investment);
          }),
        ],
      ),
    );
  }

  Widget _buildContributionCard(
      BuildContext context, Map<String, dynamic> investment) {
    final metrics = investment['social_impact_metrics'] as Map;
    final metricsList = <String>[];

    if (metrics['jobs_created'] != null) {
      metricsList.add('${metrics['jobs_created']} jobs created');
    }
    if (metrics['homes_built'] != null) {
      metricsList.add('${metrics['homes_built']} homes built');
    }
    if (metrics['families_housed'] != null) {
      metricsList.add('${metrics['families_housed']} families housed');
    }
    if (metrics['patients_served'] != null) {
      metricsList.add('${metrics['patients_served']} patients served');
    }
    if (metrics['students_reached'] != null) {
      metricsList.add('${metrics['students_reached']} students reached');
    }
    if (metrics['communities_served'] != null) {
      metricsList.add('${metrics['communities_served']} communities served');
    }

    if (metricsList.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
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
          SizedBox(height: 8.h),
          ...metricsList.map((metric) {
            return Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16.sp,
                    color: const Color(0xFF4CAF50),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    metric,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}