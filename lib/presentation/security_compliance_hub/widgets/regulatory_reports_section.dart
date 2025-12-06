import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../services/security_service.dart';

class RegulatoryReportsSection extends StatelessWidget {
  final String userId;
  final List<Map<String, dynamic>> reports;
  final VoidCallback onRefresh;

  const RegulatoryReportsSection({
    super.key,
    required this.userId,
    required this.reports,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Available Reports',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            TextButton.icon(
              onPressed: () => _showGenerateReportDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Generate'),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        if (reports.isEmpty)
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 64.w,
                  color: Colors.grey.shade300,
                ),
                SizedBox(height: 16.h),
                Text(
                  'No reports generated yet',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          )
        else
          ...reports.map((report) => _buildReportCard(context, report)),
      ],
    );
  }

  Widget _buildReportCard(BuildContext context, Map<String, dynamic> report) {
    final reportType = report['report_type'] as String? ?? '';
    final generatedAt = report['generated_at'] != null
        ? DateTime.parse(report['generated_at'] as String)
        : DateTime.now();
    final periodStart = report['reporting_period_start'] != null
        ? DateTime.parse(report['reporting_period_start'] as String)
        : DateTime.now();
    final periodEnd = report['reporting_period_end'] != null
        ? DateTime.parse(report['reporting_period_end'] as String)
        : DateTime.now();

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reportType.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Period: ${periodStart.day}/${periodStart.month}/${periodStart.year} - ${periodEnd.day}/${periodEnd.month}/${periodEnd.year}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Report export feature coming soon')),
                  );
                },
                icon: const Icon(Icons.download),
                tooltip: 'Export Report',
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'Generated: ${generatedAt.day}/${generatedAt.month}/${generatedAt.year} at ${generatedAt.hour}:${generatedAt.minute.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _showGenerateReportDialog(BuildContext context) {
    final SecurityService securityService = SecurityService();
    String selectedReportType = 'compliance_summary';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedReportType,
              decoration: const InputDecoration(labelText: 'Report Type'),
              items: const [
                DropdownMenuItem(
                    value: 'compliance_summary',
                    child: Text('Compliance Summary')),
                DropdownMenuItem(
                    value: 'audit_trail', child: Text('Audit Trail')),
                DropdownMenuItem(
                    value: 'gdpr_report', child: Text('GDPR Report')),
                DropdownMenuItem(
                    value: 'transaction_history',
                    child: Text('Transaction History')),
              ],
              onChanged: (value) {
                if (value != null) selectedReportType = value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final now = DateTime.now();
                final startDate = DateTime(now.year, now.month - 1, 1);
                final endDate = DateTime(now.year, now.month, 0);

                await securityService.generateRegulatoryReport(
                  userId: userId,
                  reportType: selectedReportType,
                  periodStart: startDate,
                  periodEnd: endDate,
                  reportData: {'generated_by': 'user'},
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  onRefresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Report generated successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }
}