import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../services/security_service.dart';

class BlockchainWalletSection extends StatefulWidget {
  final String userId;
  final List<Map<String, dynamic>> wallets;
  final VoidCallback onRefresh;

  const BlockchainWalletSection({
    super.key,
    required this.userId,
    required this.wallets,
    required this.onRefresh,
  });

  @override
  State<BlockchainWalletSection> createState() =>
      _BlockchainWalletSectionState();
}

class _BlockchainWalletSectionState extends State<BlockchainWalletSection> {
  final SecurityService _securityService = SecurityService();

  Future<void> _showAddWalletDialog() async {
    final TextEditingController addressController = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    String selectedNetwork = 'ethereum';

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Blockchain Wallet'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Wallet Name',
                  hintText: 'My Ethereum Wallet',
                ),
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: selectedNetwork,
                decoration: const InputDecoration(labelText: 'Network'),
                items: const [
                  DropdownMenuItem(value: 'ethereum', child: Text('Ethereum')),
                  DropdownMenuItem(
                      value: 'binance_smart_chain',
                      child: Text('Binance Smart Chain')),
                  DropdownMenuItem(value: 'polygon', child: Text('Polygon')),
                  DropdownMenuItem(value: 'bitcoin', child: Text('Bitcoin')),
                  DropdownMenuItem(value: 'solana', child: Text('Solana')),
                ],
                onChanged: (value) {
                  if (value != null) selectedNetwork = value;
                },
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Wallet Address',
                  hintText: '0x...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (addressController.text.isEmpty) return;

              try {
                await _securityService.addBlockchainWallet(
                  userId: widget.userId,
                  network: selectedNetwork,
                  walletAddress: addressController.text,
                  walletName:
                      nameController.text.isEmpty ? null : nameController.text,
                );

                if (mounted) {
                  Navigator.pop(context);
                  widget.onRefresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Wallet added successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Connected Wallets',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            TextButton.icon(
              onPressed: _showAddWalletDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Wallet'),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        if (widget.wallets.isEmpty)
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 64.w,
                  color: Colors.grey.shade300,
                ),
                SizedBox(height: 16.h),
                Text(
                  'No wallets connected',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 8.h),
                ElevatedButton.icon(
                  onPressed: _showAddWalletDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Your First Wallet'),
                ),
              ],
            ),
          )
        else
          ...widget.wallets.map((wallet) => _buildWalletCard(wallet)),
      ],
    );
  }

  Widget _buildWalletCard(Map<String, dynamic> wallet) {
    final network = wallet['network'] as String? ?? '';
    final address = wallet['wallet_address'] as String? ?? '';
    final name = wallet['wallet_name'] as String?;
    final balance = wallet['balance_usd'] as num? ?? 0;
    final isPrimary = wallet['is_primary'] as bool? ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withAlpha(179),
          ],
        ),
        borderRadius: BorderRadius.circular(12.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 24.w,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  name ?? network.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (isPrimary)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(77),
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: Text(
                    'PRIMARY',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            '${address.substring(0, 6)}...${address.substring(address.length - 4)}',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white.withAlpha(230),
              fontFamily: 'monospace',
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Balance',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white.withAlpha(204),
                ),
              ),
              Text(
                '\$${balance.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}