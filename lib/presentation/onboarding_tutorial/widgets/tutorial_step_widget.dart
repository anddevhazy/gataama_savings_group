import 'package:flutter/material.dart';
import 'package:gataama/core/app_export.dart';
import 'package:sizer/sizer.dart';


class TutorialStepWidget extends StatelessWidget {
  final String title;
  final String description;
  final String imageUrl;
  final String semanticLabel;
  final String actionLabel;

  const TutorialStepWidget({
    Key? key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.semanticLabel,
    required this.actionLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.sp),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 20.h),
          CustomImageWidget(
            imageUrl: imageUrl,
            height: 250.h,
            width: double.infinity,
            fit: BoxFit.cover,
            semanticLabel: semanticLabel,
            radius: BorderRadius.circular(16.sp),
          ),
          SizedBox(height: 32.h),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: Colors.black54,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 12.sp),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight.withAlpha(26),
              borderRadius: BorderRadius.circular(8.sp),
              border: Border.all(
                color: AppTheme.primaryLight.withAlpha(77),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.touch_app,
                  color: AppTheme.primaryLight,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  actionLabel,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}