import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AdvancedSettings extends StatelessWidget {
  final bool isExpanded;
  final TextEditingController latePenaltyController;
  final TextEditingController interestRateController;
  final String withdrawalRule;
  final Function() onToggleExpanded;
  final Function(String) onWithdrawalRuleChanged;

  const AdvancedSettings({
    super.key,
    required this.isExpanded,
    required this.latePenaltyController,
    required this.interestRateController,
    required this.withdrawalRule,
    required this.onToggleExpanded,
    required this.onWithdrawalRuleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggleExpanded,
          child: Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'settings',
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Advanced Settings',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
                CustomIconWidget(
                  iconName: isExpanded ? 'expand_less' : 'expand_more',
                  color: theme.textTheme.bodyMedium?.color,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          SizedBox(height: 2.h),
          _buildExpandedContent(context),
        ],
      ],
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    final theme = Theme.of(context);
    final withdrawalRules = [
      'Anytime with notice',
      'After 6 months',
      'After 1 year',
      'Not allowed'
    ];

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
          TextField(
            controller: latePenaltyController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText: 'Late Payment Penalty (%)',
              hintText: 'e.g., 5',
              helperText: 'Percentage charged for late contributions',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'warning',
                  color: theme.colorScheme.error,
                  size: 20,
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          TextField(
            controller: interestRateController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText: 'Interest Rate (%)',
              hintText: 'e.g., 2',
              helperText: 'Annual interest on group savings',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'percent',
                  color: theme.colorScheme.secondary,
                  size: 20,
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Withdrawal Rules',
            style: theme.textTheme.bodyMedium,
          ),
          SizedBox(height: 1.h),
          ...withdrawalRules.map((rule) {
            final isSelected = withdrawalRule == rule;
            return RadioListTile<String>(
              value: rule,
              groupValue: withdrawalRule,
              onChanged: (value) {
                if (value != null) onWithdrawalRuleChanged(value);
              },
              title: Text(
                rule,
                style: theme.textTheme.bodyMedium,
              ),
              activeColor: theme.colorScheme.primary,
              contentPadding: EdgeInsets.zero,
              dense: true,
            );
          }),
        ],
      ),
    );
  }
}
