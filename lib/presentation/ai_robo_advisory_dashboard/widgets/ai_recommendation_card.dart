import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class AiRecommendationCard extends StatelessWidget {
  final Map<String, dynamic> recommendation;
  final VoidCallback onExecute;

  const AiRecommendationCard({
    super.key,
    required this.recommendation,
    required this.onExecute,
  });

  Color _getConfidenceColor(String confidence) {
    switch (confidence) {
      case 'high':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    if (type.toLowerCase().contains('rebalancing')) return Icons.balance;
    if (type.toLowerCase().contains('investment')) return Icons.trending_up;
    if (type.toLowerCase().contains('risk')) return Icons.security;
    return Icons.lightbulb;
  }

  @override
  Widget build(BuildContext context) {
    final type = recommendation['recommendation_type'] ?? 'Recommendation';
    final text = recommendation['recommendation_text'] ?? '';
    final confidence = recommendation['confidence_level'] ?? 'medium';
    final expectedReturn = recommendation['expected_return_percentage'] ?? 0.0;
    final riskScore = recommendation['risk_score'] ?? 5;
    final isExecuted = recommendation['is_executed'] ?? false;
    final portfolioName =
        recommendation['esg_portfolios']?['portfolio_name'] ?? 'Portfolio';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getConfidenceColor(confidence).withAlpha(77),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: _getConfidenceColor(confidence).withAlpha(26),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(confidence).withAlpha(51),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getTypeIcon(type),
                    color: _getConfidenceColor(confidence),
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        portfolioName,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(confidence),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    confidence.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 2.h),

                // Metrics
                Row(
                  children: [
                    Expanded(
                      child: _buildMetric(
                        'Expected Return',
                        '+$expectedReturn%',
                        Icons.show_chart,
                        Colors.green,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: _buildMetric(
                        'Risk Score',
                        '$riskScore/10',
                        Icons.security,
                        riskScore <= 3
                            ? Colors.green
                            : riskScore <= 6
                                ? Colors.orange
                                : Colors.red,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                // Action button
                if (!isExecuted)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onExecute,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 2.w),
                          Text(
                            'Execute Recommendation',
                            style:
                                TextStyle(color: Colors.white, fontSize: 13.sp),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[700]),
                        SizedBox(width: 2.w),
                        Text(
                          'Executed',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(height: 0.5.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
