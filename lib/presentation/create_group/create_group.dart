import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/groups_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/advanced_settings.dart';
import './widgets/contribution_settings.dart';
import './widgets/group_preview_modal.dart';
import './widgets/group_template_selector.dart';
import './widgets/group_type_selector.dart';
import './widgets/meeting_preferences.dart';

class CreateGroup extends StatefulWidget {
  const CreateGroup({super.key});

  @override
  State<CreateGroup> createState() => _CreateGroupState();
}

class _CreateGroupState extends State<CreateGroup> {
  final _formKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _latePenaltyController = TextEditingController();
  final _interestRateController = TextEditingController();

  int _currentStep = 0;
  String _selectedGroupType = 'ROSCA';
  String _selectedCurrency = 'UGX';
  String _selectedFrequency = 'Monthly';
  int _memberLimit = 10;
  String _selectedDay = 'Monday';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  bool _advancedSettingsExpanded = false;
  String _withdrawalRule = 'Anytime with notice';
  bool _showTemplateSelector = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _groupNameController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    _latePenaltyController.dispose();
    _interestRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Create Group',
        variant: CustomAppBarVariant.withBackButton,
        onBackPressed: () => _handleBackPress(context),
      ),
      body: _showTemplateSelector
          ? _buildTemplateView()
          : _buildWizardView(theme),
      bottomNavigationBar: _showTemplateSelector
          ? null
          : CustomBottomBar(
              currentRoute: '/create-group',
              onTap: (route) => Navigator.pushReplacementNamed(context, route),
            ),
    );
  }

  Widget _buildTemplateView() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: GroupTemplateSelector(
          onTemplateSelected: (template) {
            if (template.isEmpty) {
              setState(() => _showTemplateSelector = false);
            } else {
              _applyTemplate(template);
            }
          },
        ),
      ),
    );
  }

  Widget _buildWizardView(ThemeData theme) {
    return SafeArea(
      child: Column(
        children: [
          _buildProgressIndicator(theme),
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStepContent(),
                    SizedBox(height: 3.h),
                    _buildNavigationButtons(theme),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.08),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step ${_currentStep + 1} of 4',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(_getStepTitle(), style: theme.textTheme.bodySmall),
            ],
          ),
          SizedBox(height: 1.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / 4,
              minHeight: 6,
              backgroundColor: theme.dividerColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Basic Details';
      case 1:
        return 'Contribution Settings';
      case 2:
        return 'Meeting Schedule';
      case 3:
        return 'Advanced Options';
      default:
        return '';
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildBasicDetailsStep();
      case 1:
        return _buildContributionStep();
      case 2:
        return _buildMeetingStep();
      case 3:
        return _buildAdvancedStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBasicDetailsStep() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Basic Information', style: theme.textTheme.titleLarge),
        SizedBox(height: 1.h),
        Text(
          'Set up the foundation of your savings group',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        SizedBox(height: 3.h),
        TextFormField(
          controller: _groupNameController,
          maxLength: 50,
          decoration: InputDecoration(
            labelText: 'Group Name',
            hintText: 'e.g., Community Savings Circle',
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: CustomIconWidget(
                iconName: 'groups',
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a group name';
            }
            if (value.trim().length < 3) {
              return 'Group name must be at least 3 characters';
            }
            return null;
          },
        ),
        SizedBox(height: 2.h),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: 'Description',
            hintText: 'Describe the purpose and goals of your group',
            alignLabelWithHint: true,
            prefixIcon: Padding(
              padding: EdgeInsets.only(top: 3.w, left: 3.w, right: 3.w),
              child: CustomIconWidget(
                iconName: 'description',
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a description';
            }
            return null;
          },
        ),
        SizedBox(height: 3.h),
        GroupTypeSelector(
          selectedType: _selectedGroupType,
          onTypeSelected: (type) {
            setState(() => _selectedGroupType = type);
          },
        ),
      ],
    );
  }

  Widget _buildContributionStep() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Contribution Details', style: theme.textTheme.titleLarge),
        SizedBox(height: 1.h),
        Text(
          'Define how members will contribute to the group',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        SizedBox(height: 3.h),
        ContributionSettings(
          amountController: _amountController,
          selectedCurrency: _selectedCurrency,
          selectedFrequency: _selectedFrequency,
          memberLimit: _memberLimit,
          onCurrencyChanged: (currency) {
            setState(() => _selectedCurrency = currency);
          },
          onFrequencyChanged: (frequency) {
            setState(() => _selectedFrequency = frequency);
          },
          onMemberLimitChanged: (limit) {
            setState(() => _memberLimit = limit);
          },
          onAmountChanged: (amount) {
            _amountController.text = amount;
          },
        ),
      ],
    );
  }

  Widget _buildMeetingStep() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Meeting Schedule', style: theme.textTheme.titleLarge),
        SizedBox(height: 1.h),
        Text(
          'Set when your group will meet regularly',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        SizedBox(height: 3.h),
        MeetingPreferences(
          selectedDay: _selectedDay,
          selectedTime: _selectedTime,
          onDayChanged: (day) {
            setState(() => _selectedDay = day);
          },
          onTimeChanged: (time) {
            setState(() => _selectedTime = time);
          },
        ),
      ],
    );
  }

  Widget _buildAdvancedStep() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Advanced Options', style: theme.textTheme.titleLarge),
        SizedBox(height: 1.h),
        Text(
          'Configure additional rules and settings (optional)',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        SizedBox(height: 3.h),
        AdvancedSettings(
          isExpanded: _advancedSettingsExpanded,
          latePenaltyController: _latePenaltyController,
          interestRateController: _interestRateController,
          withdrawalRule: _withdrawalRule,
          onToggleExpanded: () {
            setState(
              () => _advancedSettingsExpanded = !_advancedSettingsExpanded,
            );
          },
          onWithdrawalRuleChanged: (rule) {
            setState(() => _withdrawalRule = rule);
          },
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(ThemeData theme) {
    return Column(
      children: [
        if (_currentStep < 3)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nextStep,
              child: Text('Continue'),
            ),
          ),
        if (_currentStep == 3)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _showPreview,
              child: Text('Preview Group'),
            ),
          ),
        if (_currentStep > 0) ...[
          SizedBox(height: 1.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _previousStep,
              child: Text('Back'),
            ),
          ),
        ],
      ],
    );
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      setState(() {
        if (_currentStep < 3) {
          _currentStep++;
        }
      });
    }
  }

  void _previousStep() {
    setState(() {
      if (_currentStep > 0) {
        _currentStep--;
      }
    });
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _formKey.currentState?.validate() ?? false;
      case 1:
        if (_amountController.text.trim().isEmpty) {
          _showErrorSnackBar('Please enter contribution amount');
          return false;
        }
        final amount = double.tryParse(_amountController.text.trim());
        if (amount == null || amount <= 0) {
          _showErrorSnackBar('Please enter a valid amount');
          return false;
        }
        return true;
      case 2:
        return true;
      case 3:
        if (_latePenaltyController.text.isNotEmpty) {
          final penalty = double.tryParse(_latePenaltyController.text.trim());
          if (penalty == null || penalty < 0 || penalty > 100) {
            _showErrorSnackBar('Late penalty must be between 0 and 100');
            return false;
          }
        }
        if (_interestRateController.text.isNotEmpty) {
          final interest = double.tryParse(_interestRateController.text.trim());
          if (interest == null || interest < 0 || interest > 100) {
            _showErrorSnackBar('Interest rate must be between 0 and 100');
            return false;
          }
        }
        return true;
      default:
        return true;
    }
  }

  void _showPreview() {
    if (!_validateCurrentStep()) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GroupPreviewModal(
        groupName: _groupNameController.text.trim(),
        description: _descriptionController.text.trim(),
        groupType: _selectedGroupType,
        amount: _amountController.text.trim(),
        currency: _selectedCurrency,
        frequency: _selectedFrequency,
        memberLimit: _memberLimit,
        meetingDay: _selectedDay,
        meetingTime: _selectedTime.format(context),
        latePenalty: _latePenaltyController.text.trim(),
        interestRate: _interestRateController.text.trim(),
        withdrawalRule: _withdrawalRule,
        onConfirm: _createGroup,
      ),
    );
  }

  Future<void> _createGroup() async {
    print('🟢 [CreateGroup] Starting group creation...');
    Navigator.pop(context); // Close preview modal

    setState(() => _isSaving = true);

    try {
      print('📝 [CreateGroup] Parsing contribution amount...');
      // Parse contribution amount
      final contributionAmount = double.parse(_amountController.text.trim());
      print('💰 Amount: $contributionAmount ${_selectedCurrency}');

      // Calculate target amount if not set
      final targetAmount =
          contributionAmount * _memberLimit * 12; // 1 year target

      // Map frequency to database format
      final frequencyMap = {
        'Daily': 'daily',
        'Weekly': 'weekly',
        'Bi-Weekly': 'biweekly',
        'Monthly': 'monthly',
      };

      // Map group type to database format
      final groupTypeMap = {
        'ROSCA': 'savings',
        'VSLA': 'savings',
        'Investment Club': 'investment',
        'Merry-Go-Round': 'merry_go_round',
      };

      print('🔧 [CreateGroup] Preparing group data...');
      print(
          '📊 Group type: $_selectedGroupType -> ${groupTypeMap[_selectedGroupType]}');
      print(
          '📅 Frequency: $_selectedFrequency -> ${frequencyMap[_selectedFrequency]}');

      // Create group via service
      print('📞 [CreateGroup] Calling GroupsService.createGroup...');
      final groupsService = GroupsService();
      final groupId = await groupsService.createGroup(
        name: _groupNameController.text.trim(),
        description: _descriptionController.text.trim(),
        groupType: groupTypeMap[_selectedGroupType] ?? 'savings',
        contributionAmount: contributionAmount,
        currency: _selectedCurrency,
        contributionFrequency: frequencyMap[_selectedFrequency] ?? 'monthly',
        meetingFrequency: frequencyMap[_selectedFrequency] ?? 'monthly',
        meetingDay: _selectedDay,
        meetingTime:
            '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}:00',
        targetAmount: targetAmount,
        memberLimit: _memberLimit,
      );

      print('✅ [CreateGroup] Group created with ID: $groupId');
      if (mounted) {
        setState(() => _isSaving = false);
        print('🎉 [CreateGroup] Showing success dialog...');
        _showSuccessDialog(groupId);
      }
    } catch (e) {
      print('❌ [CreateGroup] ERROR: $e');
      print('🔍 Stack trace:');
      print(StackTrace.current);
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create group: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showSuccessDialog(String groupId) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'check_circle',
                color: theme.colorScheme.primary,
                size: 48,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Group Created!',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            Text(
              'Your group "${_groupNameController.text.trim()}" has been created successfully.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              print('👁️ [CreateGroup] View Group button clicked');
              print('🆔 [CreateGroup] GroupId to navigate to: $groupId');

              Navigator.pop(context);
              print(
                  '📤 [CreateGroup] Navigating to /group-details with ID: $groupId');

              Navigator.pushReplacementNamed(
                context,
                '/group-details',
                arguments: groupId,
              );
            },
            child: Text('View Group'),
          ),
          ElevatedButton(
            onPressed: () {
              print('🏠 [CreateGroup] Go to Dashboard button clicked');
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/dashboard-home');
            },
            child: Text('Go to Dashboard'),
          ),
        ],
      ),
    );
  }

  void _applyTemplate(Map<String, dynamic> template) {
    setState(() {
      _showTemplateSelector = false;
      _selectedGroupType = template['type'] as String;
      _amountController.text = template['amount'] as String;
      _selectedCurrency = template['currency'] as String;
      _selectedFrequency = template['frequency'] as String;
      _memberLimit = template['members'] as int;
      _descriptionController.text = template['description'] as String;
    });
  }

  void _handleBackPress(BuildContext context) {
    if (_showTemplateSelector) {
      Navigator.pop(context);
      return;
    }

    if (_currentStep > 0) {
      _previousStep();
      return;
    }

    if (_hasUnsavedChanges()) {
      _showUnsavedChangesDialog();
    } else {
      Navigator.pop(context);
    }
  }

  bool _hasUnsavedChanges() {
    return _groupNameController.text.isNotEmpty ||
        _descriptionController.text.isNotEmpty ||
        _amountController.text.isNotEmpty;
  }

  void _showUnsavedChangesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Unsaved Changes'),
        content: Text(
          'You have unsaved changes. Are you sure you want to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Leave'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
