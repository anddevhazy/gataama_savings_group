import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../services/account_management_service.dart';
import './widgets/account_insights_tab.dart';
import './widgets/api_management_tab.dart';
import './widgets/connected_accounts_tab.dart';
import './widgets/transaction_history_tab.dart';

class UnifiedAccountManagementHub extends StatefulWidget {
  const UnifiedAccountManagementHub({Key? key}) : super(key: key);

  @override
  State<UnifiedAccountManagementHub> createState() =>
      _UnifiedAccountManagementHubState();
}

class _UnifiedAccountManagementHubState
    extends State<UnifiedAccountManagementHub>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AccountManagementService _accountService = AccountManagementService();
  Map<String, dynamic>? _dashboardStats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadDashboardStats();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardStats() async {
    try {
      final stats = await _accountService.getDashboardStats();
      setState(() {
        _dashboardStats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load dashboard: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Account Management Hub',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E88E5),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Accounts'),
            Tab(text: 'Transactions'),
            Tab(text: 'Insights'),
            Tab(text: 'API'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildDashboardHeader(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                ConnectedAccountsTab(),
                TransactionHistoryTab(),
                AccountInsightsTab(),
                ApiManagementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardHeader() {
    if (_isLoading) {
      return Container(
        padding: EdgeInsets.all(4.w),
        color: Colors.white,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard(
            'Total Accounts',
            '${_dashboardStats?['total_accounts'] ?? 0}',
            Icons.account_balance,
            const Color(0xFF4CAF50),
          ),
          _buildStatCard(
            'Active',
            '${_dashboardStats?['active_accounts'] ?? 0}',
            Icons.check_circle,
            const Color(0xFF2196F3),
          ),
          _buildStatCard(
            'Balance',
            '\$${(_dashboardStats?['total_balance'] ?? 0.0).toStringAsFixed(2)}',
            Icons.account_balance_wallet,
            const Color(0xFFFF9800),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 8.w),
        SizedBox(height: 1.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}
