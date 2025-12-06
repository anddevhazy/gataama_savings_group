import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gataama/models/group_message.dart';
import 'package:gataama/services/supabase_service.dart';
import 'package:sizer/sizer.dart';


class MessageBubbleWidget extends StatelessWidget {
  final GroupMessage message;

  const MessageBubbleWidget({super.key, required this.message});

  bool get _isOwnMessage {
    return message.senderId ==
        SupabaseService.instance.client.auth.currentUser?.id;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment:
            _isOwnMessage ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!_isOwnMessage) ...[_buildAvatar(theme), SizedBox(width: 2.w)],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  _isOwnMessage
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
              children: [
                if (!_isOwnMessage && message.senderName != null)
                  Padding(
                    padding: EdgeInsets.only(left: 3.w, bottom: 0.5.h),
                    child: Text(
                      message.senderName!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 4.w,
                    vertical: 1.5.h,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _isOwnMessage
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(_isOwnMessage ? 18 : 4),
                      bottomRight: Radius.circular(_isOwnMessage ? 4 : 18),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.messageType == 'system')
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16.sp,
                              color:
                                  _isOwnMessage
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.primary,
                            ),
                            SizedBox(width: 2.w),
                            Flexible(
                              child: Text(
                                message.content ?? '',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color:
                                      _isOwnMessage
                                          ? theme.colorScheme.onPrimary
                                          : theme.colorScheme.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          message.content ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color:
                                _isOwnMessage
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      SizedBox(height: 0.5.h),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatTime(message.createdAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  _isOwnMessage
                                      ? theme.colorScheme.onPrimary.withAlpha(
                                        179,
                                      )
                                      : theme.colorScheme.onSurfaceVariant
                                          .withAlpha(179),
                              fontSize: 10.sp,
                            ),
                          ),
                          if (message.isEdited) ...[
                            SizedBox(width: 2.w),
                            Text(
                              'Edited',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color:
                                    _isOwnMessage
                                        ? theme.colorScheme.onPrimary.withAlpha(
                                          179,
                                        )
                                        : theme.colorScheme.onSurfaceVariant
                                            .withAlpha(179),
                                fontSize: 9.sp,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isOwnMessage) SizedBox(width: 2.w),
        ],
      ),
    );
  }

  Widget _buildAvatar(ThemeData theme) {
    return Container(
      width: 8.w,
      height: 8.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.primaryContainer,
      ),
      child:
          message.senderAvatar != null
              ? ClipOval(
                child: CachedNetworkImage(
                  imageUrl: message.senderAvatar!,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => Icon(
                        Icons.person,
                        color: theme.colorScheme.onPrimaryContainer,
                        size: 16.sp,
                      ),
                  errorWidget:
                      (context, url, error) => Icon(
                        Icons.person,
                        color: theme.colorScheme.onPrimaryContainer,
                        size: 16.sp,
                      ),
                ),
              )
              : Icon(
                Icons.person,
                color: theme.colorScheme.onPrimaryContainer,
                size: 16.sp,
              ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
