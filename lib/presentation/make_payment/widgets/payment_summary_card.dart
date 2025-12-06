import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Payment summary card showing breakdown
class PaymentSummaryCard extends StatelessWidget {
  final double amount;
  final double fees;
  final String currency;
  final String recipientName;
  final String processingTime;

  const PaymentSummaryCard({
    super.key,
    required this.amount,
    required this.fees,
    required this.currency,
    required this.recipientName,
    required this.processingTime,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = amount + fees;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Summary',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          _buildSummaryRow(
            context,
            'Amount',
            '$currency ${amount.toStringAsFixed(2)}',
          ),
          SizedBox(height: 1.5.h),
          _buildSummaryRow(
            context,
            'Processing Fee',
            '$currency ${fees.toStringAsFixed(2)}',
          ),
          SizedBox(height: 1.5.h),
          Divider(color: theme.dividerColor),
          SizedBox(height: 1.5.h),
          _buildSummaryRow(
            context,
            'Total',
            '$currency ${total.toStringAsFixed(2)}',
            isTotal: true,
          ),
          SizedBox(height: 2.h),
          _buildInfoRow(
            context,
            'Recipient',
            recipientName,
          ),
          SizedBox(height: 1.h),
          _buildInfoRow(
            context,
            'Processing Time',
            processingTime,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
  }) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
            fontSize: isTotal ? 14.sp : 12.sp,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            fontSize: isTotal ? 14.sp : 12.sp,
            color: isTotal ? theme.colorScheme.primary : null,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 30.w,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
