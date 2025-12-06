import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../services/esg_investment_service.dart';

class InvestmentPortfolioManager extends StatefulWidget {
  const InvestmentPortfolioManager({super.key});

  @override
  State<InvestmentPortfolioManager> createState() =>
      _InvestmentPortfolioManagerState();
}

class _InvestmentPortfolioManagerState extends State<InvestmentPortfolioManager>
    with SingleTickerProviderStateMixin {
  final _esgService = EsgInvestmentService();

  late TabController _tabController;
  bool _isLoading = true;

  List<Map<String, dynamic>> _portfolios = [];
  String? _selectedPortfolioId;
  List<Map<String, dynamic>> _investments = [];
  Map<String, dynamic> _portfolioStats = {};
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadPortfolioData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPortfolioData() async {
    setState(() => _isLoading = true);

    try {
      // Load portfolios
      final portfoliosData = await _esgService.getUserPortfolios();
      _portfolios = portfoliosData.cast<Map<String, dynamic>>();

      if (_portfolios.isNotEmpty) {
        _selectedPortfolioId = _portfolios.first['id'] as String;
        await _loadPortfolioDetails(_selectedPortfolioId!);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading portfolio: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadPortfolioDetails(String portfolioId) async {
    try {
      final investmentsData = await _esgService.getPortfolioInvestments(
        portfolioId,
      );
      _investments = investmentsData.cast<Map<String, dynamic>>();

      _portfolioStats = await _esgService.getPortfolioStats(portfolioId);

      // Mock transactions (in production, create separate service)
      _transactions = [
        {
          'investment_name': 'SolarTech Inc',
          'transaction_type': 'buy',
          'amount': 52500.0,
          'transaction_date': DateTime.now().subtract(const Duration(days: 30)),
        },
        {
          'investment_name': 'SolarTech Inc',
          'transaction_type': 'dividend',
          'amount': 875.0,
          'transaction_date': DateTime.now().subtract(const Duration(days: 10)),
        },
        {
          'investment_name': 'CleanWater Solutions',
          'transaction_type': 'buy',
          'amount': 37500.0,
          'transaction_date': DateTime.now().subtract(const Duration(days: 45)),
        },
      ];

      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading details: $error')),
        );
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
          'Portfolio Manager',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppTheme.onPrimaryLight,
            letterSpacing: 0,
          ),
        ),
        elevation: 2.0,
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppTheme.onPrimaryLight,
          unselectedLabelColor: AppTheme.onPrimaryLight.withValues(alpha: 0.7),
          indicatorColor: AppTheme.onPrimaryLight,
          labelStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.5,
          ),
          tabs: const [
            Tab(text: 'Holdings'),
            Tab(text: 'Performance'),
            Tab(text: 'Analytics'),
            Tab(text: 'Transactions'),
          ],
        ),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  _buildPortfolioSelector(theme),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildHoldingsTab(theme),
                        _buildPerformanceTab(theme),
                        _buildAnalyticsTab(theme),
                        _buildTransactionsTab(theme),
                      ],
                    ),
                  ),
                ],
              ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: Text(
          'Add Investment',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildPortfolioSelector(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
            width: 1,
          ),
        ),
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedPortfolioId,
        decoration: InputDecoration(
          labelText: 'Select Portfolio',
          labelStyle: GoogleFonts.inter(fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items:
            _portfolios.map((portfolio) {
              return DropdownMenuItem<String>(
                value: portfolio['id'] as String,
                child: Text(
                  portfolio['portfolio_name'] ?? 'Unknown Portfolio',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
        onChanged: (value) {
          if (value != null && value != _selectedPortfolioId) {
            setState(() => _selectedPortfolioId = value);
            _loadPortfolioDetails(value);
          }
        },
      ),
    );
  }

  Widget _buildHoldingsTab(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    if (_investments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 64,
              color:
                  isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
            ),
            const SizedBox(height: 16),
            Text(
              'No investments yet',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first investment to get started',
              style: GoogleFonts.inter(
                fontSize: 14,
                color:
                    isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _investments.length,
      itemBuilder: (context, index) {
        final investment = _investments[index];
        return _buildHoldingCard(investment, isDark);
      },
    );
  }

  Widget _buildHoldingCard(Map<String, dynamic> investment, bool isDark) {
    final currentValue =
        (investment['current_value'] as num?)?.toDouble() ?? 0.0;
    final allocation =
        (investment['allocation_percentage'] as num?)?.toDouble() ?? 0.0;
    final esgRating = investment['esg_rating'] ?? 'N/A';
    final sector = investment['sector'] ?? 'unknown';

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        investment['investment_name'] ?? 'Unknown',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color:
                              isDark
                                  ? AppTheme.textPrimaryDark
                                  : AppTheme.textPrimaryLight,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatSector(sector),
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getEsgRatingColor(esgRating).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    esgRating,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getEsgRatingColor(esgRating),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDataColumn(
                    'Current Value',
                    'UGX ${currentValue.toStringAsFixed(2)}',
                    isDark,
                  ),
                ),
                Expanded(
                  child: _buildDataColumn(
                    'Allocation',
                    '${allocation.toStringAsFixed(1)}%',
                    isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: allocation / 100,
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

  Widget _buildPerformanceTab(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final totalValue =
        (_portfolioStats['total_value'] as num?)?.toDouble() ?? 0.0;
    final esgScore = (_portfolioStats['esg_score'] as num?)?.toDouble() ?? 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Value',
                  'UGX ${totalValue.toStringAsFixed(2)}',
                  Icons.account_balance_wallet,
                  AppTheme.primaryLight,
                  isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'ESG Score',
                  esgScore.toStringAsFixed(1),
                  Icons.eco,
                  AppTheme.successLight,
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Performance Chart',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color:
                  isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2.0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 250,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 20000,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color:
                              isDark
                                  ? AppTheme.dividerDark
                                  : AppTheme.dividerLight,
                          strokeWidth: 1,
                        );
                      },
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 60,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              'UGX ${(value / 1000).toStringAsFixed(0)}K',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                color:
                                    isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const months = [
                              'Jan',
                              'Feb',
                              'Mar',
                              'Apr',
                              'May',
                              'Jun',
                            ];
                            if (value.toInt() < months.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  months[value.toInt()],
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    color:
                                        isDark
                                            ? AppTheme.textSecondaryDark
                                            : AppTheme.textSecondaryLight,
                                  ),
                                ),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    minX: 0,
                    maxX: 5,
                    minY: 0,
                    maxY: 180000,
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          const FlSpot(0, 100000),
                          const FlSpot(1, 115000),
                          const FlSpot(2, 108000),
                          const FlSpot(3, 130000),
                          const FlSpot(4, 145000),
                          const FlSpot(5, 150000),
                        ],
                        isCurved: true,
                        color:
                            isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight,
                        barWidth: 3,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(
                              radius: 4,
                              color:
                                  isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight,
                              strokeWidth: 2,
                              strokeColor:
                                  isDark
                                      ? AppTheme.surfaceDark
                                      : AppTheme.backgroundLight,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: (isDark
                                  ? AppTheme.primaryDark
                                  : AppTheme.primaryLight)
                              .withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final carbonOffset =
        (_portfolioStats['carbon_offset'] as num?)?.toDouble() ?? 0.0;
    final socialImpact =
        (_portfolioStats['social_impact'] as num?)?.toDouble() ?? 0.0;
    final governance =
        (_portfolioStats['governance_score'] as num?)?.toDouble() ?? 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ESG Metrics',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color:
                  isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          _buildMetricCard(
            'Carbon Offset',
            '${carbonOffset.toStringAsFixed(1)} kg',
            Icons.eco,
            AppTheme.successLight,
            isDark,
          ),
          const SizedBox(height: 12),
          _buildMetricCard(
            'Social Impact Score',
            socialImpact.toStringAsFixed(1),
            Icons.people,
            AppTheme.primaryLight,
            isDark,
          ),
          const SizedBox(height: 12),
          _buildMetricCard(
            'Governance Score',
            governance.toStringAsFixed(1),
            Icons.gavel,
            AppTheme.secondaryLight,
            isDark,
          ),
          const SizedBox(height: 24),
          Text(
            'Risk Assessment',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color:
                  isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2.0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildRiskIndicator('Volatility', 0.4, isDark),
                  const SizedBox(height: 12),
                  _buildRiskIndicator('Market Risk', 0.3, isDark),
                  const SizedBox(height: 12),
                  _buildRiskIndicator('ESG Risk', 0.2, isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    if (_transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color:
                  isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
            ),
            const SizedBox(height: 16),
            Text(
              'No transactions yet',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _transactions.length,
      itemBuilder: (context, index) {
        final transaction = _transactions[index];
        return _buildTransactionCard(transaction, isDark);
      },
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction, bool isDark) {
    final amount = (transaction['amount'] as num?)?.toDouble() ?? 0.0;
    final type = transaction['transaction_type'] as String? ?? 'unknown';
    final date = transaction['transaction_date'] as DateTime?;

    IconData icon;
    Color iconColor;
    switch (type) {
      case 'buy':
        icon = Icons.arrow_upward;
        iconColor = AppTheme.errorLight;
        break;
      case 'sell':
        icon = Icons.arrow_downward;
        iconColor = AppTheme.successLight;
        break;
      case 'dividend':
        icon = Icons.payments;
        iconColor = AppTheme.primaryLight;
        break;
      default:
        icon = Icons.swap_horiz;
        iconColor = AppTheme.textSecondaryLight;
    }

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          transaction['investment_name'] ?? 'Unknown',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color:
                isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
            height: 1.4,
          ),
        ),
        subtitle: Text(
          date != null
              ? '${date.day}/${date.month}/${date.year}'
              : 'Unknown date',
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
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'UGX ${amount.toStringAsFixed(2)}',
              style: GoogleFonts.robotoMono(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color:
                    type == 'buy' ? AppTheme.errorLight : AppTheme.successLight,
              ),
            ),
            Text(
              _formatTransactionType(type),
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color:
                    isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color iconColor,
    bool isDark,
  ) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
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
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color iconColor,
    bool isDark,
  ) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color:
                          isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color:
                          isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimaryLight,
                      height: 1.3,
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

  Widget _buildRiskIndicator(String label, double value, bool isDark) {
    Color riskColor;
    if (value <= 0.3) {
      riskColor = AppTheme.successLight;
    } else if (value <= 0.6) {
      riskColor = AppTheme.warningLight;
    } else {
      riskColor = AppTheme.errorLight;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color:
                    isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                height: 1.4,
              ),
            ),
            Text(
              '${(value * 100).toStringAsFixed(0)}%',
              style: GoogleFonts.robotoMono(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: riskColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor:
                isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
            valueColor: AlwaysStoppedAnimation<Color>(riskColor),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildDataColumn(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.robotoMono(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color:
                isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
          ),
        ),
      ],
    );
  }

  Color _getEsgRatingColor(String rating) {
    switch (rating) {
      case 'AAA':
      case 'AA':
        return AppTheme.successLight;
      case 'A':
      case 'BBB':
        return AppTheme.primaryLight;
      case 'BB':
      case 'B':
        return AppTheme.warningLight;
      case 'CCC':
        return AppTheme.errorLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }

  String _formatSector(String sector) {
    return sector
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatTransactionType(String type) {
    switch (type) {
      case 'buy':
        return 'Purchase';
      case 'sell':
        return 'Sale';
      case 'dividend':
        return 'Dividend';
      case 'rebalance':
        return 'Rebalance';
      default:
        return 'Transaction';
    }
  }
}
