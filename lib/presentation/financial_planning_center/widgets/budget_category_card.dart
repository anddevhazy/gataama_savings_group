import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class BudgetCategoryCard extends StatelessWidget {
  final dynamic category;
  final VoidCallback onTap;

  const BudgetCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final categoryName = category['category_name'] ?? 'Category';
    final allocatedAmount = (category['allocated_amount'] ?? 0).toDouble();
    final spentAmount = (category['spent_amount'] ?? 0).toDouble();
    final colorHex = category['color_hex'] ?? '#00A19A';
    final frequency = category['frequency'] ?? 'monthly';

    final utilization =
        allocatedAmount > 0 ? (spentAmount / allocatedAmount) : 0.0;
    final remainingAmount = allocatedAmount - spentAmount;
    final isOverBudget = spentAmount > allocatedAmount;

    Color categoryColor;
    try {
      categoryColor = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      categoryColor = const Color(0xFF00A19A);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E0E0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 8,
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
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: categoryColor.withAlpha(38),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _getCategoryIcon(categoryName),
                        color: categoryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryName,
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1B365D),
                          ),
                        ),
                        Text(
                          frequency,
                          style: GoogleFonts.inter(
                            fontSize: 11.sp,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isOverBudget
                            ? const Color(0xFFFF6B35).withAlpha(38)
                            : const Color(0xFF059669).withAlpha(38),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(utilization * 100).toStringAsFixed(0)}%',
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color:
                          isOverBudget
                              ? const Color(0xFFFF6B35)
                              : const Color(0xFF059669),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spent',
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    Text(
                      'UGX ${spentAmount.toStringAsFixed(0)}',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color:
                            isOverBudget
                                ? const Color(0xFFFF6B35)
                                : const Color(0xFF1B365D),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Budget',
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    Text(
                      'UGX ${allocatedAmount.toStringAsFixed(0)}',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1B365D),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: utilization.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: const Color(0xFFE0E0E0),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isOverBudget ? const Color(0xFFFF6B35) : categoryColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isOverBudget
                  ? 'Over budget by UGX ${(spentAmount - allocatedAmount).toStringAsFixed(0)}'
                  : 'Remaining: UGX ${remainingAmount.toStringAsFixed(0)}',
              style: GoogleFonts.inter(
                fontSize: 11.sp,
                color:
                    isOverBudget
                        ? const Color(0xFFFF6B35)
                        : const Color(0xFF059669),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('housing') || name.contains('rent')) {
      return Icons.home;
    } else if (name.contains('transport') || name.contains('car')) {
      return Icons.directions_car;
    } else if (name.contains('food') || name.contains('dining')) {
      return Icons.restaurant;
    } else if (name.contains('health') || name.contains('medical')) {
      return Icons.local_hospital;
    } else if (name.contains('entertainment') || name.contains('leisure')) {
      return Icons.movie;
    } else if (name.contains('shopping') || name.contains('clothes')) {
      return Icons.shopping_bag;
    } else if (name.contains('education') || name.contains('learning')) {
      return Icons.school;
    } else if (name.contains('utilities') || name.contains('bills')) {
      return Icons.receipt_long;
    } else {
      return Icons.category;
    }
  }
}
