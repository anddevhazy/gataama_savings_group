import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../services/tax_optimization_service.dart';

class TaxHarvestingWidget extends StatelessWidget {
  final List<dynamic> opportunities;
  final VoidCallback onRefresh;

  const TaxHarvestingWidget({
    super.key,
    required this.opportunities,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (opportunities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64.sp, color: Colors.green),
            SizedBox(height: 16.h),
            Text(
              'No harvesting opportunities',
              style: GoogleFonts.inter(fontSize: 18.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              'Your portfolio is well optimized',
              style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: opportunities.length,
      itemBuilder: (context, index) {
        return _buildHarvestingCard(context, opportunities[index]);
      },
    );
  }

  Widget _buildHarvestingCard(
      BuildContext context, Map<String, dynamic> opportunity) {
    final currentLoss =
        (opportunity['current_loss'] as num?)?.toDouble() ?? 0.0;
    final taxBenefit =
        (opportunity['potential_tax_benefit'] as num?)?.toDouble() ?? 0.0;
    final replacements = opportunity['replacement_suggestions'] as List? ?? [];
    final executed = opportunity['executed'] as bool? ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: executed ? Colors.green.shade300 : Colors.orange.shade300,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: executed
                      ? const Color(0xFF4CAF50).withAlpha(26)
                      : const Color(0xFFFF9800).withAlpha(26),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Icon(
                  executed ? Icons.check_circle : Icons.lightbulb,
                  color: executed
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFFFF9800),
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opportunity['investment_name'] ?? 'Unknown Investment',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      executed ? 'Executed' : 'Opportunity Available',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: executed
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFFF9800),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _buildMetricBox(
                  context,
                  label: 'Current Loss',
                  value: '\$${currentLoss.toStringAsFixed(2)}',
                  color: const Color(0xFFF44336),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildMetricBox(
                  context,
                  label: 'Tax Benefit',
                  value: '\$${taxBenefit.toStringAsFixed(2)}',
                  color: const Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
          if (replacements.isNotEmpty && !executed) ...[
            SizedBox(height: 16.h),
            Text(
              'Replacement Suggestions:',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            ...replacements.map((replacement) {
              return Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_forward,
                      size: 14.sp,
                      color: const Color(0xFF2196F3),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      replacement,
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
          if (!executed) ...[
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await TaxOptimizationService()
                        .executeTaxHarvesting(opportunity['id']);
                    onRefresh();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tax harvesting executed successfully'),
                          backgroundColor: Color(0xFF4CAF50),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to execute: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: Text(
                  'Execute Tax Harvesting',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          if (executed && opportunity['execution_date'] != null) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 14.sp, color: Colors.grey.shade600),
                SizedBox(width: 4.w),
                Text(
                  'Executed on: ${opportunity['execution_date']}',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricBox(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11.sp,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
