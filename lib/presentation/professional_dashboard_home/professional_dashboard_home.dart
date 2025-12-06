
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../services/esg_investment_service.dart';
import '../../services/groups_service.dart';

class ProfessionalDashboardHome extends StatefulWidget {
  const ProfessionalDashboardHome({super.key});

  @override
  State<ProfessionalDashboardHome> createState() =>
      _ProfessionalDashboardHomeState();
}

class _ProfessionalDashboardHomeState extends State<ProfessionalDashboardHome> {
  final _esgService = EsgInvestmentService();
  final _groupsService = GroupsService();

  bool _isLoading = true;
  double _totalPortfolioValue = 0.0;
  List<Map<String, dynamic>> _portfolios = [];
  List<Map<String, dynamic>> _savingsGroups = [];
  List<Map<String, dynamic>> _recentTransactions = [];
  Map<String, double> _assetAllocation = {};

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      // Load portfolios
      final portfoliosData = await _esgService.getUserPortfolios();
      _portfolios = portfoliosData.cast<Map<String, dynamic>>();

      // Calculate total portfolio value
      _totalPortfolioValue = _portfolios.fold(
        0.0,
        (sum, p) => sum + ((p['total_value'] as num?)?.toDouble() ?? 0.0),
      );

      // Load asset allocation from first portfolio
      if (_portfolios.isNotEmpty) {
        final firstPortfolioId = _portfolios.first['id'] as String;
        final sectorPerformance = await _esgService.getSectorPerformance();

        _assetAllocation = Map.fromEntries(
          sectorPerformance.map(
            (sector) => MapEntry(
              sector['sector'] as String,
              (sector['total_value'] as num?)?.toDouble() ?? 0.0,
            ),
          ),
        );
      }

      // Load savings groups
      final groupsData = await _groupsService.getUserGroups();
      _savingsGroups = (groupsData as List).cast<Map<String, dynamic>>();

      // Mock recent transactions (in production, create separate service)
      _recentTransactions = [
        {
          'title': 'Monthly Contribution',
          'type': 'contribution',
          'amount': 250.0,
          'date': DateTime.now().subtract(const Duration(days: 1)),
        },
        {
          'title': 'Dividend Payment',
          'type': 'dividend',
          'amount': 85.50,
          'date': DateTime.now().subtract(const Duration(days: 3)),
        },
        {
          'title': 'Investment Purchase',
          'type': 'buy',
          'amount': -1500.0,
          'date': DateTime.now().subtract(const Duration(days: 5)),
        },
      ];
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading dashboard: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.backgroundDark : AppTheme.surfaceLight,
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppTheme.onPrimaryLight,
            letterSpacing: 0,
          ),
        ),
        elevation: 2.0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: _loadDashboardData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGreetingSection(theme),
                      const SizedBox(height: 24),
                      _buildPortfolioValueCard(theme),
                      const SizedBox(height: 24),
                      _buildAssetAllocationCard(theme),
                      const SizedBox(height: 24),
                      _buildSavingsGroupsSection(theme),
                      const SizedBox(height: 24),
                      _buildRecentTransactionsSection(theme),
                      const SizedBox(height: 24),
                      _buildQuickActionsSection(theme),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildGreetingSection(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final hour = DateTime.now().hour;
    String greeting = 'Good Morning';
    if (hour >= 12 && hour < 17) {
      greeting = 'Good Afternoon';
    } else if (hour >= 17) {
      greeting = 'Good Evening';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color:
                isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Welcome Back',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color:
                isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            letterSpacing: 0,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildPortfolioValueCard(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 2.0,
      shadowColor: isDark ? AppTheme.shadowDark : AppTheme.shadowMediumLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              isDark
                  ? AppTheme.primaryVariantDark
                  : AppTheme.primaryVariantLight,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Portfolio Value',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.onPrimaryLight.withValues(alpha: 0.9),
                    letterSpacing: 0.1,
                    height: 1.4,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.successLight.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.trending_up,
                        size: 16,
                        color: AppTheme.successLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+8.5%',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.successLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'UGX ${_totalPortfolioValue.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: AppTheme.onPrimaryLight,
                letterSpacing: -0.5,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: ${DateTime.now().toString().split(' ')[0]}',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppTheme.onPrimaryLight.withValues(alpha: 0.7),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetAllocationCard(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    if (_assetAllocation.isEmpty) {
      return Card(
        elevation: 2.0,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No asset allocation data',
              style: GoogleFonts.inter(
                fontSize: 14,
                color:
                    isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
              ),
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2.0,
      shadowColor: isDark ? AppTheme.shadowDark : AppTheme.shadowMediumLight,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Asset Allocation',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                    letterSpacing: 0,
                    height: 1.3,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/investment-portfolio-manager',
                    );
                  },
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: Text(
                    'View All',
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: _buildPieChartSections(isDark),
                  sectionsSpace: 2,
                  centerSpaceRadius: 60,
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children:
                  _assetAllocation.entries.map((entry) {
                    final total = _assetAllocation.values.fold<double>(
                      0,
                      (sum, val) => sum + val,
                    );
                    final percentage = (entry.value / total * 100)
                        .toStringAsFixed(1);
                    return _buildLegendItem(entry.key, percentage, isDark);
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(bool isDark) {
    final colors = [
      AppTheme.primaryLight,
      AppTheme.secondaryLight,
      AppTheme.accentLight,
      AppTheme.successLight,
      AppTheme.warningLight,
    ];

    final total = _assetAllocation.values.fold<double>(
      0,
      (sum, val) => sum + val,
    );
    int colorIndex = 0;

    return _assetAllocation.entries.map((entry) {
      final percentage = (entry.value / total * 100);
      final color = colors[colorIndex % colors.length];
      colorIndex++;

      return PieChartSectionData(
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        color: color,
        radius: 50,
        titleStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildLegendItem(String label, String percentage, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: $percentage%',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color:
                isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _buildSavingsGroupsSection(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Savings Groups',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                letterSpacing: 0,
                height: 1.3,
              ),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.arrow_forward, size: 16),
              label: Text('View All', style: GoogleFonts.inter(fontSize: 14)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _savingsGroups.isEmpty
            ? Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No savings groups',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color:
                          isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                    ),
                  ),
                ),
              ),
            )
            : SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _savingsGroups.length,
                itemBuilder: (context, index) {
                  final group = _savingsGroups[index];
                  return _buildSavingsGroupCard(group, isDark);
                },
              ),
            ),
      ],
    );
  }

  Widget _buildSavingsGroupCard(Map<String, dynamic> group, bool isDark) {
    final currentAmount = (group['current_amount'] as num?)?.toDouble() ?? 0.0;
    final targetAmount = (group['target_amount'] as num?)?.toDouble() ?? 1.0;
    final progress = (currentAmount / targetAmount).clamp(0.0, 1.0);

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.only(right: 16),
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        isDark
                            ? AppTheme.primaryDark.withValues(alpha: 0.2)
                            : AppTheme.primaryLight.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.groups,
                    color:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group['name'] ?? 'Unknown Group',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color:
                              isDark
                                  ? AppTheme.textPrimaryDark
                                  : AppTheme.textPrimaryLight,
                          height: 1.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Next: ${group['next_contribution'] ?? 'N/A'}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color:
                              isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'UGX ${currentAmount.toStringAsFixed(0)}',
                  style: GoogleFonts.robotoMono(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                  ),
                ),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color:
                        isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor:
                    isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                ),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactionsSection(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                letterSpacing: 0,
                height: 1.3,
              ),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.arrow_forward, size: 16),
              label: Text('View All', style: GoogleFonts.inter(fontSize: 14)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2.0,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recentTransactions.length,
            separatorBuilder:
                (context, index) => Divider(
                  color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                  height: 1,
                ),
            itemBuilder: (context, index) {
              final transaction = _recentTransactions[index];
              return _buildTransactionItem(transaction, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction, bool isDark) {
    final amount = (transaction['amount'] as num?)?.toDouble() ?? 0.0;
    final isPositive = amount >= 0;

    IconData icon;
    Color iconColor;
    switch (transaction['type']) {
      case 'contribution':
        icon = Icons.arrow_downward;
        iconColor = AppTheme.successLight;
        break;
      case 'dividend':
        icon = Icons.trending_up;
        iconColor = AppTheme.primaryLight;
        break;
      case 'buy':
        icon = Icons.shopping_cart;
        iconColor = AppTheme.warningLight;
        break;
      default:
        icon = Icons.swap_horiz;
        iconColor = AppTheme.textSecondaryLight;
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(
        transaction['title'] ?? 'Transaction',
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
          height: 1.4,
        ),
      ),
      subtitle: Text(
        _formatDate(transaction['date']),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color:
              isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
          height: 1.3,
        ),
      ),
      trailing: Text(
        '${isPositive ? '+' : ''}UGX ${amount.abs().toStringAsFixed(2)}',
        style: GoogleFonts.robotoMono(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isPositive ? AppTheme.successLight : AppTheme.errorLight,
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color:
                isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            letterSpacing: 0,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionButton(
                context,
                icon: Icons.add_circle_outline,
                label: 'Add Investment',
                onTap: () {},
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionButton(
                context,
                icon: Icons.payment,
                label: 'Make Payment',
                onTap: () => Navigator.pushNamed(context, '/make-payment'),
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionButton(
                context,
                icon: Icons.assessment,
                label: 'View Reports',
                onTap: () => Navigator.pushNamed(context, '/financial-reports'),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionButton(
                context,
                icon: Icons.group_add,
                label: 'Create Group',
                onTap: () => Navigator.pushNamed(context, '/create-group'),
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Card(
      elevation: 2.0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color:
                      isDark
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    if (date is DateTime) {
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inDays == 0) {
        return 'Today';
      } else if (diff.inDays == 1) {
        return 'Yesterday';
      } else if (diff.inDays < 7) {
        return '${diff.inDays} days ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    }
    return date.toString();
  }
}
