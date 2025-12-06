import 'package:flutter/material.dart';
import 'package:gataama/models/transaction.dart';
import 'package:sizer/sizer.dart';


class TransactionListItem extends StatelessWidget {
  final Transaction transaction;

  const TransactionListItem({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.transactionType == 'contribution';
    final color = isCredit ? Colors.green : Colors.red;
    final themeData = Theme.of(context);

    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        leading: Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getTransactionIcon(),
            color: color,
            size: 24.sp,
          ),
        ),
        title: Text(
          _getTransactionTitle(),
          style: themeData.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 0.5.h),
            Text(
              _formatDate(transaction.transactionDate),
              style: themeData.textTheme.bodySmall?.copyWith(
                color: themeData.colorScheme.outline,
              ),
            ),
            if (transaction.referenceNumber != null) ...[
              SizedBox(height: 0.5.h),
              Text(
                'Ref: ${transaction.referenceNumber}',
                style: themeData.textTheme.bodySmall?.copyWith(
                  color: themeData.colorScheme.outline,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isCredit ? '+' : '-'} KSh ${_formatAmount(transaction.amount)}',
              style: themeData.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 0.5.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color: _getStatusColor().withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                transaction.status.toUpperCase(),
                style: themeData.textTheme.bodySmall?.copyWith(
                  color: _getStatusColor(),
                  fontWeight: FontWeight.w600,
                  fontSize: 9.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTransactionIcon() {
    switch (transaction.transactionType) {
      case 'contribution':
        return Icons.arrow_upward;
      case 'payout':
        return Icons.arrow_downward;
      case 'penalty':
        return Icons.warning_outlined;
      case 'interest':
        return Icons.percent;
      default:
        return Icons.swap_horiz;
    }
  }

  String _getTransactionTitle() {
    switch (transaction.transactionType) {
      case 'contribution':
        return 'Contribution';
      case 'payout':
        return 'Payout';
      case 'penalty':
        return 'Penalty';
      case 'interest':
        return 'Interest';
      default:
        return 'Transaction';
    }
  }

  Color _getStatusColor() {
    switch (transaction.status) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}