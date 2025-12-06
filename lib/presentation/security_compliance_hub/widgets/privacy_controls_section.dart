import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../services/security_service.dart';

class PrivacyControlsSection extends StatefulWidget {
  final String userId;
  final VoidCallback onRefresh;

  const PrivacyControlsSection({
    Key? key,
    required this.userId,
    required this.onRefresh,
  }) : super(key: key);

  @override
  State<PrivacyControlsSection> createState() => _PrivacyControlsSectionState();
}

class _PrivacyControlsSectionState extends State<PrivacyControlsSection> {
  final SecurityService _securityService = SecurityService();
  List<Map<String, dynamic>> _consents = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadConsents();
  }

  Future<void> _loadConsents() async {
    try {
      setState(() => _isLoading = true);
      final consents = await _securityService.getGDPRConsents(widget.userId);
      setState(() {
        _consents = consents;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleConsent(String consentType, bool currentValue) async {
    try {
      if (currentValue) {
        await _securityService.revokeConsent(widget.userId, consentType);
      } else {
        await _securityService.grantConsent(
          userId: widget.userId,
          consentType: consentType,
        );
      }

      await _loadConsents();
      widget.onRefresh();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              currentValue ? 'Consent revoked' : 'Consent granted',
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
    }
  }

  bool _isConsentGranted(String consentType) {
    return _consents.any(
      (consent) =>
          consent['consent_type'] == consentType &&
          consent['is_granted'] == true,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data Sharing & Privacy',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 12.h),
        _buildConsentTile(
          title: 'Data Processing',
          subtitle: 'Allow processing of personal data for service provision',
          consentType: 'data_processing',
        ),
        _buildConsentTile(
          title: 'Marketing Communications',
          subtitle: 'Receive promotional emails and notifications',
          consentType: 'marketing',
        ),
        _buildConsentTile(
          title: 'Analytics & Performance',
          subtitle: 'Share usage data for app improvement',
          consentType: 'analytics',
        ),
        _buildConsentTile(
          title: 'Third-Party Sharing',
          subtitle: 'Allow sharing data with trusted partners',
          consentType: 'third_party_sharing',
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.delete_forever, color: Colors.red.shade700),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delete Account',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade700,
                      ),
                    ),
                    Text(
                      'Permanently delete all your data',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.red.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Account'),
                      content: const Text(
                        'This action cannot be undone. All your data will be permanently deleted.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Account deletion feature coming soon'),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
                child: Text(
                  'Request',
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConsentTile({
    required String title,
    required String subtitle,
    required String consentType,
  }) {
    final isGranted = _isConsentGranted(consentType);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: SwitchListTile(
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
        value: isGranted,
        onChanged: (value) => _toggleConsent(consentType, isGranted),
      ),
    );
  }
}