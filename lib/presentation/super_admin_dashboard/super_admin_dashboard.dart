import 'package:flutter/material.dart';
import 'package:gataama/core/app_export.dart';
import 'package:gataama/presentation/super_admin_dashboard/widgets/analytics_chart_widget.dart';
import 'package:gataama/presentation/super_admin_dashboard/widgets/dashboard_stat_card.dart';
import 'package:gataama/presentation/super_admin_dashboard/widgets/group_list_item_widget.dart';
import 'package:gataama/presentation/super_admin_dashboard/widgets/user_list_item_widget.dart';
import 'package:gataama/widgets/custom_app_bar.dart';
import 'package:gataama/widgets/custom_bottom_bar.dart';
import 'package:sizer/sizer.dart';

import '../../services/supabase_service.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _groups = [];
  List<Map<String, dynamic>> _users = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadDashboardData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final client = SupabaseService.instance.client;

      final usersResponse =
          await client.from('user_profiles').select('id').count();
      final groupsResponse =
          await client.from('savings_groups').select('id').count();
      final activeGroupsResponse = await client
          .from('savings_groups')
          .select('id')
          .eq('status', 'active')
          .count();
      final contributionsResponse =
          await client.from('contributions').select('amount');

      double totalVolume = 0.0;
      for (var contribution in contributionsResponse) {
        totalVolume += (contribution['amount'] ?? 0.0);
      }

      final groupsData = await client
          .from('savings_groups')
          .select(
              '*, user_profiles!savings_groups_created_by_fkey(full_name, email)')
          .order('created_at', ascending: false)
          .limit(20);

      final usersData = await client
          .from('user_profiles')
          .select('*')
          .order('created_at', ascending: false)
          .limit(20);

      setState(() {
        _stats = {
          'total_users': usersResponse.count ?? 0,
          'total_groups': groupsResponse.count ?? 0,
          'active_groups': activeGroupsResponse.count ?? 0,
          'transaction_volume': totalVolume,
        };
        _groups = List<Map<String, dynamic>>.from(groupsData);
        _users = List<Map<String, dynamic>>.from(usersData);
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load dashboard data: $error')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _suspendGroup(String groupId) async {
    try {
      await SupabaseService.instance.client
          .from('savings_groups')
          .update({'status': 'paused'}).eq('id', groupId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Group suspended successfully')),
        );
        _loadDashboardData();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to suspend group: $error')),
        );
      }
    }
  }

  Future<void> _suspendUser(String userId) async {
    try {
      await SupabaseService.instance.client
          .from('user_profiles')
          .update({'account_status': 'suspended'}).eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User suspended successfully')),
        );
        _loadDashboardData();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to suspend user: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'Super Admin Dashboard',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppTheme.primaryLight,
                    unselectedLabelColor: Colors.black54,
                    indicatorColor: AppTheme.primaryLight,
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Groups'),
                      Tab(text: 'Users'),
                      Tab(text: 'Analytics'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildGroupsTab(),
                      _buildUsersTab(),
                      _buildAnalyticsTab(),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: CustomBottomBar(currentRoute: '/dashboard-home'),
    );
  }

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Platform Overview',
              style: GoogleFonts.inter(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: DashboardStatCard(
                    title: 'Total Users',
                    value: _stats['total_users']?.toString() ?? '0',
                    icon: Icons.people,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: DashboardStatCard(
                    title: 'Active Groups',
                    value: _stats['active_groups']?.toString() ?? '0',
                    icon: Icons.groups,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: DashboardStatCard(
                    title: 'Total Groups',
                    value: _stats['total_groups']?.toString() ?? '0',
                    icon: Icons.group_work,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: DashboardStatCard(
                    title: 'Transaction Volume',
                    value:
                        '\$${(_stats['transaction_volume'] ?? 0.0).toStringAsFixed(2)}',
                    icon: Icons.attach_money,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),
            Text(
              'Recent Groups',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 12.h),
            ...(_groups.take(3).map((group) => GroupListItemWidget(
                  group: group,
                  onSuspend: () => _suspendGroup(group['id']),
                ))),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupsTab() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: ListView(
        padding: EdgeInsets.all(16.sp),
        children: [
          Text(
            'All Groups',
            style: GoogleFonts.inter(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16.h),
          ...(_groups.map((group) => GroupListItemWidget(
                group: group,
                onSuspend: () => _suspendGroup(group['id']),
              ))),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: ListView(
        padding: EdgeInsets.all(16.sp),
        children: [
          Text(
            'All Users',
            style: GoogleFonts.inter(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16.h),
          ...(_users.map((user) => UserListItemWidget(
                user: user,
                onSuspend: () => _suspendUser(user['id']),
              ))),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Platform Analytics',
            style: GoogleFonts.inter(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16.h),
          const AnalyticsChartWidget(),
          SizedBox(height: 24.h),
          Text(
            'Performance Metrics',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          _buildMetricCard(
              'User Growth Rate', '+15.3%', Icons.trending_up, Colors.green),
          _buildMetricCard(
              'Group Success Rate', '87.5%', Icons.check_circle, Colors.blue),
          _buildMetricCard('Average Contributions', '\$2,450', Icons.payments,
              Colors.orange),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sp),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.sp),
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              borderRadius: BorderRadius.circular(8.sp),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    color: Colors.black54,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
