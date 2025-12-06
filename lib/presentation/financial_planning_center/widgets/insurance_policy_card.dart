import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';

class InsurancePolicyCard extends StatelessWidget {
  final dynamic policy;
  final VoidCallback onTap;

  const InsurancePolicyCard({
    super.key,
    required this.policy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final policyName = policy['policy_name'] ?? 'Insurance Policy';
    final policyType = policy['policy_type'] ?? 'general';
    final provider = policy['provider'] ?? 'Insurance Provider';
    final coverageAmount = (policy['coverage_amount'] ?? 0).toDouble();
    final premiumAmount = (policy['premium_amount'] ?? 0).toDouble();
    final endDateStr = policy['end_date'] ?? '';

    DateTime? endDate;
    try {
      endDate = DateTime.parse(endDateStr);
    } catch (e) {
      endDate = null;
    }

    final daysUntilExpiry =
        endDate != null ? endDate.difference(DateTime.now()).inDays : 0;
    final isExpiringSoon = daysUntilExpiry <= 30 && daysUntilExpiry > 0;
    final isExpired = daysUntilExpiry <= 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isExpired
                    ? const Color(0xFFFF6B35).withAlpha(77)
                    : isExpiringSoon
                    ? const Color(0xFFFF6B35).withAlpha(51)
                    : const Color(0xFFE0E0E0),
            width: isExpired || isExpiringSoon ? 1.5 : 1,
          ),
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
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getTypeColor(policyType).withAlpha(38),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getTypeIcon(policyType),
                    color: _getTypeColor(policyType),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        policyName,
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1B365D),
                        ),
                      ),
                      Text(
                        provider,
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildTypeBadge(policyType),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _getTypeColor(policyType).withAlpha(26),
                    _getTypeColor(policyType).withAlpha(13),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Coverage Amount',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        'UGX ${coverageAmount.toStringAsFixed(0)}',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: _getTypeColor(policyType),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Monthly Premium',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        'UGX ${premiumAmount.toStringAsFixed(0)}',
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
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isExpired
                          ? Icons.cancel_outlined
                          : isExpiringSoon
                          ? Icons.warning_amber_rounded
                          : Icons.verified_outlined,
                      size: 16,
                      color:
                          isExpired
                              ? const Color(0xFFFF6B35)
                              : isExpiringSoon
                              ? const Color(0xFFFF6B35)
                              : const Color(0xFF059669),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isExpired
                          ? 'Expired'
                          : isExpiringSoon
                          ? 'Expiring Soon'
                          : 'Active',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color:
                            isExpired
                                ? const Color(0xFFFF6B35)
                                : isExpiringSoon
                                ? const Color(0xFFFF6B35)
                                : const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
                if (endDate != null)
                  Text(
                    'Expires ${DateFormat('MMM d, y').format(endDate)}',
                    style: GoogleFonts.inter(
                      fontSize: 11.sp,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
              ],
            ),
            if (isExpiringSoon || isExpired) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFFF6B35).withAlpha(77),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isExpired ? Icons.error : Icons.info,
                      size: 16,
                      color: const Color(0xFFFF6B35),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isExpired
                            ? 'This policy has expired. Please renew immediately.'
                            : 'Renewal required within $daysUntilExpiry days',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: const Color(0xFFFF6B35),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'life':
        return const Color(0xFF059669);
      case 'health':
        return const Color(0xFF00A19A);
      case 'vehicle':
        return const Color(0xFF6B2C91);
      case 'property':
        return const Color(0xFF1B365D);
      case 'disability':
        return const Color(0xFFFF6B35);
      case 'liability':
        return const Color(0xFFE91E63);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'life':
        return Icons.favorite;
      case 'health':
        return Icons.local_hospital;
      case 'vehicle':
        return Icons.directions_car;
      case 'property':
        return Icons.home;
      case 'disability':
        return Icons.accessible;
      case 'liability':
        return Icons.gavel;
      default:
        return Icons.security;
    }
  }

  Widget _buildTypeBadge(String type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _getTypeColor(type).withAlpha(38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        type.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: _getTypeColor(type),
        ),
      ),
    );
  }
}
