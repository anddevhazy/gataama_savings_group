import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_export.dart';
import '../../models/savings_group.dart';
import '../../services/groups_service.dart';
import '../../services/meetings_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/admin_action_button.dart';
import './widgets/contribution_calendar.dart';
import './widgets/group_stats_card.dart';
import './widgets/member_list_item.dart';

class GroupDetails extends StatefulWidget {
  final String groupId;

  const GroupDetails({super.key, required this.groupId});

  @override
  State<GroupDetails> createState() => _GroupDetailsState();
}

class _GroupDetailsState extends State<GroupDetails>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _groupsService = GroupsService();
  final _meetingsService = MeetingsService.instance;

  bool _isRefreshing = false;
  bool _isAdmin = false;
  bool _isLoading = true;
  bool _membershipFeePaid = false;
  bool _hasValidGroupId = true;
  int _totalShares = 0;

  SavingsGroup? _groupDetails;
  List<Map<String, dynamic>> _members = [];
  Map<String, dynamic>? _financialStats;
  List<Map<String, dynamic>> _meetings = [];

  @override
  void initState() {
    super.initState();
    print('🔵 [GroupDetails] initState called');
    print('📋 [GroupDetails] Received groupId: "${widget.groupId}"');
    print('📏 [GroupDetails] GroupId length: ${widget.groupId.length}');
    print('❓ [GroupDetails] GroupId isEmpty: ${widget.groupId.isEmpty}');

    // Check if we have a valid groupId
    if (widget.groupId.isEmpty) {
      print('❌ [GroupDetails] ERROR: GroupId is EMPTY!');
      print('🔍 [GroupDetails] Showing empty state instead of loading data');
      setState(() {
        _hasValidGroupId = false;
        _isLoading = false;
      });
    } else {
      _loadGroupDetails();
      _loadMembershipStatus();
      _loadMeetings();
    }

    _tabController = TabController(length: 5, vsync: this);
  }

  Future<void> _loadGroupDetails() async {
    try {
      print('🔄 [GroupDetails] _loadGroupDetails started');
      print('🆔 [GroupDetails] Using groupId: "${widget.groupId}"');

      setState(() => _isLoading = true);

      print('📞 [GroupDetails] Calling getGroupDetails...');
      // Fetch group details
      final groupDetails = await _groupsService.getGroupDetails(widget.groupId);
      print('✅ [GroupDetails] Group details loaded: ${groupDetails.name}');

      print('👥 [GroupDetails] Calling getGroupMembers...');
      // Fetch members
      final members = await _groupsService.getGroupMembers(widget.groupId);
      print('✅ [GroupDetails] Loaded ${members.length} members');

      print('💰 [GroupDetails] Calling getGroupFinancialStats...');
      // Fetch financial stats
      final stats = await _groupsService.getGroupFinancialStats(widget.groupId);
      print('✅ [GroupDetails] Financial stats loaded: $stats');

      // Check if current user is admin
      final currentUserId = Supabase.instance.client.auth.currentUser?.id;
      print('👤 [GroupDetails] Current user ID: $currentUserId');

      final currentUserMember = members.firstWhere(
        (m) => m['user_id'] == currentUserId,
        orElse: () => {'role': 'member'},
      );

      final isAdmin = currentUserMember['role'] == 'admin';
      print('🔐 [GroupDetails] User is admin: $isAdmin');

      setState(() {
        _groupDetails = groupDetails;
        _members = members;
        _financialStats = stats;
        _isAdmin = isAdmin;
        _isLoading = false;
      });

      print('🎉 [GroupDetails] All data loaded successfully!');
    } catch (e) {
      print('❌ [GroupDetails] ERROR loading group details: $e');
      print('🔍 [GroupDetails] Error type: ${e.runtimeType}');
      print('📋 [GroupDetails] Stack trace:');
      print(StackTrace.current);

      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load group details: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadMembershipStatus() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      final response = await Supabase.instance.client
          .from('group_members')
          .select('membership_fee_paid, total_shares')
          .eq('group_id', widget.groupId)
          .eq('user_id', userId)
          .single();

      setState(() {
        _membershipFeePaid = response['membership_fee_paid'] as bool? ?? false;
        _totalShares = response['total_shares'] as int? ?? 0;
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _loadMeetings() async {
    try {
      final meetings = await _meetingsService.getUpcomingMeetings(
        groupId: widget.groupId,
        limit: 10,
      );

      setState(() {
        _meetings = meetings;
      });
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    await _loadGroupDetails();
    setState(() => _isRefreshing = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Group data refreshed'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showContextMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'person_add',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Add Member'),
              onTap: () {
                Navigator.pop(context);
                _showAddMemberDialog();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'payment',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Record Payment'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/make-payment');
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'event',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Schedule Meeting'),
              onTap: () {
                Navigator.pop(context);
                _showScheduleMeetingDialog();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Share Group'),
              onTap: () {
                Navigator.pop(context);
                _shareGroup();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMemberDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Member Name',
                hintText: 'Enter member name',
              ),
            ),
            SizedBox(height: 2.h),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter phone number',
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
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
                const SnackBar(content: Text('Member invitation sent')),
              );
            },
            child: const Text('Send Invite'),
          ),
        ],
      ),
    );
  }

  void _showScheduleMeetingDialog() {
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime? selectedDate;
    TimeOfDay? selectedTime;
    final dateTimeController = TextEditingController();

    // Capture scaffold messenger before showing dialog
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Schedule Meeting'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Meeting Title',
                      hintText: 'Enter meeting title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      hintText: 'Enter meeting description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      hintText: 'Enter meeting location',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    controller: dateTimeController,
                    decoration: const InputDecoration(
                      labelText: 'Date & Time',
                      hintText: 'Select date and time',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null && mounted) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDate = date;
                            selectedTime = time;
                            dateTimeController.text =
                                '${date.day}/${date.month}/${date.year} at ${time.format(context)}';
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Validation
                  if (titleController.text.trim().isEmpty) {
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a meeting title'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (selectedDate == null || selectedTime == null) {
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(
                        content: Text('Please select date and time'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  final meetingDateTime = DateTime(
                    selectedDate!.year,
                    selectedDate!.month,
                    selectedDate!.day,
                    selectedTime!.hour,
                    selectedTime!.minute,
                  );

                  // Close dialog first
                  Navigator.pop(dialogContext);

                  try {
                    await _meetingsService.scheduleMeeting(
                      groupId: widget.groupId,
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim().isEmpty
                          ? null
                          : descriptionController.text.trim(),
                      location: locationController.text.trim().isEmpty
                          ? null
                          : locationController.text.trim(),
                      meetingDate: meetingDateTime,
                    );

                    // Reload meetings
                    await _loadMeetings();

                    if (mounted) {
                      scaffoldMessenger.showSnackBar(
                        const SnackBar(
                          content: Text('Meeting scheduled successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      scaffoldMessenger.showSnackBar(
                        SnackBar(
                          content: Text('Failed to schedule meeting: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Schedule'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _shareGroup() {
    Share.share(
      'Join our savings group "Community Savers"! Use invitation code: CS2025',
      subject: 'Join Community Savers Group',
    );
  }

  Future<void> _payMembershipFee() async {
    // Navigate to payment screen with membership fee context
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.makePayment,
      arguments: {
        'groupId': widget.groupId,
        'paymentType': 'membership_fee',
        'amount': 10000.0,
      },
    );

    if (result == true) {
      // Reload membership status after successful payment
      await _loadMembershipStatus();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Membership fee paid successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: _groupDetails?.name ?? 'Loading...',
        variant: CustomAppBarVariant.withBackButton,
        onBackPressed: () =>
            Navigator.pushReplacementNamed(context, '/dashboard-home'),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: theme.appBarTheme.foregroundColor ??
                  theme.colorScheme.onPrimary,
              size: 6.w,
            ),
            onPressed: _showContextMenu,
          ),
        ],
      ),
      body: !_hasValidGroupId
          ? _buildEmptyState(theme)
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Container(
                      color: theme.cardColor,
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        tabs: const [
                          Tab(text: 'Overview'),
                          Tab(text: 'Members'),
                          Tab(text: 'Payments'),
                          Tab(text: 'Meetings'),
                          Tab(text: 'Chat'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _handleRefresh,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildOverviewTab(),
                            _buildMembersTab(),
                            _buildPaymentsTab(),
                            _buildMeetingsTab(),
                            _buildChatTab(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showContextMenu,
        child: CustomIconWidget(
          iconName: 'add',
          color: theme.floatingActionButtonTheme.foregroundColor ??
              theme.colorScheme.onPrimary,
          size: 7.w,
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentRoute: '/group-details',
        onTap: (route) {
          if (route != '/group-details') {
            Navigator.pushReplacementNamed(context, route);
          }
        },
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'groups_outlined',
              size: 20.w,
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
            SizedBox(height: 3.h),
            Text(
              'No Group Selected',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              'Please select a group from your dashboard to view its details.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/dashboard-home');
              },
              icon: CustomIconWidget(
                iconName: 'dashboard',
                size: 5.w,
                color: theme.colorScheme.onPrimary,
              ),
              label: const Text('Go to Dashboard'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.w,
                  vertical: 2.h,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    final theme = Theme.of(context);

    // Show loading or error state if no financial stats
    if (_financialStats == null) {
      return Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Unable to load group statistics',
                    style: theme.textTheme.bodyLarge,
                  ),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _loadGroupDetails,
                    child: Text('Retry'),
                  ),
                ],
              ),
      );
    }

    final statsData = _financialStats!;

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Group Statistics',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2.h),
          Center(
            child: Wrap(
              spacing: 3.w,
              runSpacing: 2.h,
              alignment: WrapAlignment.center,
              children: [
                GroupStatsCard(
                  title: 'Total Savings',
                  value:
                      '${_groupDetails?.currency ?? 'UGX'} ${statsData['total_contributions']?.toStringAsFixed(0) ?? '0'}',
                  subtitle:
                      'Net: ${statsData['net_savings']?.toStringAsFixed(0) ?? '0'}',
                  iconName: 'account_balance_wallet',
                  iconColor: AppTheme.successLight,
                ),
                GroupStatsCard(
                  title: 'Completion',
                  value:
                      '${statsData['completion_rate']?.toStringAsFixed(1) ?? '0'}%',
                  subtitle:
                      'Target: ${statsData['target_amount']?.toStringAsFixed(0) ?? '0'}',
                  iconName: 'trending_up',
                  iconColor: theme.colorScheme.primary,
                ),
                GroupStatsCard(
                  title: 'Members',
                  value: '${statsData['total_members'] ?? 0}',
                  subtitle:
                      '${_members.isEmpty ? 5 : _members.where((m) => m['status'] == 'active').length} active',
                  iconName: 'people',
                  iconColor: theme.colorScheme.secondary,
                ),
                GroupStatsCard(
                  title: 'Payouts',
                  value:
                      '${_groupDetails?.currency ?? 'UGX'} ${statsData['total_payouts']?.toStringAsFixed(0) ?? '0'}',
                  subtitle: 'Total distributed',
                  iconName: 'payments',
                  iconColor: AppTheme.warningLight,
                ),
              ],
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'Recent Activity',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 1.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, __) => SizedBox(height: 1.h),
            itemBuilder: (context, index) {
              final activities = [
                {
                  'icon': 'payment',
                  'title': 'Michael Chen made a contribution',
                  'time': '2 hours ago',
                  'color': AppTheme.successLight,
                },
                {
                  'icon': 'person_add',
                  'title': 'New member joined the group',
                  'time': '5 hours ago',
                  'color': theme.colorScheme.primary,
                },
                {
                  'icon': 'event',
                  'title': 'Meeting scheduled for Nov 28',
                  'time': '1 day ago',
                  'color': theme.colorScheme.secondary,
                },
              ];

              final activity = activities[index];
              return Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: (activity['color'] as Color).withValues(
                          alpha: 0.1,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusSmall,
                        ),
                      ),
                      child: CustomIconWidget(
                        iconName: activity['icon'] as String,
                        color: activity['color'] as Color,
                        size: 5.w,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity['title'] as String,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            activity['time'] as String,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (_isAdmin) ...[
            SizedBox(height: 3.h),
            Text(
              'Admin Actions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            AdminActionButton(
              label: 'Edit Group Settings',
              iconName: 'settings',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening group settings...')),
                );
              },
            ),
            SizedBox(height: 1.h),
            AdminActionButton(
              label: 'Generate Reports',
              iconName: 'assessment',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Generating financial report...'),
                  ),
                );
              },
            ),
            SizedBox(height: 1.h),
            AdminActionButton(
              label: 'Manage Permissions',
              iconName: 'admin_panel_settings',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Opening permission management...'),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMembersTab() {
    final theme = Theme.of(context);

    // Use mock data if Supabase members not loaded
    // Use real members data only - no fallback
    final displayMembers = _members;

    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(4.w),
          color: theme.cardColor,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search members...',
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(3.w),
                      child: CustomIconWidget(
                        iconName: 'search',
                        color: theme.colorScheme.onSurfaceVariant,
                        size: 5.w,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusMedium,
                      ),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: theme.scaffoldBackgroundColor,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'filter_list',
                  color: theme.colorScheme.primary,
                  size: 6.w,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Filter options coming soon')),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            itemCount: displayMembers.length,
            itemBuilder: (context, index) {
              final member = displayMembers[index];
              return Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: MemberListItem(
                  member: member,
                  isAdmin: _isAdmin,
                  onMessage: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Opening chat with ${member['name']}'),
                      ),
                    );
                  },
                  onViewProfile: () {
                    Navigator.pushNamed(context, '/user-profile');
                  },
                  onRemove: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Remove Member'),
                        content: Text(
                          'Are you sure you want to remove ${member['name']} from the group?',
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
                                  content: Text('Member removed'),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.error,
                            ),
                            child: const Text('Remove'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Contribution History',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2.h),
          ContributionCalendar(
            // TODO: Load real contribution data from database
            contributionData: {}, // Empty until real data is loaded
            onDaySelected: (date) {
              // No action for now
            },
          ),
          SizedBox(height: 3.h),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/make-payment'),
            icon: CustomIconWidget(
              iconName: 'payment',
              color: Theme.of(context).colorScheme.onPrimary,
              size: 5.w,
            ),
            label: const Text('Make Contribution'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 6.h),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeetingsTab() {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          Text(
            'Upcoming Meetings',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2.h),
          // Show meetings list or empty state
          if (_meetings.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Column(
                  children: [
                    CustomIconWidget(
                      iconName: 'event_busy',
                      size: 15.w,
                      color:
                          theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'No upcoming meetings scheduled',
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _meetings.length,
              separatorBuilder: (context, index) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final meeting = _meetings[index];
                final meetingDate = DateTime.parse(meeting['meeting_date']);
                final now = DateTime.now();
                final daysUntil = meetingDate.difference(now).inDays;

                return Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(2.w),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.event,
                                color: theme.primaryColor,
                                size: 6.w,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    meeting['title'],
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    'Organized by ${meeting['creator_name']}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (meeting['description'] != null) ...[
                          SizedBox(height: 2.h),
                          Text(
                            meeting['description'],
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                        SizedBox(height: 2.h),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 4.w, color: Colors.grey),
                            SizedBox(width: 2.w),
                            Text(
                              '${meetingDate.day}/${meetingDate.month}/${meetingDate.year}',
                              style: theme.textTheme.bodySmall,
                            ),
                            SizedBox(width: 4.w),
                            Icon(Icons.access_time,
                                size: 4.w, color: Colors.grey),
                            SizedBox(width: 2.w),
                            Text(
                              '${meetingDate.hour.toString().padLeft(2, '0')}:${meetingDate.minute.toString().padLeft(2, '0')}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        if (meeting['location'] != null) ...[
                          SizedBox(height: 1.h),
                          Row(
                            children: [
                              Icon(Icons.location_on,
                                  size: 4.w, color: Colors.grey),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  meeting['location'],
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                        SizedBox(height: 2.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 3.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: daysUntil == 0
                                ? Colors.green.withOpacity(0.1)
                                : theme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            daysUntil == 0
                                ? 'Today'
                                : daysUntil == 1
                                    ? 'Tomorrow'
                                    : 'In $daysUntil days',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: daysUntil == 0
                                  ? Colors.green
                                  : theme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          SizedBox(height: 2.h),
          OutlinedButton.icon(
            onPressed: _showScheduleMeetingDialog,
            icon: CustomIconWidget(
              iconName: 'add',
              color: theme.colorScheme.primary,
              size: 5.w,
            ),
            label: const Text('Schedule New Meeting'),
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 6.h),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatTab() {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'chat_bubble_outline',
              color: theme.colorScheme.onSurfaceVariant,
              size: 20.w,
            ),
            SizedBox(height: 3.h),
            Text(
              'Group Chat',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Chat feature coming soon. Stay connected with your group members.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Chat feature will be available in the next update',
                    ),
                  ),
                );
              },
              child: const Text('Enable Notifications'),
            ),
          ],
        ),
      ),
    );
  }
}
