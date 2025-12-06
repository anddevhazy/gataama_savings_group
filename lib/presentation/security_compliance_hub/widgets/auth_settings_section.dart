import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:sizer/sizer.dart';

import '../../../services/security_service.dart';

class AuthSettingsSection extends StatefulWidget {
  final String userId;
  final List<Map<String, dynamic>> authSettings;
  final VoidCallback onRefresh;

  const AuthSettingsSection({
    Key? key,
    required this.userId,
    required this.authSettings,
    required this.onRefresh,
  }) : super(key: key);

  @override
  State<AuthSettingsSection> createState() => _AuthSettingsSectionState();
}

class _AuthSettingsSectionState extends State<AuthSettingsSection> {
  final SecurityService _securityService = SecurityService();
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isProcessing = false;

  Future<void> _toggleAuthMethod(String method, bool currentValue) async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      if (!currentValue) {
        // Enable auth method
        if (method.startsWith('biometric')) {
          final canCheck = await _localAuth.canCheckBiometrics;
          if (!canCheck) {
            throw Exception('Biometric authentication not available');
          }

          final authenticated = await _localAuth.authenticate(
            localizedReason: 'Authenticate to enable biometric security',
            options: const AuthenticationOptions(
              stickyAuth: true,
              biometricOnly: true,
            ),
          );

          if (!authenticated) {
            throw Exception('Biometric authentication failed');
          }
        }

        await _securityService.enableAuthMethod(
          userId: widget.userId,
          authMethod: method,
        );
      } else {
        // Disable auth method
        await _securityService.disableAuthMethod(widget.userId, method);
      }

      widget.onRefresh();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              currentValue
                  ? 'Authentication method disabled'
                  : 'Authentication method enabled',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  bool _isMethodEnabled(String method) {
    return widget.authSettings.any(
      (setting) =>
          setting['auth_method'] == method && setting['is_enabled'] == true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Biometric Authentication',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 12.h),
        _buildAuthMethodTile(
          title: 'Face ID / Face Recognition',
          subtitle: 'Use facial recognition for secure login',
          icon: Icons.face,
          method: 'biometric_face',
        ),
        _buildAuthMethodTile(
          title: 'Fingerprint / Touch ID',
          subtitle: 'Use fingerprint scanner for authentication',
          icon: Icons.fingerprint,
          method: 'biometric_fingerprint',
        ),
        if (!kIsWeb)
          _buildAuthMethodTile(
            title: 'Voice Recognition',
            subtitle: 'Use voice biometrics for verification',
            icon: Icons.mic,
            method: 'biometric_voice',
          ),
        SizedBox(height: 16.h),
        Text(
          'Multi-Factor Authentication',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 12.h),
        _buildAuthMethodTile(
          title: 'SMS Verification',
          subtitle: 'Receive verification codes via text message',
          icon: Icons.sms,
          method: 'mfa_sms',
        ),
        _buildAuthMethodTile(
          title: 'Authenticator App',
          subtitle: 'Use apps like Google Authenticator',
          icon: Icons.phonelink_lock,
          method: 'mfa_authenticator',
        ),
        _buildAuthMethodTile(
          title: 'Email Verification',
          subtitle: 'Receive verification codes via email',
          icon: Icons.email,
          method: 'mfa_email',
        ),
        _buildAuthMethodTile(
          title: 'Hardware Security Key',
          subtitle: 'Use physical security keys like YubiKey',
          icon: Icons.vpn_key,
          method: 'mfa_hardware_key',
        ),
      ],
    );
  }

  Widget _buildAuthMethodTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required String method,
  }) {
    final isEnabled = _isMethodEnabled(method);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(
          color:
              isEnabled ? Theme.of(context).primaryColor : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: isEnabled
                ? Theme.of(context).primaryColor.withAlpha(26)
                : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8.w),
          ),
          child: Icon(
            icon,
            color: isEnabled ? Theme.of(context).primaryColor : Colors.grey,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey.shade600,
          ),
        ),
        trailing: Switch(
          value: isEnabled,
          onChanged: _isProcessing
              ? null
              : (value) => _toggleAuthMethod(method, isEnabled),
        ),
      ),
    );
  }
}