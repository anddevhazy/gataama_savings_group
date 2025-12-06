import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class GroupPreviewModal extends StatelessWidget {
  final String groupName;
  final String description;
  final String groupType;
  final String amount;
  final String currency;
  final String frequency;
  final int memberLimit;
  final String meetingDay;
  final String meetingTime;
  final String latePenalty;
  final String interestRate;
  final String withdrawalRule;
  final VoidCallback onConfirm;

  const GroupPreviewModal({
    super.key,
    required this.groupName,
    required this.description,
    required this.groupType,
    required this.amount,
    required this.currency,
    required this.frequency,
    required this.memberLimit,
    required this.meetingDay,
    required this.meetingTime,
    required this.latePenalty,
    required this.interestRate,
    required this.withdrawalRule,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Group Preview',
                style: theme.textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: CustomIconWidget(
                  iconName: 'close',
                  color: theme.textTheme.bodyMedium?.color,
                  size: 24,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPreviewSection(
                    context,
                    'Basic Information',
                    [
                      {'label': 'Group Name', 'value': groupName},
                      {'label': 'Description', 'value': description},
                      {'label': 'Type', 'value': groupType},
                    ],
                  ),
                  SizedBox(height: 2.h),
                  _buildPreviewSection(
                    context,
                    'Contribution Details',
                    [
                      {'label': 'Amount', 'value': '$currency $amount'},
                      {'label': 'Frequency', 'value': frequency},
                      {
                        'label': 'Member Limit',
                        'value': '$memberLimit members'
                      },
                    ],
                  ),
                  SizedBox(height: 2.h),
                  _buildPreviewSection(
                    context,
                    'Meeting Schedule',
                    [
                      {'label': 'Day', 'value': meetingDay},
                      {'label': 'Time', 'value': meetingTime},
                    ],
                  ),
                  if (latePenalty.isNotEmpty ||
                      interestRate.isNotEmpty ||
                      withdrawalRule.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    _buildPreviewSection(
                      context,
                      'Advanced Settings',
                      [
                        if (latePenalty.isNotEmpty)
                          {'label': 'Late Penalty', 'value': '$latePenalty%'},
                        if (interestRate.isNotEmpty)
                          {'label': 'Interest Rate', 'value': '$interestRate%'},
                        if (withdrawalRule.isNotEmpty)
                          {'label': 'Withdrawal Rule', 'value': withdrawalRule},
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 2.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onConfirm,
              child: Text('Create Group'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSection(
    BuildContext context,
    String title,
    List<Map<String, String>> items,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 1.h),
          ...items.map((item) => Padding(
                padding: EdgeInsets.only(bottom: 1.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 30.w,
                      child: Text(
                        item['label']!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item['value']!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
