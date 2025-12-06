import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';


class ComplianceStatusSection extends StatelessWidget {
  final String userId;
  final List<Map<String, dynamic>> complianceData;
  final VoidCallback onRefresh;

  const ComplianceStatusSection({
    Key? key,
    required this.userId,
    required this.complianceData,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (complianceData.isEmpty)
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.policy,
                  size: 64.w,
                  color: Colors.grey.shade300,
                ),
                SizedBox(height: 16.h),
                Text(
                  'No compliance data available',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          )
        else
          ...complianceData.map((compliance) => _buildComplianceCard(
                context,
                compliance,
              )),
      ],
    );
  }

  Widget _buildComplianceCard(
      BuildContext context, Map<String, dynamic> compliance) {
    final standard = compliance['standard'] as String? ?? '';
    final score = compliance['compliance_score'] as int? ?? 0;
    final isCompliant = compliance['is_compliant'] as bool? ?? false;
    final lastAudit = compliance['last_audit_date'] != null
        ? DateTime.parse(compliance['last_audit_date'] as String)
        : null;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isCompliant ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(
          color: isCompliant ? Colors.green.shade200 : Colors.orange.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCompliant ? Icons.check_circle : Icons.warning,
                color: isCompliant ? Colors.green : Colors.orange,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  standard.replaceAll('_', ' '),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: _getScoreColor(score).withAlpha(26),
                  borderRadius: BorderRadius.circular(20.w),
                ),
                child: Text(
                  '$score / 100',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: _getScoreColor(score),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          LinearProgressIndicator(
            value: score / 100,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation(_getScoreColor(score)),
          ),
          if (lastAudit != null) ...[
            SizedBox(height: 8.h),
            Text(
              'Last audit: ${lastAudit.day}/${lastAudit.month}/${lastAudit.year}',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}