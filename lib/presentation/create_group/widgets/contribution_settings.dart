import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';
import '../../../widgets/custom_icon_widget.dart';

class ContributionSettings extends StatefulWidget {
  final TextEditingController amountController;
  final String selectedCurrency;
  final String selectedFrequency;
  final int memberLimit;
  final Function(String) onCurrencyChanged;
  final Function(String) onFrequencyChanged;
  final Function(int) onMemberLimitChanged;
  final Function(String) onAmountChanged;
  final double? initialAmount;

  const ContributionSettings({
    super.key,
    required this.amountController,
    required this.selectedCurrency,
    required this.selectedFrequency,
    required this.memberLimit,
    required this.onCurrencyChanged,
    required this.onFrequencyChanged,
    required this.onMemberLimitChanged,
    required this.onAmountChanged,
    this.initialAmount,
  });

  @override
  State<ContributionSettings> createState() => _ContributionSettingsState();
}

class _ContributionSettingsState extends State<ContributionSettings> {
  late TextEditingController _amountController;
  late TextEditingController _membershipFeeController;
  late TextEditingController _serviceChargeController;
  late TextEditingController _sharePriceController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.onAmountChanged != null
          ? widget.initialAmount?.toString()
          : '',
    );

    // Initialize new controllers for fees
    _membershipFeeController = TextEditingController(text: '10000');
    _serviceChargeController = TextEditingController(text: '10000');
    _sharePriceController = TextEditingController(text: '10000');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _membershipFeeController.dispose();
    _serviceChargeController.dispose();
    _sharePriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentCurrency = CurrencyConstants.getCurrencyByCode(
      widget.selectedCurrency,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Currency Selector with Enhanced UX
        Text(
          'Currency',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: ListTile(
            onTap: () => _showCurrencyPicker(context),
            leading: Text(
              currentCurrency.flag,
              style: const TextStyle(fontSize: 32),
            ),
            title: Text(
              currentCurrency.name,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              '${currentCurrency.code} (${currentCurrency.symbol})',
              style: theme.textTheme.bodySmall,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentCurrency.isDefault)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'PRIMARY',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(width: 2.w),
                CustomIconWidget(
                  iconName: 'arrow_forward_ios',
                  size: 4.w,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 3.h),

        // Amount Input
        Text(
          'Contribution Amount',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          decoration: InputDecoration(
            labelText: 'Amount',
            hintText: '0.00',
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: Text(
                currentCurrency.symbol,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            suffixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: Text(
                currentCurrency.code,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Membership Fee Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.card_membership,
                      color: Colors.amber.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Membership Fees',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // One-time Membership Fee
              TextFormField(
                controller: _membershipFeeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'One-time Membership Fee',
                  prefixText: CurrencyConstants.ugandanShilling.symbol,
                  hintText: '10000',
                  helperText: 'Paid once when joining the group',
                  helperMaxLines: 2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Monthly Service Charge
              TextFormField(
                controller: _serviceChargeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Monthly Service Charge',
                  prefixText: CurrencyConstants.ugandanShilling.symbol,
                  hintText: '10000',
                  helperText: 'Applied to every monthly contribution/payment',
                  helperMaxLines: 2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Members will be notified about these fees before joining and before each payment',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Share System Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.pie_chart, color: Colors.green.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Share System',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sharePriceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Price Per Share',
                  prefixText: CurrencyConstants.ugandanShilling.symbol,
                  hintText: '10000',
                  helperText:
                      '1 share = ${CurrencyConstants.ugandanShilling.symbol}10,000',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Example Calculations:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildShareExample('5 shares', '50,000 UGX'),
                    _buildShareExample('10 shares', '100,000 UGX'),
                    _buildShareExample('20 shares', '200,000 UGX'),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 3.h),

        // Frequency Selector
        Text(
          'Contribution Frequency',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        _buildFrequencyOptions(theme),
        SizedBox(height: 3.h),

        // Member Limit
        Text(
          'Member Limit',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            IconButton(
              onPressed: widget.memberLimit > 5
                  ? () => widget.onMemberLimitChanged(widget.memberLimit - 1)
                  : null,
              icon: CustomIconWidget(
                iconName: 'remove_circle_outline',
                size: 8.w,
                color: widget.memberLimit > 5
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.3),
              ),
            ),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Text(
                  '${widget.memberLimit} members',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: widget.memberLimit < 100
                  ? () => widget.onMemberLimitChanged(widget.memberLimit + 1)
                  : null,
              icon: CustomIconWidget(
                iconName: 'add_circle_outline',
                size: 8.w,
                color: widget.memberLimit < 100
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildShareExample(String shares, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            shares,
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.green.shade900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencyOptions(ThemeData theme) {
    final frequencies = ['Daily', 'Weekly', 'Biweekly', 'Monthly'];

    return Wrap(
      spacing: 2.w,
      runSpacing: 1.h,
      children: frequencies.map((frequency) {
        final isSelected = widget.selectedFrequency == frequency;
        return ChoiceChip(
          label: Text(frequency),
          selected: isSelected,
          onSelected: (_) => widget.onFrequencyChanged(frequency),
          selectedColor: theme.colorScheme.primary,
          labelStyle: TextStyle(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        );
      }).toList(),
    );
  }

  void _showCurrencyPicker(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Header
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Currency',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: CustomIconWidget(iconName: 'close', size: 6.w),
                      ),
                    ],
                  ),
                ),

                // Popular Currencies Section
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      // Primary Currency
                      _buildCurrencySection(
                        context,
                        theme,
                        'Primary Currency',
                        [CurrencyConstants.ugandanShilling],
                      ),

                      // Popular Currencies
                      _buildCurrencySection(
                        context,
                        theme,
                        'Popular Currencies',
                        CurrencyConstants.popularCurrencies
                            .where((c) => c.code != 'UGX')
                            .toList(),
                      ),

                      // All Currencies by Region
                      ...CurrencyConstants.currenciesByRegion.entries
                          .where((entry) => entry.key != 'Primary')
                          .map(
                            (entry) => _buildCurrencySection(
                              context,
                              theme,
                              entry.key,
                              entry.value,
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCurrencySection(
    BuildContext context,
    ThemeData theme,
    String title,
    List<Currency> currencies,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 1.h),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        ...currencies.map((currency) {
          final isSelected = widget.selectedCurrency == currency.code;
          return ListTile(
            onTap: () {
              widget.onCurrencyChanged(currency.code);
              Navigator.pop(context);
            },
            leading: Text(currency.flag, style: const TextStyle(fontSize: 28)),
            title: Text(
              currency.name,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            subtitle: Text(
              '${currency.code} (${currency.symbol})',
              style: theme.textTheme.bodySmall,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currency.isDefault)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: theme.colorScheme.primary,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'PRIMARY',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (isSelected) ...[
                  SizedBox(width: 2.w),
                  CustomIconWidget(
                    iconName: 'check_circle',
                    size: 6.w,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ],
            ),
          );
        }),
        Divider(height: 1),
      ],
    );
  }
}