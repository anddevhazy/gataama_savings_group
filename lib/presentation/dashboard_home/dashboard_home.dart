import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/activity_item_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/group_card_widget.dart';
import './widgets/stats_card_widget.dart';

/// Dashboard Home Screen - Main entry point of the application
/// Provides comprehensive overview of user's Gataama Group Investment Savings Group and financial activities
class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  bool _isPrivacyEnabled = false;
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  // Mock data for groups
  final List<Map<String, dynamic>> _groups = [
    {
      'id': 1,
      'name': 'Family Savings Circle',
      'memberCount': 12,
      'currentAmount': '\$4,250',
      'targetAmount': '\$10,000',
      'currentAmountRaw': 4250,
      'targetAmountRaw': 10000,
      'nextContribution': 'Dec 1, 2025',
    },
    {
      'id': 2,
      'name': 'Business Investment Club',
      'memberCount': 8,
      'currentAmount': '\$8,500',
      'targetAmount': '\$15,000',
      'currentAmountRaw': 8500,
      'targetAmountRaw': 15000,
      'nextContribution': 'Nov 28, 2025',
    },
    {
      'id': 3,
      'name': 'Community Development Fund',
      'memberCount': 25,
      'currentAmount': '\$12,750',
      'targetAmount': '\$20,000',
      'currentAmountRaw': 12750,
      'targetAmountRaw': 20000,
      'nextContribution': 'Dec 5, 2025',
    },
  ];

  // Mock data for recent activities
  final List<Map<String, dynamic>> _activities = [
    {
      'id': 1,
      'type': 'contribution',
      'title': 'Sarah Johnson contributed',
      'description': 'Family Savings Circle - Monthly contribution',
      'timestamp': '2 hours ago',
      'amount': '+\$250',
    },
    {
      'id': 2,
      'type': 'meeting',
      'title': 'Upcoming meeting scheduled',
      'description': 'Business Investment Club - Quarterly review',
      'timestamp': '5 hours ago',
      'amount': null,
    },
    {
      'id': 3,
      'type': 'loan',
      'title': 'Loan request approved',
      'description': 'Michael Chen - Emergency fund loan',
      'timestamp': '1 day ago',
      'amount': '-\$500',
    },
    {
      'id': 4,
      'type': 'member',
      'title': 'New member joined',
      'description': 'Emma Davis joined Community Development Fund',
      'timestamp': '2 days ago',
      'amount': null,
    },
    {
      'id': 5,
      'type': 'contribution',
      'title': 'David Martinez contributed',
      'description': 'Business Investment Club - Monthly contribution',
      'timestamp': '3 days ago',
      'amount': '+\$400',
    },
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    setState(() => _isLoading = true);
    HapticFeedback.lightImpact();

    await Future.delayed(const Duration(seconds: 1));

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Data refreshed successfully'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasGroups = _groups.isNotEmpty;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Gataama Group Investment Savings Group',
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'notifications',
              size: 24,
              color: theme.appBarTheme.foregroundColor ??
                  theme.colorScheme.onPrimary,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications')),
              );
            },
            tooltip: 'Notifications',
          ),
        ],
      ),
      body: hasGroups ? _buildMainContent(theme) : _buildEmptyState(),
      bottomNavigationBar: const CustomBottomBar(
        currentRoute: '/dashboard-home',
      ),
      floatingActionButton: hasGroups
          ? FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.pushNamed(context, '/create-group');
              },
              icon: CustomIconWidget(
                iconName: 'group_add',
                size: 24,
                color: theme.floatingActionButtonTheme.foregroundColor,
              ),
              label: const Text('Join Group'),
            )
          : null,
    );
  }

  Widget _buildMainContent(ThemeData theme) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          _buildStickyHeader(theme),
          SliverToBoxAdapter(child: SizedBox(height: 2.h)),
          _buildGroupsSection(theme),
          SliverToBoxAdapter(child: SizedBox(height: 3.h)),
          _buildStatsSection(theme),
          SliverToBoxAdapter(child: SizedBox(height: 3.h)),
          _buildRecentActivitySection(theme),
          SliverToBoxAdapter(child: SizedBox(height: 10.h)),
        ],
      ),
    );
  }

  Widget _buildStickyHeader(ThemeData theme) {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return SliverAppBar(
      pinned: true,
      expandedHeight: 16.h,
      backgroundColor: theme.scaffoldBackgroundColor,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                greeting,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 1.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Savings',
                          style: theme.textTheme.bodySmall,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          _isPrivacyEnabled ? '••••••' : '\$25,500',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: CustomIconWidget(
                      iconName:
                          _isPrivacyEnabled ? 'visibility_off' : 'visibility',
                      size: 24,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      setState(() => _isPrivacyEnabled = !_isPrivacyEnabled);
                    },
                    tooltip:
                        _isPrivacyEnabled ? 'Show balance' : 'Hide balance',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupsSection(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Groups',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    // Navigate to first group's details
                    final firstGroupId =
                        _groups.isNotEmpty ? _groups[0]['id'].toString() : '1';
                    Navigator.pushNamed(
                      context,
                      '/group-details',
                      arguments: firstGroupId,
                    );
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          SizedBox(
            height: 28.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: _groups.length,
              itemBuilder: (context, index) {
                final group = _groups[index];
                return Slidable(
                  key: ValueKey(group['id']),
                  endActionPane: ActionPane(
                    motion: const ScrollMotion(),
                    children: [
                      SlidableAction(
                        onPressed: (_) {
                          HapticFeedback.mediumImpact();
                          Navigator.pushNamed(context, '/make-payment');
                        },
                        backgroundColor: theme.colorScheme.secondary,
                        foregroundColor: theme.colorScheme.onSecondary,
                        icon: Icons.payment,
                        label: 'Pay',
                      ),
                      SlidableAction(
                        onPressed: (_) {
                          HapticFeedback.mediumImpact();
                          Navigator.pushNamed(
                            context,
                            '/group-details',
                            arguments: group['id'].toString(),
                          );
                        },
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        icon: Icons.info,
                        label: 'Details',
                      ),
                    ],
                  ),
                  child: GroupCardWidget(
                    groupData: group,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pushNamed(
                        context,
                        '/group-details',
                        arguments: group['id'].toString(),
                      );
                    },
                    onMakePayment: () {
                      Navigator.pushNamed(context, '/make-payment');
                    },
                    onViewDetails: () {
                      Navigator.pushNamed(
                        context,
                        '/group-details',
                        arguments: group['id'].toString(),
                      );
                    },
                    onMessageGroup: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening group chat...')),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Stats',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: StatsCardWidget(
                    iconName: 'trending_up',
                    label: 'Monthly Savings',
                    value: '\$1,250',
                    trend: '+12%',
                    iconColor: theme.colorScheme.secondary,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: StatsCardWidget(
                    iconName: 'calendar_today',
                    label: 'Upcoming Payments',
                    value: '3',
                    iconColor: theme.colorScheme.tertiary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            StatsCardWidget(
              iconName: 'bar_chart',
              label: 'Group Performance',
              value: '85% on track',
              trend: '+5%',
              iconColor: theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activity',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Last updated: ${_getLastUpdateTime()}',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _activities.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              color: theme.dividerColor,
            ),
            itemBuilder: (context, index) {
              final activity = _activities[index];
              return ActivityItemWidget(
                activityData: activity,
                onTap: () {
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Viewing ${activity['title']}'),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return EmptyStateWidget(
      onCreateGroup: () {
        HapticFeedback.mediumImpact();
        Navigator.pushNamed(context, '/create-group');
      },
      onJoinGroup: () {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Opening group discovery...')),
        );
      },
    );
  }

  String _getLastUpdateTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}
