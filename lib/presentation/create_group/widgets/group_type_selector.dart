import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class GroupTypeSelector extends StatelessWidget {
  final String selectedType;
  final Function(String) onTypeSelected;

  const GroupTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final groupTypes = [
      {
        'type': 'ROSCA',
        'title': 'Rotating Savings',
        'description':
            'Members contribute regularly and take turns receiving the pot',
        'icon': 'sync',
      },
      {
        'type': 'Investment Club',
        'title': 'Investment Club',
        'description':
            'Pool funds together for collective investment opportunities',
        'icon': 'trending_up',
      },
      {
        'type': 'Emergency Fund',
        'title': 'Emergency Fund',
        'description': 'Build a safety net for unexpected expenses',
        'icon': 'health_and_safety',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Group Type',
          style: AppTheme.lightTheme.textTheme.titleMedium,
        ),
        SizedBox(height: 2.h),
        ...groupTypes.map((type) => _buildTypeCard(context, type)),
      ],
    );
  }

  Widget _buildTypeCard(BuildContext context, Map<String, String> type) {
    final isSelected = selectedType == type['type'];
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => onTypeSelected(type['type']!),
      child: Container(
        margin: EdgeInsets.only(bottom: 2.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: type['icon']!,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.primary,
                size: 24,
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type['title']!,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    type['description']!,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isSelected)
              CustomIconWidget(
                iconName: 'check_circle',
                color: theme.colorScheme.primary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
