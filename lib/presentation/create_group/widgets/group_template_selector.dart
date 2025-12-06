import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class GroupTemplateSelector extends StatelessWidget {
  final Function(Map<String, dynamic>) onTemplateSelected;

  const GroupTemplateSelector({
    super.key,
    required this.onTemplateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final templates = [
      {
        'name': 'Monthly Savings Circle',
        'type': 'ROSCA',
        'amount': '100',
        'currency': 'USD',
        'frequency': 'Monthly',
        'members': 10,
        'description': 'Standard monthly contribution group',
        'icon': 'groups',
      },
      {
        'name': 'Weekly Investment Club',
        'type': 'Investment Club',
        'amount': '50',
        'currency': 'USD',
        'frequency': 'Weekly',
        'members': 15,
        'description': 'Active weekly investment pooling',
        'icon': 'trending_up',
      },
      {
        'name': 'Emergency Fund Group',
        'type': 'Emergency Fund',
        'amount': '25',
        'currency': 'USD',
        'frequency': 'Bi-weekly',
        'members': 8,
        'description': 'Build emergency savings together',
        'icon': 'health_and_safety',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Start with a Template',
          style: theme.textTheme.titleMedium,
        ),
        SizedBox(height: 1.h),
        Text(
          'Choose a pre-configured template or create from scratch',
          style: theme.textTheme.bodySmall,
        ),
        SizedBox(height: 2.h),
        ...templates.map((template) => _buildTemplateCard(context, template)),
        SizedBox(height: 1.h),
        TextButton.icon(
          onPressed: () => onTemplateSelected({}),
          icon: CustomIconWidget(
            iconName: 'add_circle_outline',
            color: theme.colorScheme.primary,
            size: 20,
          ),
          label: Text('Create from scratch'),
        ),
      ],
    );
  }

  Widget _buildTemplateCard(
      BuildContext context, Map<String, dynamic> template) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => onTemplateSelected(template),
      child: Container(
        margin: EdgeInsets.only(bottom: 2.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: template['icon'] as String,
                color: theme.colorScheme.primary,
                size: 24,
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template['name'] as String,
                    style: theme.textTheme.titleSmall,
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    template['description'] as String,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    '${template['currency']} ${template['amount']} • ${template['frequency']} • ${template['members']} members',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'arrow_forward_ios',
              color: theme.textTheme.bodySmall?.color,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
