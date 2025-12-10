import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/savings_group.dart';
import '../../models/transaction.dart';
import '../../services/groups_service.dart';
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
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();

  // Services
  final _groupsService = GroupsService();

  // Dynamic data from database
  List<SavingsGroup> _groups = [];
  List<Map<String, dynamic>> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Load user's groups
      final groups = await _groupsService.getUserGroups();

      // Load recent activities (transactions) from all groups
      List<Map<String, dynamic>> allActivities = [];
      for (var group in groups.take(3)) {
        // Get activities from first 3 groups
        try {
          final transactions = await _groupsService.getGroupTransactions(
            group.id,
          );

          for (var txn in transactions.take(2)) {
            // Take 2 recent from each
            allActivities.add({
              'id': txn.id,
              'type': txn.transactionType,
              'title': _getActivityTitle(txn),
              'description': _getActivityDescription(txn, group.name),
              'timestamp': _getRelativeTime(txn.transactionDate),
              'amount': _formatAmount(txn.amount, txn.transactionType),
            });
          }
        } catch (e) {
          // Skip errors for individual groups
          continue;
        }
      }

      // Sort by most recent
      allActivities
          .sort((a, b) => (b['id'] as String).compareTo(a['id'] as String));

      setState(() {
        _groups = groups;
        _activities = allActivities.take(5).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading dashboard: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getActivityTitle(Transaction txn) {
    switch (txn.transactionType) {
      case 'contribution':
        return 'Contribution received';
      case 'payout':
        return 'Payout processed';
      case 'penalty':
        return 'Penalty applied';
      default:
        return 'Transaction completed';
    }
  }

  String _getActivityDescription(Transaction txn, String groupName) {
    return '$groupName - ${txn.description ?? txn.transactionType}';
  }

  String _getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${(difference.inDays / 7).floor()} weeks ago';
    }
  }

  String? _formatAmount(double amount, String type) {
    final prefix = type == 'contribution' ? '+' : '-';
    return '$prefix\$${amount.toStringAsFixed(0)}';
  }

  // Convert SavingsGroup to format expected by GroupCardWidget
  Map<String, dynamic> _convertGroupToCardData(SavingsGroup group) {
    final currentAmount = group.totalSavings;
    final targetAmount = group.targetAmount ?? 0;

    return {
      'id': group.id,
      'name': group.name,
      'memberCount': group.totalMembers,
      'currentAmount': '${group.currency} ${currentAmount.toStringAsFixed(0)}',
      'targetAmount': '${group.currency} ${targetAmount.toStringAsFixed(0)}',
      'currentAmountRaw': currentAmount,
      'targetAmountRaw': targetAmount,
      'nextContribution': 'Next ${group.contributionFrequency}',
    };
  }

  // Calculate total savings across all groups
  double _calculateTotalSavings() {
    return _groups.fold(0.0, (sum, group) => sum + group.totalSavings);
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.lightImpact();
    await _loadDashboardData();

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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (hasGroups ? _buildMainContent(theme) : _buildEmptyState()),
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
                          _isPrivacyEnabled
                              ? '••••••'
                              : 'UGX ${_calculateTotalSavings().toStringAsFixed(0)}',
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
                  onPressed: _groups.isEmpty
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          print('👍 [Dashboard] View All clicked');
                          print(
                              '📋 [Dashboard] First group ID: ${_groups.first.id}');
                          print(
                              '📤 [Dashboard] Navigating to /group-details...');

                          // Navigate to first group's details
                          Navigator.pushNamed(
                            context,
                            '/group-details',
                            arguments: _groups.first.id,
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
                final groupData = _convertGroupToCardData(group);
                return Slidable(
                  key: ValueKey(group.id),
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
                          debugPrint(
                              'Navigating to group details for ID: ${group.id}');
                          Navigator.pushNamed(
                            context,
                            '/group-details',
                            arguments: group.id,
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
                    groupData: groupData,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pushNamed(
                        context,
                        '/group-details',
                        arguments: group.id,
                      );
                    },
                    onMakePayment: () {
                      Navigator.pushNamed(context, '/make-payment');
                    },
                    onViewDetails: () {
                      HapticFeedback.lightImpact();
                      print('👆 [Dashboard] Group card "View Details" tapped');
                      print('🆔 [Dashboard] Group ID: ${group.id}');
                      print('📤 [Dashboard] Navigating to /group-details...');
                      Navigator.pushNamed(
                        context,
                        '/group-details',
                        arguments: group.id,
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
