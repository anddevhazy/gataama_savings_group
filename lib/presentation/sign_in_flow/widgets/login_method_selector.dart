import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../sign_in_flow.dart';

class LoginMethodSelector extends StatelessWidget {
  final LoginMethod selectedMethod;
  final Function(LoginMethod) onMethodChanged;

  const LoginMethodSelector({
    Key? key,
    required this.selectedMethod,
    required this.onMethodChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMethodButton(
              context,
              'Email',
              Icons.email_outlined,
              LoginMethod.email,
            ),
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: _buildMethodButton(
              context,
              'Phone',
              Icons.phone_outlined,
              LoginMethod.phone,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodButton(
    BuildContext context,
    String label,
    IconData icon,
    LoginMethod method,
  ) {
    final isSelected = selectedMethod == method;
    return GestureDetector(
      onTap: () => onMethodChanged(method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 1.5.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(13),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                  : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color:
                  isSelected
                      ? AppTheme.lightTheme.primaryColor
                      : Colors.grey[600],
              size: 20.sp,
            ),
            SizedBox(width: 2.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color:
                    isSelected
                        ? AppTheme.lightTheme.primaryColor
                        : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
