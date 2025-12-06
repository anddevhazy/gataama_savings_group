import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final String countryCode;
  final Function(String) onCountryCodeChanged;

  const PhoneInputField({
    Key? key,
    required this.controller,
    required this.countryCode,
    required this.onCountryCodeChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country Code Selector
        Container(
          height: 6.h,
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButton<String>(
            value: countryCode,
            underline: const SizedBox(),
            icon: Icon(
              Icons.arrow_drop_down,
              color: AppTheme.lightTheme.primaryColor,
            ),
            items: [
              _buildCountryCodeItem('+1', '🇺🇸 US'),
              _buildCountryCodeItem('+44', '🇬🇧 UK'),
              _buildCountryCodeItem('+91', '🇮🇳 IN'),
              _buildCountryCodeItem('+86', '🇨🇳 CN'),
              _buildCountryCodeItem('+81', '🇯🇵 JP'),
              _buildCountryCodeItem('+49', '🇩🇪 DE'),
              _buildCountryCodeItem('+33', '🇫🇷 FR'),
              _buildCountryCodeItem('+254', '🇰🇪 KE'),
              _buildCountryCodeItem('+234', '🇳🇬 NG'),
              _buildCountryCodeItem('+27', '🇿🇦 ZA'),
            ],
            onChanged: (value) {
              if (value != null) {
                onCountryCodeChanged(value);
              }
            },
          ),
        ),
        SizedBox(width: 2.w),
        // Phone Number Field
        Expanded(
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              labelText: 'Phone Number',
              hintText: 'Enter phone number',
              prefixIcon: Icon(
                Icons.phone_outlined,
                color: AppTheme.lightTheme.primaryColor,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.lightTheme.primaryColor,
                  width: 2,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter phone number';
              }
              if (value.length < 10) {
                return 'Phone number must be 10 digits';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  DropdownMenuItem<String> _buildCountryCodeItem(String code, String label) {
    return DropdownMenuItem(
      value: code,
      child: Text('$label $code', style: TextStyle(fontSize: 13.sp)),
    );
  }
}
