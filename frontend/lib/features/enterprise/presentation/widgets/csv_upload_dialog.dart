import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../providers/hotspot_controller.dart';

class CsvUploadDialog extends ConsumerStatefulWidget {
  const CsvUploadDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const CsvUploadDialog(),
    );
  }

  @override
  ConsumerState<CsvUploadDialog> createState() => _CsvUploadDialogState();
}

class _CsvUploadDialogState extends ConsumerState<CsvUploadDialog> {
  final _textController = TextEditingController();
  final String _period = '2026';
  bool _isSubmitting = false;

  static const String sampleTemplate =
      'department,facility,activity_name,category,scope,emissions_tco2e\n'
      'Manufacturing & Assembly Plant A,Munich Gigafactory,Industrial Gas Turbines,Stationary Combustion,Scope 1,2450.0\n'
      'Manufacturing & Assembly Plant A,Munich Gigafactory,Heavy Machinery Power,Purchased Electricity,Scope 2,1280.0\n'
      'Global Supply Chain & Logistics,Rotterdam Logistics Hub,Diesel Heavy Trucks,Mobile Combustion,Scope 1,1820.0\n'
      'Global Supply Chain & Logistics,Rotterdam Logistics Hub,Commercial Air Freight,Upstream Transportation,Scope 3,980.0\n'
      'Enterprise Cloud & Data Centers,Frankfurt Colocation DC-1,Server Computation,Purchased Electricity,Scope 2,1650.0\n'
      'Enterprise Cloud & Data Centers,Frankfurt Colocation DC-1,Chiller Cooling,Cooling Electricity,Scope 2,620.0\n'
      'Facilities & Corporate Campus,Berlin HQ Complex,Commercial HVAC Heating,Stationary Combustion,Scope 1,480.0\n'
      'Facilities & Corporate Campus,Berlin HQ Complex,Campus Lighting,Purchased Electricity,Scope 2,340.0\n'
      'Research & Advanced Engineering,Stuttgart Tech Center,Cleanroom Air Filtration,Purchased Electricity,Scope 2,420.0\n'
      'Procurement & Packaging,Hamburg Terminal,Corrugated Packaging,Purchased Goods,Scope 3,360.0\n'
      'Global Sales & Commercial,Global Operations,International Flight Travel,Business Travel,Scope 3,290.0\n';

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _loadSampleTemplate() {
    setState(() {
      _textController.text = sampleTemplate;
    });
  }

  void _load50DeptBenchmark() {
    final buffer = StringBuffer();
    buffer.writeln('department,activity_name,category,scope,emissions_tco2e');
    for (int i = 1; i <= 50; i++) {
      final s1 = (5000 - (i * 80)).clamp(100, 10000);
      final s2 = (1200 - (i * 20)).clamp(50, 5000);
      buffer.writeln('Department ${i.toString().padLeft(2, '0')},Primary Operational Process,Combustion,Scope 1,$s1.0');
      buffer.writeln('Department ${i.toString().padLeft(2, '0')},Facility Power & Lighting,Electricity,Scope 2,$s2.0');
    }
    setState(() {
      _textController.text = buffer.toString();
    });
  }

  Future<void> _submitCsv() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please paste CSV operational records or load a sample.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final success = await ref
        .read(hotspotDetectionControllerProvider.notifier)
        .uploadOperationalCsv(text, period: _period);
    setState(() => _isSubmitting = false);

    if (mounted && success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Operational CSV processed successfully! Hotspots updated.'),
          backgroundColor: Color(0xFF047857),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final dialogWidth = screenWidth < 600
        ? screenWidth * 0.94
        : (screenWidth * 0.7).clamp(520.0, 760.0);
    final dialogHeight = (screenHeight * 0.85).clamp(420.0, 680.0);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: dialogWidth,
        height: dialogHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.upload_file_rounded, color: CIColors.forest800, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload Department Operational Data (CSV)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Supports multi-department operational activities (up to 50+ departments).',
                          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),

            // ── Body ──────────────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quick Action Presets
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _loadSampleTemplate,
                          icon: const Icon(Icons.content_paste_go_rounded, size: 15),
                          label: const Text('Insert Standard Template (12 Depts)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: CIColors.forest800,
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _load50DeptBenchmark,
                          icon: const Icon(Icons.speed_rounded, size: 15, color: Color(0xFF2563EB)),
                          label: const Text(
                            'Load 50-Dept Scale Dataset (<5s SLA)',
                            style: TextStyle(color: Color(0xFF1D4ED8)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFBFDBFE)),
                            backgroundColor: const Color(0xFFEFF6FF),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Instructions
                    const Text(
                      'Paste or edit raw CSV data (headers: department, activity_name, category, scope, emissions_tco2e):',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                    ),
                    const SizedBox(height: 8),

                    // Text Area
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11.5,
                          height: 1.4,
                          color: Color(0xFF1E293B),
                        ),
                        decoration: InputDecoration(
                          hintText: 'department,facility,activity_name,category,scope,emissions_tco2e\n...',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: CIColors.forest800, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Footer ────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280))),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitCsv,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.analytics_rounded, size: 16),
                    label: Text(_isSubmitting ? 'Analyzing...' : 'Run Hotspot Analysis'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CIColors.forest800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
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
}
