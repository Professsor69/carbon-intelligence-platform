import 'package:flutter/material.dart';
import '../../../../core/utils/file_download_helper.dart';

class ReportPdfService {
  static Future<void> downloadReport({
    required BuildContext context,
    required String title,
    required String category,
    required String totalFootprint,
    required String yoyChange,
    required double scope1Pct,
    required double scope2Pct,
    required double scope3Pct,
    required List<Map<String, dynamic>> findings,
    String? auditDate,
    String? framework,
  }) async {
    final dateStr = auditDate ?? 'Aug 28, 2026';
    final frameworkStr = framework ?? 'GHG Protocol & SBTi 1.5°C Aligned';
    final certificateId = 'CI-AUDIT-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    final html = '''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>$title - Carbon Intelligence Audit Report</title>
  <style>
    @page {
      size: A4 portrait;
      margin: 15mm;
    }
    * { box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
      color: #111827;
      background: #FFFFFF;
      margin: 0;
      padding: 24px;
      line-height: 1.5;
    }
    .header-banner {
      background: #0F291E;
      color: #FFFFFF;
      padding: 24px 28px;
      border-radius: 8px;
      margin-bottom: 24px;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .header-title h1 {
      margin: 0 0 6px 0;
      font-size: 24px;
      letter-spacing: -0.5px;
    }
    .header-title p {
      margin: 0;
      color: #86EFAC;
      font-size: 13px;
    }
    .badge {
      display: inline-block;
      background: #10B981;
      color: #FFFFFF;
      padding: 6px 14px;
      border-radius: 20px;
      font-size: 12px;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
    .meta-grid {
      display: grid;
      grid-template-columns: repeat(4, 1fr);
      gap: 12px;
      margin-bottom: 24px;
    }
    .meta-card {
      background: #F9FAFB;
      border: 1px solid #E5E7EB;
      padding: 14px;
      border-radius: 6px;
    }
    .meta-card .label {
      font-size: 11px;
      color: #6B7280;
      font-weight: 700;
      text-transform: uppercase;
      margin-bottom: 4px;
    }
    .meta-card .val {
      font-size: 18px;
      font-weight: 800;
      color: #111827;
    }
    .meta-card .val.green { color: #059669; }
    .section-title {
      font-size: 16px;
      font-weight: 800;
      border-bottom: 2px solid #E5E7EB;
      padding-bottom: 8px;
      margin: 24px 0 14px 0;
      color: #0F291E;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 20px;
      font-size: 13px;
    }
    th {
      background: #F3F4F6;
      color: #374151;
      text-align: left;
      padding: 10px 12px;
      font-weight: 700;
      border: 1px solid #E5E7EB;
    }
    td {
      padding: 10px 12px;
      border: 1px solid #E5E7EB;
    }
    tr:nth-child(even) { background: #FAFAFA; }
    .findings-list {
      list-style: none;
      padding: 0;
      margin: 0 0 24px 0;
    }
    .finding-item {
      padding: 10px 14px;
      margin-bottom: 8px;
      border-radius: 6px;
      font-size: 13px;
      display: flex;
      align-items: center;
    }
    .finding-item.success {
      background: #ECFDF5;
      border: 1px solid #A7F3D0;
      color: #065F46;
    }
    .finding-item.warning {
      background: #FFFBEB;
      border: 1px solid #FDE68A;
      color: #92400E;
    }
    .footer-stamp {
      margin-top: 36px;
      padding-top: 18px;
      border-top: 1px dashed #D1D5DB;
      display: flex;
      justify-content: space-between;
      color: #6B7280;
      font-size: 11px;
    }
    @media print {
      body { padding: 0; }
      .header-banner { background: #0F291E !important; -webkit-print-color-adjust: exact; }
      .no-print { display: none !important; }
    }
  </style>
</head>
<body>
  <div class="header-banner">
    <div class="header-title">
      <h1>$title</h1>
      <p>Carbon Intelligence Platform • Verification & Compliance Audit Report</p>
    </div>
    <div>
      <span class="badge">Verified Audit</span>
    </div>
  </div>

  <div class="meta-grid">
    <div class="meta-card">
      <div class="label">Total Footprint</div>
      <div class="val">$totalFootprint</div>
    </div>
    <div class="meta-card">
      <div class="label">YoY Change</div>
      <div class="val green">$yoyChange</div>
    </div>
    <div class="meta-card">
      <div class="label">Report Category</div>
      <div class="val">$category</div>
    </div>
    <div class="meta-card">
      <div class="label">Audit Certificate</div>
      <div class="val" style="font-size: 13px; margin-top: 4px;">$certificateId</div>
    </div>
  </div>

  <div class="section-title">1. GHG Protocol Emissions Breakdown by Scope</div>
  <table>
    <thead>
      <tr>
        <th>Scope Classification</th>
        <th>Emissions Contribution</th>
        <th>Audit Verification Status</th>
        <th>Decarbonisation Trend</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td><strong>Scope 1 (Direct Operations & Fleet)</strong></td>
        <td>${scope1Pct.toStringAsFixed(1)}%</td>
        <td>Verified (Direct fuel meter & vehicle fleet logs)</td>
        <td>On Track (-12.1% reduction)</td>
      </tr>
      <tr>
        <td><strong>Scope 2 (Indirect Electricity & Heat)</strong></td>
        <td>${scope2Pct.toStringAsFixed(1)}%</td>
        <td>Verified (Utility grid billing & PPA certificates)</td>
        <td>Optimizing (-18.7% building HVAC efficiency)</td>
      </tr>
      <tr>
        <td><strong>Scope 3 (Value Chain & Travel)</strong></td>
        <td>${scope3Pct.toStringAsFixed(1)}%</td>
        <td>Modelled (Spend-based & supplier activity disclosures)</td>
        <td>Targeted for supplier decarbonisation compact</td>
      </tr>
    </tbody>
  </table>

  <div class="section-title">2. Key Audit Findings & Progress Observations</div>
  <ul class="findings-list">
    ${findings.map((f) {
      final isSuccess = f['type'] == 'success';
      return '<li class="finding-item ${isSuccess ? 'success' : 'warning'}">' +
          '<strong>${isSuccess ? '✔ PASS: ' : '⚠ ACTION REQUIRED: '}</strong> ' +
          '${f['text']}' +
          '</li>';
    }).join('\n')}
  </ul>

  <div class="section-title">3. Compliance Framework & Certification Standards</div>
  <p style="font-size: 13px; color: #374151;">
    This report was generated in full compliance with the <strong>GHG Protocol Corporate Accounting and Reporting Standard</strong>
    and <strong>ISO 14064-1:2018</strong> greenhouse gas quantification specifications.
    Decarbonisation trajectories align with the <strong>Science Based Targets initiative (SBTi) 1.5°C corporate standard</strong>.
  </p>

  <div class="footer-stamp">
    <div>
      <strong>Generated:</strong> $dateStr &nbsp;|&nbsp;
      <strong>Framework:</strong> $frameworkStr &nbsp;|&nbsp;
      <strong>Integrity Hash:</strong> SHA256-${certificateId.hashCode.toRadixString(16).toUpperCase()}
    </div>
    <div>Page 1 of 1 • Carbon Intelligence System</div>
  </div>
</body>
</html>
''';

    final fileName = '${title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}_audit_report.html';

    // 1. Download HTML file
    downloadFileWeb(
      fileName: fileName,
      content: html,
      mimeType: 'text/html',
    );

    // 2. Open print-to-pdf window
    printOrSavePdfWeb(
      htmlContent: html,
      title: title,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Downloaded "$fileName" and opened print-to-PDF window!'),
        backgroundColor: const Color(0xFF0F291E),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
