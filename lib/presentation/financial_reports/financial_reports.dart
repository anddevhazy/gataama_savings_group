import 'package:flutter/material.dart';
import 'package:gataama/presentation/financial_reports/widgets/chart_widget.dart';
import 'package:gataama/presentation/financial_reports/widgets/stats_card_widget.dart';
import 'package:gataama/presentation/financial_reports/widgets/transaction_list_item.dart';
import 'package:gataama/services/groups_service.dart';
import 'package:gataama/widgets/custom_app_bar.dart';
import 'package:sizer/sizer.dart';


class FinancialReportsScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const FinancialReportsScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<FinancialReportsScreen> createState() => _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends State<FinancialReportsScreen>
    with SingleTickerProviderStateMixin {
  final GroupsService _groupsService = GroupsService();
  late TabController _tabController;

  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFinancialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFinancialData() async {
    try {
      final stats = await _groupsService.getGroupFinancialStats(widget.groupId);
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load financial data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      appBar: CustomAppBar(
        variant: CustomAppBarVariant.withBackButton,
        title: 'Financial Reports',
        actions: [
          IconButton(
            icon: Icon(Icons.file_download_outlined,
                color: Theme.of(context).colorScheme.primary),
            onPressed: () {
              // Export report functionality
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildStatsOverview(),
                SizedBox(height: 2.h),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildTransactionsTab(),
                      _buildTrendsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatsOverview() {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: GridView.count(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 2.h,
        crossAxisSpacing: 4.w,
        childAspectRatio: 1.5,
        children: [
          StatsCardWidget(
            title: 'Total Savings',
            value:
                'KSh ${_formatCurrency(_stats?['total_contributions'] ?? 0)}',
            icon: Icons.account_balance_wallet,
            color: Colors.green,
            trend: '+12%',
          ),
          StatsCardWidget(
            title: 'Net Balance',
            value: 'KSh ${_formatCurrency(_stats?['net_savings'] ?? 0)}',
            icon: Icons.trending_up,
            color: Colors.blue,
            trend: '+8%',
          ),
          StatsCardWidget(
            title: 'Total Payouts',
            value: 'KSh ${_formatCurrency(_stats?['total_payouts'] ?? 0)}',
            icon: Icons.payments_outlined,
            color: Colors.orange,
          ),
          StatsCardWidget(
            title: 'Completion',
            value: '${_stats?['completion_rate']?.toStringAsFixed(1) ?? 0}%',
            icon: Icons.check_circle_outline,
            color: Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        indicatorColor: Theme.of(context).colorScheme.primary,
        labelColor: Theme.of(context).colorScheme.primary,
        unselectedLabelColor: Theme.of(context).colorScheme.outline,
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Transactions'),
          Tab(text: 'Trends'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Savings Progress',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ChartWidget(
            data: [
              ChartData('Jan', 15000),
              ChartData('Feb', 23000),
              ChartData('Mar', 32000),
              ChartData('Apr', 28000),
              ChartData('May', 45000),
            ],
            type: ChartType.line,
          ),
          SizedBox(height: 3.h),
          Text(
            'Contribution by Member',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ChartWidget(
            data: [
              ChartData('Admin', 15000),
              ChartData('John', 10000),
              ChartData('Sarah', 5000),
            ],
            type: ChartType.bar,
          ),
          SizedBox(height: 3.h),
          _buildInfoCard(
            'Target Amount',
            'KSh ${_formatCurrency(_stats?['target_amount'] ?? 0)}',
            Icons.flag,
          ),
          SizedBox(height: 1.h),
          _buildInfoCard(
            'Active Members',
            '${_stats?['total_members'] ?? 0} members',
            Icons.group,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab() {
    return FutureBuilder(
      future: _groupsService.getGroupTransactions(widget.groupId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final transactions = snapshot.data ?? [];
        if (transactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 64.sp,
                  color: Theme.of(context).colorScheme.outline,
                ),
                SizedBox(height: 2.h),
                Text(
                  'No transactions yet',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: EdgeInsets.all(4.w),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            return TransactionListItem(transaction: transactions[index]);
          },
        );
      },
    );
  }

  Widget _buildTrendsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Trends',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ChartWidget(
            data: [
              ChartData('Jan', 15000),
              ChartData('Feb', 23000),
              ChartData('Mar', 32000),
              ChartData('Apr', 28000),
              ChartData('May', 45000),
              ChartData('Jun', 52000),
            ],
            type: ChartType.line,
          ),
          SizedBox(height: 3.h),
          Text(
            'Growth Rate',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Card(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  _buildTrendItem('Average Growth', '+15.2%', Colors.green),
                  Divider(),
                  _buildTrendItem('Best Month', 'June (+23%)', Colors.blue),
                  Divider(),
                  _buildTrendItem('Consistency', '92%', Colors.purple),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24.sp),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendItem(String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    return amount.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}

enum ChartType { line, bar }

class ChartData {
  final String label;
  final double value;

  ChartData(this.label, this.value);
}