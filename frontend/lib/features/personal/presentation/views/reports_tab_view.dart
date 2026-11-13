import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../data/report_pdf_service.dart';
import '../widgets/generate_report_dialog.dart';

/// Reports Tab View:
/// - Search bar, Filter dropdown, and "+ Generate New Report" action
/// - Left: List of report cards (Annual Carbon Report 2025, SBTi Progress Report, Board ESG Update)
/// - Right: Selected Report Preview with Total Footprint, YoY Change, Scope Contribution Donut, Key Findings checklist, and Download PDF button
/// - Audit-ready reporting with instant PDF export
class ReportsTabView extends ConsumerStatefulWidget {
  const ReportsTabView({super.key});

  @override
  ConsumerState<ReportsTabView> createState() => _ReportsTabViewState();
}

class _ReportsTabViewState extends ConsumerState<ReportsTabView> {
  int _selectedReportIndex = 0;
  String _searchQuery = '';
  String _selectedType = 'All Types';

  void _downloadReport(Map<String, dynamic> r) {
    ReportPdfService.downloadReport(
      context: context,
      title: r['title'] as String,
      category: r['category'] as String,
      totalFootprint: r['totalFootprint'] as String,
      yoyChange: r['yoyChange'] as String,
      scope1Pct: (r['scope1Pct'] as num).toDouble(),
      scope2Pct: (r['scope2Pct'] as num).toDouble(),
      scope3Pct: (r['scope3Pct'] as num).toDouble(),
      findings: (r['findings'] as List).cast<Map<String, dynamic>>(),
      auditDate: r['date'] as String?,
    );
  }

  void _openGenerateDialog() {
    GenerateReportDialog.show(
      context,
      onReportGenerated: (newReport) {
        setState(() {
          _reports.insert(0, newReport);
          _selectedReportIndex = 0;
        });
      },
    );
  }

  final List<Map<String, dynamic>> _reports = [
    {
      'title': 'Annual Carbon Report 2025',
      'category': 'Annual',
      'categoryBg': Color(0xFFF3E8FF),
      'categoryColor': Color(0xFF7E22CE),
      'status': 'Published',
      'statusBg': Color(0xFFD1FAE5),
      'statusColor': Color(0xFF065F46),
      'date': 'Aug 15, 2026',
      'description':
          'Comprehensive sustainability disclose covering Scope 1, 2, and 3 global footprints.',
      'totalFootprint': '12,847 tCO₂e',
      'yoyChange': '-8.2%',
      'scope1Pct': 25.2,
      'scope2Pct': 45.9,
      'scope3Pct': 28.9,
      'findings': [
        {
          'type': 'success',
          'text':
              'HQ electricity usage fell by 18.7% due to smart climate control.',
        },
        {
          'type': 'success',
          'text': 'Scope 1 vehicle diesel emissions decreased by 12.1% YoY.',
        },
        {
          'type': 'warning',
          'text':
              'Value chain logistics (Scope 3) remains highly reliant on outsourced freight.',
        },
      ],
    },
    {
      'title': 'SBTi Progress Report',
      'category': 'Custom',
      'categoryBg': Color(0xFFE0F2FE),
      'categoryColor': Color(0xFF0369A1),
      'status': 'In Review',
      'statusBg': Color(0xFFDBEAFE),
      'statusColor': Color(0xFF1D4ED8),
      'date': 'Aug 22, 2026',
      'description':
          'Detailed milestone tracking against Net Zero 2030 pathways.',
      'totalFootprint': '8,108 tCO₂e (Target)',
      'yoyChange': '-14.3%',
      'scope1Pct': 30.0,
      'scope2Pct': 40.0,
      'scope3Pct': 30.0,
      'findings': [
        {
          'type': 'success',
          'text': 'On track for near-term 2030 target verification.',
        },
        {
          'type': 'warning',
          'text':
              'Supplier decarbonisation engagement requires faster rollout.',
        },
      ],
    },
    {
      'title': 'Board ESG Update',
      'category': 'Quarterly',
      'categoryBg': Color(0xFFFEF3C7),
      'categoryColor': Color(0xFFB45309),
      'status': 'Published',
      'statusBg': Color(0xFFD1FAE5),
      'statusColor': Color(0xFF065F46),
      'date': 'Jun 30, 2025',
      'description':
          'Executive briefing prepared for the corporate governance board.',
      'totalFootprint': '6,420 tCO₂e',
      'yoyChange': '-5.1%',
      'scope1Pct': 24.0,
      'scope2Pct': 48.0,
      'scope3Pct': 28.0,
      'findings': [
        {
          'type': 'success',
          'text': 'Q2 emissions remained 5.1% under internal budget ceiling.',
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header Row ─────────────────────────────────────────────
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Reports',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Generate, manage, and share compliance reports',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _openGenerateDialog,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text(
                      'Generate Report',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF132A1C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // If empty state
              if (_reports.isEmpty) ...[
                _buildEmptyStateCard(context),
              ] else ...[
                // ── Search & Filter Action Bar ───────────────────────────
                _buildActionBar(),

                const SizedBox(height: 20),

                // ── Main Content (List + Preview) ────────────────────────
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: _buildReportList()),
                      const SizedBox(width: 20),
                      Expanded(flex: 4, child: _buildSelectedReportPreview()),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildSelectedReportPreview(),
                      const SizedBox(height: 20),
                      _buildReportList(),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // EMPTY STATE CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildEmptyStateCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.description_outlined,
              size: 28,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No compliance reports generated yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Generate your first audit-ready sustainability report to review emissions and compliance targets.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openGenerateDialog,
            icon: const Icon(Icons.add, size: 16, color: Colors.white),
            label: const Text(
              'Generate New Report',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF132A1C),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SEARCH & ACTION BAR
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildActionBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 620;

        final searchField = SizedBox(
          height: 38,
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search reports...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF9CA3AF),
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 18,
                color: Color(0xFF9CA3AF),
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 12,
              ),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFF132A1C)),
              ),
            ),
          ),
        );

        final typeFilter = Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFD1D5DB)),
          ),
          alignment: Alignment.center,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedType,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: Color(0xFF6B7280),
              ),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
              items: const [
                DropdownMenuItem(
                  value: 'All Types',
                  child: Text('Type: All Types'),
                ),
                DropdownMenuItem(value: 'Annual', child: Text('Type: Annual')),
                DropdownMenuItem(value: 'Custom', child: Text('Type: Custom')),
                DropdownMenuItem(
                  value: 'Quarterly',
                  child: Text('Type: Quarterly'),
                ),
              ],
            ),
          ),
        );

        final generateButton = ElevatedButton.icon(
          onPressed: _openGenerateDialog,
          icon: const Icon(Icons.add, size: 16, color: Colors.white),
          label: const Text(
            'Generate New Report',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981), // Emerald green
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        );

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: isNarrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    searchField,
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [typeFilter, generateButton],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: searchField),
                    const SizedBox(width: 12),
                    typeFilter,
                    const SizedBox(width: 12),
                    generateButton,
                  ],
                ),
        );
      },
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // REPORT LIST
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildReportList() {
    final filtered = _reports.where((r) {
      if (_selectedType != 'All Types' && r['category'] != _selectedType)
        return false;
      if (_searchQuery.isNotEmpty &&
          !r['title'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          )) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: List.generate(filtered.length, (index) {
        final r = filtered[index];
        final isSelected = _selectedReportIndex == index;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => setState(() => _selectedReportIndex = index),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF132A1C)
                      : const Color(0xFFE5E7EB),
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges & Date Row
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: r['categoryBg'] as Color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              r['category'] as String,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: r['categoryColor'] as Color,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: r['statusBg'] as Color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              r['status'] as String,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: r['statusColor'] as Color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        r['date'] as String,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Title
                  Text(
                    r['title'] as String,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    r['description'] as String,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Action Buttons Row (View, Download, Share)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Viewing ${r['title']}...'),
                                ),
                              );
                            },
                            child: Row(
                              children: const [
                                Icon(
                                  Icons.visibility_outlined,
                                  size: 14,
                                  color: Color(0xFF374151),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'View',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          InkWell(
                            onTap: () => _downloadReport(r),
                            child: Row(
                              children: const [
                                Icon(
                                  Icons.download_outlined,
                                  size: 14,
                                  color: Color(0xFF374151),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Download',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Share link copied to clipboard.'),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.share_outlined,
                          size: 16,
                          color: Color(0xFF6B7280),
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // SELECTED REPORT PREVIEW
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSelectedReportPreview() {
    if (_selectedReportIndex >= _reports.length) return const SizedBox.shrink();
    final r = _reports[_selectedReportIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Small uppercase header
          const Text(
            'SELECTED REPORT PREVIEW',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6B7280),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),

          // Title
          Text(
            r['title'] as String,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 3),

          // Subtitle + Verified
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              Text(
                'Generated ${r['date']} • ',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF6B7280),
                ),
              ),
              const Text(
                'Verified',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // KPI Row (Total Footprint & YoY Change)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL FOOTPRINT',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        r['totalFootprint'] as String,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOY CHANGE',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        r['yoyChange'] as String,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Scope Contribution Donut
          const Text(
            'Scope Contribution',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final donut = SizedBox(
                width: 72,
                height: 72,
                child: CustomPaint(
                  painter: _DonutPreviewPainter(
                    values: [
                      (r['scope1Pct'] as num) / 100,
                      (r['scope2Pct'] as num) / 100,
                      (r['scope3Pct'] as num) / 100,
                    ],
                    colors: const [
                      Color(0xFF132A1C),
                      Color(0xFF2D6A4F),
                      Color(0xFF86EFAC),
                    ],
                  ),
                ),
              );
              final legend = Column(
                children: [
                  _buildScopeLegend(
                    'Scope 1 (Direct)',
                    '${r['scope1Pct']}%',
                    const Color(0xFF132A1C),
                  ),
                  const SizedBox(height: 6),
                  _buildScopeLegend(
                    'Scope 2 (Indirect)',
                    '${r['scope2Pct']}%',
                    const Color(0xFF2D6A4F),
                  ),
                  const SizedBox(height: 6),
                  _buildScopeLegend(
                    'Scope 3 (Value Chain)',
                    '${r['scope3Pct']}%',
                    const Color(0xFF86EFAC),
                  ),
                ],
              );

              if (constraints.maxWidth < 480) {
                return Column(
                  children: [donut, const SizedBox(height: 16), legend],
                );
              }

              return Row(
                children: [
                  donut,
                  const SizedBox(width: 16),
                  Expanded(child: legend),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Key Findings Section
          const Text(
            'Key Findings',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          ...((r['findings'] as List).map((f) {
            final isSuccess = f['type'] == 'success';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isSuccess
                        ? Icons.check_circle_outline
                        : Icons.warning_amber_rounded,
                    size: 15,
                    color: isSuccess
                        ? const Color(0xFF059669)
                        : const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      f['text'] as String,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF374151),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            );
          })),

          const SizedBox(height: 24),

          // Bottom Action: Download PDF + Share Button
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _downloadReport(r),
                  icon: const Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Download PDF',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(
                      0xFF132A1C,
                    ), // Dark forest green
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Report share link copied to clipboard.'),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.share_outlined,
                    size: 18,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScopeLegend(String label, String pct, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF4B5563),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          pct,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }
}

class _DonutPreviewPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutPreviewPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 12.0;

    double startAngle = -1.5708; // -pi/2
    for (int i = 0; i < values.length; i++) {
      final sweepAngle = values[i] * 2 * 3.1415926535;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
