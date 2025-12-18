import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../core/constants/currency_constants.dart';
import '../../../services/loan_calculator_service.dart';

class AmortizationScheduleTab extends StatefulWidget {
  final Map<String, dynamic>? currentCalculation;

  const AmortizationScheduleTab({Key? key, this.currentCalculation}) : super(key: key);

  @override
  State<AmortizationScheduleTab> createState() =>
      _AmortizationScheduleTabState();
}

class _AmortizationScheduleTabState extends State<AmortizationScheduleTab> {
  final _loanService = LoanCalculatorService();

  List<Map<String, dynamic>> _schedule = [];
  List<Map<String, dynamic>> _savedCalculations = [];
  String? _selectedCalculationId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCalculations();
  }

  Future<void> _loadSavedCalculations() async {
    setState(() => _isLoading = true);
    try {
      final calculations = await _loanService.getSavedCalculations();
      setState(() {
        _savedCalculations = calculations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadSchedule(String calculationId) async {
    setState(() {
      _isLoading = true;
      _selectedCalculationId = calculationId;
    });

    try {
      final schedule = await _loanService.getAmortizationSchedule(
        calculationId,
      );
      setState(() {
        _schedule = schedule;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading schedule: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _savedCalculations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_savedCalculations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note_outlined, size: 80, color: Colors.grey[300]),
            SizedBox(height: 2.h),
            Text(
              'No saved calculations',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Save a calculation to view its schedule',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Calculation Selector
        Container(
          padding: EdgeInsets.all(4.w),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Calculation',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 1.h),
              DropdownButtonFormField<String>(
                value: _selectedCalculationId,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 3.w,
                    vertical: 1.h,
                  ),
                ),
                hint: const Text('Choose a saved calculation'),
                items:
                    _savedCalculations.map((calc) {
                      return DropdownMenuItem<String>(
                        value: calc['id'],
                        child: Text(
                          calc['calculation_name'] ?? 'Unnamed',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                onChanged: (value) {
                  if (value != null) _loadSchedule(value);
                },
              ),
            ],
          ),
        ),

        // Schedule List
        Expanded(
          child:
              _schedule.isEmpty
                  ? Center(
                    child: Text(
                      _selectedCalculationId == null
                          ? 'Select a calculation to view schedule'
                          : _isLoading
                          ? 'Loading schedule...'
                          : 'No schedule available',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  )
                  : ListView.builder(
                    padding: EdgeInsets.all(4.w),
                    itemCount: _schedule.length,
                    itemBuilder: (context, index) {
                      final payment = _schedule[index];
                      return _PaymentScheduleCard(payment: payment);
                    },
                  ),
        ),
      ],
    );
  }
}

class _PaymentScheduleCard extends StatelessWidget {
  final Map<String, dynamic> payment;

  const _PaymentScheduleCard({required this.payment});

  @override
  Widget build(BuildContext context) {
    final paymentNumber = payment['payment_number'] as int;
    final paymentAmount = (payment['payment_amount'] as num).toDouble();
    final principalAmount = (payment['principal_amount'] as num).toDouble();
    final interestAmount = (payment['interest_amount'] as num).toDouble();
    final remainingBalance = (payment['remaining_balance'] as num).toDouble();
    final paymentDate = DateTime.parse(payment['payment_date']);

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Payment #$paymentNumber',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
              Text(
                '${paymentDate.day}/${paymentDate.month}/${paymentDate.year}',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAmountItem('Payment', paymentAmount, Colors.blue),
              _buildAmountItem('Principal', principalAmount, Colors.green),
              _buildAmountItem('Interest', interestAmount, Colors.orange),
            ],
          ),

          SizedBox(height: 2.h),

          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Remaining Balance',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  CurrencyConstants.formatUGX(remainingBalance),
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountItem(String label, double amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11.sp, color: Colors.grey[600]),
        ),
        SizedBox(height: 0.5.h),
        Text(
          CurrencyConstants.formatUGX(amount),
          style: GoogleFonts.inter(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}