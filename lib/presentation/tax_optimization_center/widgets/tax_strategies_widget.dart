import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TaxStrategiesWidget extends StatelessWidget {
  final List<dynamic> strategies;
  final VoidCallback onRefresh;

  const TaxStrategiesWidget({
    super.key,
    required this.strategies,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (strategies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment, size: 64.sp, color: Colors.grey),
            SizedBox(height: 16.h),
            Text(
              'No tax strategies yet',
              style: GoogleFonts.inter(fontSize: 18.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              'Create your first tax optimization strategy',
              style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.grey),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Create Strategy'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: strategies.length,
      itemBuilder: (context, index) {
        return _buildStrategyCard(context, strategies[index]);
      },
    );
  }

  Widget _buildStrategyCard(
      BuildContext context, Map<String, dynamic> strategy) {
    final potentialSavings =
        (strategy['potential_savings'] as num?)?.toDouble() ?? 0.0;
    final status = strategy['status'] as String? ?? 'pending';
    final strategyType = strategy['strategy_type'] as String? ?? 'Unknown';

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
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
                  color: _getStatusColor(status).withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getStrategyIcon(strategyType),
                  color: _getStatusColor(status),
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strategy['strategy_name'] ?? 'Unnamed Strategy',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      strategyType,
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusChip(status),
            ],
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.savings,
                  color: const Color(0xFF4CAF50),
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Potential Savings',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '\$${potentialSavings.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (strategy['notes'] != null &&
              (strategy['notes'] as String).isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Notes:',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              strategy['notes'],
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                color: Colors.grey.shade600,
              ),
            ),
          ],
          if (strategy['implementation_date'] != null) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 14.sp, color: Colors.grey.shade600),
                SizedBox(width: 4.w),
                Text(
                  'Implementation: ${strategy['implementation_date']}',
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

  Widget _buildStatusChip(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF4CAF50);
      case 'pending':
        return const Color(0xFFFF9800);
      case 'completed':
        return const Color(0xFF2196F3);
      case 'cancelled':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  IconData _getStrategyIcon(String type) {
    if (type.toLowerCase().contains('harvest')) return Icons.agriculture;
    if (type.toLowerCase().contains('credit')) return Icons.credit_card;
    if (type.toLowerCase().contains('optimization')) return Icons.settings;
    if (type.toLowerCase().contains('deduction')) return Icons.remove_circle;
    return Icons.assignment;
  }
}