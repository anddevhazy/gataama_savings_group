import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class SecurityIndicator extends StatelessWidget {
  const SecurityIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user, color: Colors.green[700], size: 24.sp),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure Connection',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.green[900],
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  'Your data is encrypted with 256-bit SSL',
                  style: TextStyle(fontSize: 11.sp, color: Colors.green[800]),
                ),
              ],
            ),
          ),
          Icon(Icons.lock, color: Colors.green[700], size: 20.sp),
        ],
      ),
    );
  }
}
