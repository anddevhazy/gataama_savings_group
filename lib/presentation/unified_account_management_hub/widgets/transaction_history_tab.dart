import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../../services/account_management_service.dart';

class TransactionHistoryTab extends StatefulWidget {
  const TransactionHistoryTab({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryTab> createState() => _TransactionHistoryTabState();
}

class _TransactionHistoryTabState extends State<TransactionHistoryTab> {
  final AccountManagementService _accountService = AccountManagementService();
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final transactions =
          await _accountService.getAccountTransactions(limit: 100);
      setState(() {
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to load transactions: ${e.toString()}')),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _filteredTransactions {
    if (_selectedFilter == 'all') return _transactions;
    return _transactions
        .where((t) => t['category'] == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        _buildFilterChips(),
        Expanded(
          child: _filteredTransactions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long, size: 20.w, color: Colors.grey),
                      SizedBox(height: 2.h),
                      Text(
                        'No Transactions',
                        style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(4.w),
                  itemCount: _filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final transaction = _filteredTransactions[index];
                    return _buildTransactionCard(transaction);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'label': 'All', 'value': 'all'},
      {'label': 'Income', 'value': 'income'},
      {'label': 'Expense', 'value': 'expense'},
      {'label': 'Investment', 'value': 'investment'},
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = _selectedFilter == filter['value'];
            return Padding(
              padding: EdgeInsets.only(right: 2.w),
              child: FilterChip(
                label: Text(filter['label']!),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedFilter = filter['value']!);
                },
                selectedColor: const Color(0xFF1E88E5).withAlpha(51),
                checkmarkColor: const Color(0xFF1E88E5),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final amount = (transaction['amount'] as num).toDouble();
    final category = transaction['category'] as String;
    final date = DateTime.parse(transaction['transaction_date']);
    final accountInfo =
        transaction['connected_accounts'] as Map<String, dynamic>?;

    IconData icon;
    Color iconColor;

    switch (category) {
      case 'income':
        icon = Icons.arrow_downward;
        iconColor = const Color(0xFF4CAF50);
        break;
      case 'expense':
        icon = Icons.arrow_upward;
        iconColor = const Color(0xFFF44336);
        break;
      case 'investment':
        icon = Icons.trending_up;
        iconColor = const Color(0xFF2196F3);
        break;
      case 'transfer':
        icon = Icons.swap_horiz;
        iconColor = const Color(0xFFFF9800);
        break;
      default:
        icon = Icons.account_balance_wallet;
        iconColor = Colors.grey;
    }

    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.all(3.w),
        leading: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(26),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 6.w),
        ),
        title: Text(
          transaction['description'] ?? 'Transaction',
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (accountInfo != null)
              Text(
                '${accountInfo['account_name']} • ${accountInfo['institution_name']}',
                style: TextStyle(fontSize: 9.sp, color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              DateFormat('MMM dd, yyyy • hh:mm a').format(date),
              style: TextStyle(fontSize: 9.sp, color: Colors.grey),
            ),
          ],
        ),
        trailing: Text(
          '${amount >= 0 ? '+' : ''}\$${amount.abs().toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            color:
                amount >= 0 ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
          ),
        ),
      ),
    );
  }
}
