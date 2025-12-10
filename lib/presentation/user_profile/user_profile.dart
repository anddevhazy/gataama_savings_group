import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/group_list_item_widget.dart';
import './widgets/profile_header_widget.dart';
import './widgets/settings_list_item_widget.dart';
import './widgets/settings_section_widget.dart';
import './widgets/toggle_settings_item_widget.dart';
import '../../services/supabase_service.dart'; // make sure this import exists

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  final ImagePicker _imagePicker = ImagePicker();

  // User data (initially empty, will be populated dynamically)
  String _userName = "";
  String _memberSince = "";
  double _reliabilityScore = 0.0;
  String _profileImageUrl = "";

  // Settings states
  bool _biometricEnabled = true;
  bool _twoFactorEnabled = false;
  bool _paymentReminders = true;
  bool _meetingAlerts = true;
  bool _groupMessages = true;
  bool _systemUpdates = false;
  bool _darkModeEnabled = false;

  void _showSettingsBottomSheet() {
    // Implementation of the bottom sheet for settings
  }

  void _showPaymentMethodsBottomSheet() {
    // Implementation of the bottom sheet for payment methods
  }

  // Mock groups data
  final List<Map<String, dynamic>> _myGroups = [
    {
      "name": "Family Savings Circle",
      "memberCount": 8,
      "status": "Active",
    },
    {
      "name": "Business Investment Group",
      "memberCount": 12,
      "status": "Active",
    },
    {
      "name": "Community Development Fund",
      "memberCount": 25,
      "status": "Pending",
    },
  ];

  bool _isLoading = true;

  Future<void> _loadUserProfile() async {
    print('\n🔄 [UserProfile] _loadUserProfile started');
    print(
        '⏰ [UserProfile] Load start time: ${DateTime.now().toIso8601String()}');

    try {
      // Get the authenticated user's UUID
      final userId = SupabaseService.instance.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('No authenticated user found');
      }

      print(
          '📞 [UserProfile] Calling SupabaseService.getUserProfile($userId)...');
      final response = await SupabaseService.instance.getUserProfile(userId);

      print('✅ [UserProfile] Response received');
      print('📋 [UserProfile] Response type: ${response.runtimeType}');
      print('📊 [UserProfile] Response keys: ${response.keys.toList()}');
      print('🔍 [UserProfile] Full response: $response');

      if (response['success'] == true) {
        print('✅ [UserProfile] Success flag is true');
        final data = response['data'];
        print('📦 [UserProfile] Data object: $data');
        print('📋 [UserProfile] Data type: ${data.runtimeType}');

        if (data != null) {
          print('📋 [UserProfile] Data keys: ${data.keys.toList()}');
        } else {
          print('⚠️ [UserProfile] Data is null!');
        }

        setState(() {
          // Full Name
          final fullName = data['full_name'];
          print('👤 [UserProfile] Extracted full_name: $fullName');
          _userName = fullName ?? "Unknown User";
          print('✅ [UserProfile] Set _userName to: $_userName');

          // Member Since (format the created_at date)
          if (data['created_at'] != null) {
            print('📅 [UserProfile] created_at exists: ${data['created_at']}');
            final parsedDate = DateTime.tryParse(data['created_at']);
            if (parsedDate != null) {
              _memberSince =
                  "${parsedDate.day}/${parsedDate.month}/${parsedDate.year}";
              print('✅ [UserProfile] Parsed member since: $_memberSince');
            } else {
              _memberSince = "N/A";
              print('⚠️ [UserProfile] Failed to parse created_at date');
            }
          } else {
            _memberSince = "N/A";
            print('⚠️ [UserProfile] created_at is null');
          }

          // Avatar URL
          final avatar = data['avatar'];
          print('🖼️ [UserProfile] Avatar value: $avatar');
          _profileImageUrl = avatar ??
              "https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400&h=400&fit=crop";
          print('✅ [UserProfile] Set _profileImageUrl to: $_profileImageUrl');

          _isLoading = false;
          print('✅ [UserProfile] Set _isLoading to false');
        });

        print('🎨 [UserProfile] UI update complete');
        print(
            '📊 [UserProfile] Final state - Name: $_userName, Avatar: $_profileImageUrl, Member Since: $_memberSince');
      } else {
        print('❌ [UserProfile] Success flag is false or missing');
        print('📋 [UserProfile] Response: $response');

        if (response.containsKey('error')) {
          print('🚨 [UserProfile] Error in response: ${response['error']}');
        }

        setState(() => _isLoading = false);
        print('✅ [UserProfile] Set _isLoading to false (error case)');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Failed to load profile: ${response['error'] ?? 'Unknown error'}'),
              backgroundColor: AppTheme.errorLight,
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      print('\n❌ [UserProfile] EXCEPTION in _loadUserProfile');
      print('🚨 [UserProfile] Error type: ${e.runtimeType}');
      print('📋 [UserProfile] Error message: $e');
      print('📍 [UserProfile] Stack trace:');
      print(stackTrace.toString());

      setState(() => _isLoading = false);
      print('✅ [UserProfile] Set _isLoading to false (exception case)');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: $e'),
            backgroundColor: AppTheme.errorLight,
          ),
        );
      }
    }

    print('🏁 [UserProfile] _loadUserProfile completed\n');
  }

  @override
  void initState() {
    super.initState();
    print('🔵 [UserProfile] initState called');
    print('⏰ [UserProfile] Timestamp: ${DateTime.now().toIso8601String()}');
    print('📱 [UserProfile] Starting profile load...');
    _loadUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Profile',
        centerTitle: true,
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'settings',
              color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
              size: 6.w,
            ),
            onPressed: _showSettingsBottomSheet,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeaderWidget(
              userName: _userName,
              memberSince: _memberSince,
              reliabilityScore: _reliabilityScore,
              profileImageUrl: _profileImageUrl,
              onEditPhoto: _handleEditPhoto,
            ),
            SizedBox(height: 3.h),
            _buildAccountSection(),
            SizedBox(height: 2.h),
            _buildSecuritySection(),
            SizedBox(height: 2.h),
            _buildNotificationsSection(),
            SizedBox(height: 2.h),
            _buildGroupsSection(),
            SizedBox(height: 2.h),
            _buildSupportSection(),
            SizedBox(height: 3.h),
            _buildLogoutButton(),
            SizedBox(height: 10.h),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentRoute: '/user-profile',
        onTap: (route) {
          if (route != '/user-profile') {
            Navigator.pushReplacementNamed(context, route);
          }
        },
      ),
    );
  }

  // ---------------------------
  // Sections
  // ---------------------------

  Widget _buildAccountSection() {
    return SettingsSectionWidget(
      title: 'ACCOUNT SETTINGS',
      children: [
        SettingsListItemWidget(
          iconName: 'person',
          title: 'Edit Profile',
          subtitle: 'Update your personal information',
          onTap: () => _showComingSoonSnackBar('Edit Profile'),
        ),
        SettingsListItemWidget(
          iconName: 'payment',
          title: 'Payment Methods',
          subtitle: '2 cards added',
          onTap: _showPaymentMethodsBottomSheet,
        ),
        SettingsListItemWidget(
          iconName: 'account_balance',
          title: 'Bank Accounts',
          subtitle: '1 account linked',
          onTap: () => _showComingSoonSnackBar('Bank Accounts'),
        ),
        SettingsListItemWidget(
          iconName: 'history',
          title: 'Transaction History',
          subtitle: 'View all your transactions',
          onTap: () => _showComingSoonSnackBar('Transaction History'),
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return SettingsSectionWidget(
      title: 'SECURITY',
      children: [
        ToggleSettingsItemWidget(
          iconName: 'fingerprint',
          title: 'Biometric Authentication',
          subtitle: 'Use fingerprint or face ID',
          value: _biometricEnabled,
          onChanged: (value) {
            setState(() => _biometricEnabled = value);
            HapticFeedback.lightImpact();
          },
        ),
        SettingsListItemWidget(
          iconName: 'lock',
          title: 'Change PIN',
          subtitle: 'Update your security PIN',
          onTap: () => _showComingSoonSnackBar('Change PIN'),
        ),
        ToggleSettingsItemWidget(
          iconName: 'security',
          title: 'Two-Factor Authentication',
          subtitle: 'Add extra security layer',
          value: _twoFactorEnabled,
          onChanged: (value) {
            setState(() => _twoFactorEnabled = value);
            HapticFeedback.lightImpact();
          },
        ),
        SettingsListItemWidget(
          iconName: 'devices',
          title: 'Session Management',
          subtitle: 'Manage active sessions',
          onTap: () => _showComingSoonSnackBar('Session Management'),
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildNotificationsSection() {
    return SettingsSectionWidget(
      title: 'NOTIFICATIONS',
      children: [
        ToggleSettingsItemWidget(
          iconName: 'notifications_active',
          title: 'Payment Reminders',
          subtitle: 'Get notified about upcoming payments',
          value: _paymentReminders,
          onChanged: (value) {
            setState(() => _paymentReminders = value);
            HapticFeedback.lightImpact();
          },
        ),
        ToggleSettingsItemWidget(
          iconName: 'event',
          title: 'Meeting Alerts',
          subtitle: 'Reminders for group meetings',
          value: _meetingAlerts,
          onChanged: (value) {
            setState(() => _meetingAlerts = value);
            HapticFeedback.lightImpact();
          },
        ),
        ToggleSettingsItemWidget(
          iconName: 'chat',
          title: 'Group Messages',
          subtitle: 'Notifications from group chats',
          value: _groupMessages,
          onChanged: (value) {
            setState(() => _groupMessages = value);
            HapticFeedback.lightImpact();
          },
        ),
        ToggleSettingsItemWidget(
          iconName: 'info',
          title: 'System Updates',
          subtitle: 'App updates and announcements',
          value: _systemUpdates,
          onChanged: (value) {
            setState(() => _systemUpdates = value);
            HapticFeedback.lightImpact();
          },
          showDivider: false,
        ),
      ],
    );
  }

  Widget _buildGroupsSection() {
    return SettingsSectionWidget(
      title: 'MY GROUPS',
      children: [
        ..._myGroups.map((group) {
          final isLast = group == _myGroups.last;
          return Column(
            children: [
              GroupListItemWidget(
                groupName: group["name"] as String,
                memberCount: group["memberCount"] as int,
                status: group["status"] as String,
                onTap: () => Navigator.pushNamed(context, '/dashboard-home'),
              ),
              if (!isLast)
                Padding(
                  padding: EdgeInsets.only(left: 18.w),
                  child: Divider(
                    height: 1,
                    color: AppTheme.lightTheme.dividerColor,
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSupportSection() {
    return SettingsSectionWidget(
      title: 'SUPPORT',
      children: [
        SettingsListItemWidget(
          iconName: 'help',
          title: 'Help Center',
          subtitle: 'FAQs and guides',
          onTap: () => _showComingSoonSnackBar('Help Center'),
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: SizedBox(
        width: double.infinity,
        height: 6.h,
        child: OutlinedButton(
          onPressed: _handleLogout,
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: AppTheme.errorLight,
              width: 2,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(
                iconName: 'logout',
                color: AppTheme.errorLight,
                size: 5.w,
              ),
              SizedBox(width: 2.w),
              Text(
                'Logout',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.errorLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------
  // Image Picker
  // ---------------------------
  void _handleEditPhoto() async {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXLarge)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'camera_alt',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              title: Text('Take Photo',
                  style: AppTheme.lightTheme.textTheme.bodyLarge),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'photo_library',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              title: Text('Choose from Gallery',
                  style: AppTheme.lightTheme.textTheme.bodyLarge),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    print('\n📸 [UserProfile] _pickImage started');
    print(
        '📋 [UserProfile] Source: ${source == ImageSource.camera ? "Camera" : "Gallery"}');

    try {
      print('📞 [UserProfile] Calling imagePicker.pickImage...');
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        print('✅ [UserProfile] Image picked successfully');
        print('📁 [UserProfile] File path: ${pickedFile.path}');
        print('📏 [UserProfile] File size: ${await pickedFile.length()} bytes');

        print('✂️ [UserProfile] Starting image cropping...');
        final croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedFile.path,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop Photo',
              toolbarColor: AppTheme.lightTheme.colorScheme.primary,
              toolbarWidgetColor: AppTheme.lightTheme.colorScheme.onPrimary,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true,
            ),
            IOSUiSettings(
              title: 'Crop Photo',
              aspectRatioLockEnabled: true,
            ),
          ],
        );

        if (croppedFile != null) {
          print('✅ [UserProfile] Image cropped successfully');
          print('📁 [UserProfile] Cropped file path: ${croppedFile.path}');

          setState(() {
            _profileImageUrl = croppedFile.path;
          });

          print('✅ [UserProfile] Profile image URL updated');

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Profile photo updated successfully'),
                backgroundColor: AppTheme.successLight,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } else {
          print('⚠️ [UserProfile] Image cropping cancelled by user');
        }
      } else {
        print('⚠️ [UserProfile] No image selected');
      }
    } catch (e, stackTrace) {
      print('\n❌ [UserProfile] EXCEPTION in _pickImage');
      print('🚨 [UserProfile] Error type: ${e.runtimeType}');
      print('📋 [UserProfile] Error message: $e');
      print('📍 [UserProfile] Stack trace:');
      print(stackTrace.toString());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile photo: $e'),
            backgroundColor: AppTheme.errorLight,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    print('🏁 [UserProfile] _pickImage completed\n');
  }

  void _showComingSoonSnackBar(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleLogout() {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout', style: AppTheme.lightTheme.textTheme.titleLarge),
        content: Text('Are you sure you want to logout?',
            style: AppTheme.lightTheme.textTheme.bodyLarge),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Logged out successfully'),
                  backgroundColor: AppTheme.successLight,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.errorLight),
            child: Text('Logout',
                style: AppTheme.lightTheme.textTheme.titleSmall
                    ?.copyWith(color: AppTheme.lightTheme.colorScheme.onError)),
          ),
        ],
      ),
    );
  }
}
