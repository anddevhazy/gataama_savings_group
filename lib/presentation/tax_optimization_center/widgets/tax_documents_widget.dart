import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TaxDocumentsWidget extends StatefulWidget {
  final List<dynamic> documents;
  final VoidCallback onRefresh;

  const TaxDocumentsWidget({
    super.key,
    required this.documents,
    required this.onRefresh,
  });

  @override
  State<TaxDocumentsWidget> createState() => _TaxDocumentsWidgetState();
}

class _TaxDocumentsWidgetState extends State<TaxDocumentsWidget> {
  int? _selectedYear;

  @override
  Widget build(BuildContext context) {
    final years = <int>{};
    for (var doc in widget.documents) {
      years.add(doc['tax_year'] as int? ?? DateTime.now().year);
    }
    final sortedYears = years.toList()..sort((a, b) => b.compareTo(a));

    final filteredDocs = _selectedYear == null
        ? widget.documents
        : widget.documents
            .where((doc) => doc['tax_year'] == _selectedYear)
            .toList();

    return Column(
      children: [
        if (sortedYears.isNotEmpty)
          Container(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Text(
                  'Tax Year:',
                  style: GoogleFonts.inter(fontSize: 14.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildYearChip('All', _selectedYear == null, () {
                          setState(() => _selectedYear = null);
                        }),
                        ...sortedYears.map((year) {
                          return _buildYearChip(
                            year.toString(),
                            _selectedYear == year,
                            () {
                              setState(() => _selectedYear = year);
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: filteredDocs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open, size: 64.sp, color: Colors.grey),
                      SizedBox(height: 16.h),
                      Text(
                        'No documents found',
                        style: GoogleFonts.inter(fontSize: 18.sp),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Upload your first tax document',
                        style: GoogleFonts.inter(
                            fontSize: 14.sp, color: Colors.grey),
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Upload Document'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    return _buildDocumentCard(context, filteredDocs[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildYearChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 8.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2196F3) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentCard(
      BuildContext context, Map<String, dynamic> document) {
    final documentType = document['document_type'] as String? ?? 'Unknown';
    final category = document['category'] as String? ?? 'General';
    final uploadDate = document['upload_date'] as String? ?? 'Unknown';

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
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
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: _getDocumentColor(documentType).withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getDocumentIcon(documentType),
                  color: _getDocumentColor(documentType),
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document['document_name'] ?? 'Unnamed Document',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      documentType,
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            children: [
              _buildInfoChip(
                icon: Icons.calendar_today,
                label: uploadDate,
              ),
              _buildInfoChip(
                icon: Icons.category,
                label: category,
              ),
              _buildInfoChip(
                icon: Icons.date_range,
                label: 'Tax Year ${document['tax_year']}',
              ),
            ],
          ),
          if (document['file_url'] != null) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Open document
                    },
                    icon: Icon(Icons.open_in_new, size: 16.sp),
                    label: const Text('View'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: const Color(0xFF2196F3)),
                      foregroundColor: const Color(0xFF2196F3),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Download document
                    },
                    icon: Icon(Icons.download, size: 16.sp),
                    label: const Text('Download'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: const Color(0xFF4CAF50)),
                      foregroundColor: const Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.sp, color: Colors.grey.shade600),
          SizedBox(width: 4.w),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getDocumentColor(String type) {
    if (type.contains('1099')) return const Color(0xFF4CAF50);
    if (type.toLowerCase().contains('summary')) return const Color(0xFF2196F3);
    if (type.toLowerCase().contains('receipt')) return const Color(0xFFFF9800);
    return const Color(0xFF9C27B0);
  }

  IconData _getDocumentIcon(String type) {
    if (type.contains('1099')) return Icons.receipt_long;
    if (type.toLowerCase().contains('summary')) return Icons.summarize;
    if (type.toLowerCase().contains('receipt')) return Icons.receipt;
    return Icons.description;
  }
}