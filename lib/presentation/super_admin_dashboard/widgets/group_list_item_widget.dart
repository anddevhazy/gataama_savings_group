import 'package:flutter/material.dart';
import 'package:gataama/core/app_export.dart';
import 'package:sizer/sizer.dart';


class GroupListItemWidget extends StatelessWidget {
  final Map<String, dynamic> group;
  final VoidCallback onSuspend;

  const GroupListItemWidget({
    Key? key,
    required this.group,
    required this.onSuspend,
  }) : super(key: key);

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'paused':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminData = group['user_profiles'] as Map<String, dynamic>?;
    final adminName = adminData?['full_name'] ?? 'Unknown Admin';
    final memberCount = group['member_count'] ?? 0;
    final status = group['status'] ?? 'unknown';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  group['name'] ?? 'Unnamed Group',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withAlpha(26),
                  borderRadius: BorderRadius.circular(12.sp),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(status),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            group['description'] ?? 'No description',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              color: Colors.black54,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.person, size: 16.sp, color: Colors.black54),
              SizedBox(width: 4.w),
              Text(
                'Admin: $adminName',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: Colors.black54,
                ),
              ),
              SizedBox(width: 16.w),
              Icon(Icons.group, size: 16.sp, color: Colors.black54),
              SizedBox(width: 4.w),
              Text(
                '$memberCount members',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.visibility, size: 16),
                label: const Text('View Details'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryLight,
                ),
              ),
              TextButton.icon(
                onPressed: onSuspend,
                icon: const Icon(Icons.block, size: 16),
                label: const Text('Suspend'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}