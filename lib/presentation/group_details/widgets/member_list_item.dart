import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Widget displaying individual member information with swipe actions
class MemberListItem extends StatelessWidget {
  final Map<String, dynamic> member;
  final bool isAdmin;
  final VoidCallback? onMessage;
  final VoidCallback? onViewProfile;
  final VoidCallback? onRemove;

  const MemberListItem({
    super.key,
    required this.member,
    this.isAdmin = false,
    this.onMessage,
    this.onViewProfile,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contributionStatus =
        member['contributionStatus'] as String? ?? 'pending';
    final reliabilityScore = member['reliabilityScore'] as int? ?? 0;

    return Slidable(
      key: ValueKey(member['id']),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.lightImpact();
              onMessage?.call();
            },
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            icon: Icons.message,
            label: 'Message',
          ),
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.lightImpact();
              onViewProfile?.call();
            },
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: theme.colorScheme.onSecondary,
            icon: Icons.person,
            label: 'Profile',
          ),
          if (isAdmin)
            SlidableAction(
              onPressed: (_) {
                HapticFeedback.mediumImpact();
                onRemove?.call();
              },
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
              icon: Icons.delete,
              label: 'Remove',
            ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(
            bottom: BorderSide(
              color: theme.dividerColor,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.w),
                  child: CustomImageWidget(
                    imageUrl: member['avatar'] as String? ?? '',
                    width: 12.w,
                    height: 12.w,
                    fit: BoxFit.cover,
                    semanticLabel: member['semanticLabel'] as String? ??
                        'Member profile photo',
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 3.w,
                    height: 3.w,
                    decoration: BoxDecoration(
                      color: _getStatusColor(contributionStatus, theme),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.cardColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          member['name'] as String? ?? 'Unknown',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (member['isAdmin'] == true)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.w,
                            vertical: 0.5.h,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSmall),
                          ),
                          child: Text(
                            'Admin',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _getStatusText(contributionStatus),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _getStatusColor(contributionStatus, theme),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'star',
                            color: AppTheme.warningLight,
                            size: 3.w,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            '$reliabilityScore%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppTheme.successLight;
      case 'pending':
        return AppTheme.warningLight;
      case 'overdue':
        return theme.colorScheme.error;
      default:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return 'Contribution paid';
      case 'pending':
        return 'Payment pending';
      case 'overdue':
        return 'Payment overdue';
      default:
        return 'Status unknown';
    }
  }
}
