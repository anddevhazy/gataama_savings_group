import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_export.dart';
import '../../models/savings_group.dart';
import '../../routes/app_routes.dart';
import '../../services/groups_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/admin_action_button.dart';
import './widgets/contribution_calendar.dart';
import './widgets/group_stats_card.dart';
import './widgets/meeting_card.dart';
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

  bool _isRefreshing = false;
  bool _isAdmin = false;
  bool _isLoading = true;
  bool _membershipFeePaid = false;
  int _totalShares = 0;

  SavingsGroup? _groupDetails;
  List<Map<String, dynamic>> _members = [];
  Map<String, dynamic>? _financialStats;

  final List<Map<String, dynamic>> _mockMembers = [
    {
      "id": 1,
      "name": "Sarah Johnson",
      "avatar":
          "https://img.rocket.new/generatedImages/rocket_gen_img_14da91c34-1763294780479.png",
      "semanticLabel":
          "Professional photo of a woman with shoulder-length brown hair wearing a blue blazer",
      "contributionStatus": "paid",
      "reliabilityScore": 98,
      "isAdmin": true,
    },
    {
      "id": 2,
      "name": "Michael Chen",
      "avatar":
          "https://img.rocket.new/generatedImages/rocket_gen_img_15be4265d-1763301291596.png",
      "semanticLabel":
          "Professional photo of an Asian man with short black hair wearing glasses and a white shirt",
      "contributionStatus": "paid",
      "reliabilityScore": 95,
      "isAdmin": false,
    },
    {
      "id": 3,
      "name": "Amara Okafor",
      "avatar": "https://images.unsplash.com/photo-1622672695118-a5bf841be9c5",
      "semanticLabel":
          "Professional photo of a Black woman with natural curly hair wearing a green top",
      "contributionStatus": "pending",
      "reliabilityScore": 92,
      "isAdmin": false,
    },
    {
      "id": 4,
      "name": "David Martinez",
      "avatar":
          "https://img.rocket.new/generatedImages/rocket_gen_img_1c7fc474e-1763296528180.png",
      "semanticLabel":
          "Professional photo of a Hispanic man with short dark hair wearing a gray suit",
      "contributionStatus": "paid",
      "reliabilityScore": 88,
      "isAdmin": false,
    },
    {
      "id": 5,
      "name": "Priya Sharma",
      "avatar":
          "https://img.rocket.new/generatedImages/rocket_gen_img_111e29bbe-1763294966477.png",
      "semanticLabel":
          "Professional photo of an Indian woman with long black hair wearing traditional attire",
      "contributionStatus": "overdue",
      "reliabilityScore": 75,
      "isAdmin": false,
    },
  ];

  final Map<DateTime, String> _mockContributionData = {
    DateTime(2025, 11, 1): 'paid',
    DateTime(2025, 11, 5): 'paid',
    DateTime(2025, 11, 10): 'paid',
    DateTime(2025, 11, 15): 'pending',
    DateTime(2025, 11, 20): 'paid',
    DateTime(2025, 11, 25): 'paid',
  };

  final List<Map<String, dynamic>> _mockMeetings = [
    {
      "id": 1,
      "title": "Monthly Contribution Review",
      "date": DateTime(2025, 11, 28, 18, 0),
      "location": "Community Center, Main Hall",
      "attendanceCount": 8,
      "totalMembers": 12,
    },
    {
      "id": 2,
      "title": "Investment Planning Session",
      "date": DateTime(2025, 12, 5, 19, 0),
      "location": "Online Meeting",
      "attendanceCount": 5,
      "totalMembers": 12,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadGroupDetails();
    _loadMembershipStatus();
    _tabController = TabController(length: 5, vsync: this);
  }

  Future<void> _loadGroupDetails() async {
    try {
      setState(() => _isLoading = true);

      // Fetch group details
      final groupDetails = await _groupsService.getGroupDetails(widget.groupId);

      // Fetch members
      final members = await _groupsService.getGroupMembers(widget.groupId);

      // Fetch financial stats
      final stats = await _groupsService.getGroupFinancialStats(widget.groupId);

      // Check if current user is admin
      final currentUserId = Supabase.instance.client.auth.currentUser?.id;
      final currentUserMember = members.firstWhere(
        (m) => m['user_id'] == currentUserId,
        orElse: () => {'role': 'member'},
      );

      setState(() {
        _groupDetails = groupDetails;
        _members = members;
        _financialStats = stats;
        _isAdmin = currentUserMember['role'] == 'admin';
        _isLoading = false;
      });
    } catch (e) {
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

      final response =
          await Supabase.instance.client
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
      builder:
          (context) => SafeArea(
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
      builder:
          (context) => AlertDialog(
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
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Schedule Meeting'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Meeting Title',
                    hintText: 'Enter meeting title',
                  ),
                ),
                SizedBox(height: 2.h),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'Enter meeting location',
                  ),
                ),
                SizedBox(height: 2.h),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Date & Time',
                    hintText: 'Select date and time',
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
                    }
                  },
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
                    const SnackBar(
                      content: Text('Meeting scheduled successfully'),
                    ),
                  );
                },
                child: const Text('Schedule'),
              ),
            ],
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
        onBackPressed:
            () => Navigator.pushReplacementNamed(context, '/dashboard-home'),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color:
                  theme.appBarTheme.foregroundColor ??
                  theme.colorScheme.onPrimary,
              size: 6.w,
            ),
            onPressed: _showContextMenu,
          ),
        ],
      ),
      body:
          _isLoading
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
          color:
              theme.floatingActionButtonTheme.foregroundColor ??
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

  Widget _buildOverviewTab() {
    final theme = Theme.of(context);

    // Use fallback data if Supabase data not loaded
    final statsData =
        _financialStats ??
        {
          'total_contributions': 245000.0,
          'net_savings': 230000.0,
          'completion_rate': 68.5,
          'target_amount': 500000.0,
          'total_members': 12,
          'total_payouts': 50000.0,
        };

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
    final displayMembers = _members.isEmpty ? _mockMembers : _members;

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
                      builder:
                          (context) => AlertDialog(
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
            contributionData: _mockContributionData,
            onDaySelected: (date) {
              final status =
                  _mockContributionData[DateTime(
                    date.year,
                    date.month,
                    date.day,
                  )];
              if (status != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Contribution status: ${status.toUpperCase()}',
                    ),
                  ),
                );
              }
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
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _mockMeetings.length,
            separatorBuilder: (_, __) => SizedBox(height: 2.h),
            itemBuilder: (context, index) {
              return MeetingCard(
                meeting: _mockMeetings[index],
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Opening ${_mockMeetings[index]['title']}'),
                    ),
                  );
                },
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
