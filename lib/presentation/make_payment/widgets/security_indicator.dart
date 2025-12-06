import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Security indicator showing SSL and encryption status
class SecurityIndicator extends StatelessWidget {
  const SecurityIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        color: AppTheme.successLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.successLight.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: 'lock',
            size: 4.w,
            color: AppTheme.successLight,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              'Secured with 256-bit SSL encryption',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.successLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          CustomIconWidget(
            iconName: 'verified_user',
            size: 4.w,
            color: AppTheme.successLight,
          ),
        ],
      ),
    );
  }
}
