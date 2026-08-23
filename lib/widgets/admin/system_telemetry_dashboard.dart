import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';

class SystemTelemetryDashboard extends StatelessWidget {
  const SystemTelemetryDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final telemetry = provider.telemetry;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('System Telemetry & Real-Time Performance',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('Live monitoring of AI inference latency, submission throughput, and verification turnaround',
              style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
          const SizedBox(height: 24),

          // Latency & Health Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _metricTile('AI Inference Latency', '${telemetry.aiScoringLatencyMs} ms', 'Sub-400ms SLA',
                      Icons.speed, const Color(0xFF6366F1), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _metricTile('Verification Turnaround', '${telemetry.avgTurnaroundHours} hrs', 'Faculty Queue SLA',
                      Icons.timelapse, const Color(0xFF10B981), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _metricTile('AI-Faculty Calibration', '${telemetry.aiVerifierAgreementRate}%', 'Scoring Agreement',
                      Icons.auto_awesome, const Color(0xFF0EA5E9), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _metricTile('Pending Backlog', '${telemetry.pendingQueueDepth} items', 'Healthy Depth',
                      Icons.hourglass_empty, const Color(0xFFF59E0B), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Detailed Breakdown
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Submission Outcome Breakdown',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                _progressBar('Approved & Verified Submissions', telemetry.approvedCount, telemetry.totalSubmissions,
                    const Color(0xFF10B981), isDark),
                const SizedBox(height: 14),
                _progressBar('Pending Faculty Review', telemetry.pendingQueueDepth, telemetry.totalSubmissions,
                    const Color(0xFFF59E0B), isDark),
                const SizedBox(height: 14),
                _progressBar('Information Requested', telemetry.needsInfoCount, telemetry.totalSubmissions,
                    const Color(0xFFEC4899), isDark),
                const SizedBox(height: 14),
                _progressBar('Rejected Artifacts', telemetry.rejectedCount, telemetry.totalSubmissions,
                    const Color(0xFFEF4444), isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressBar(String label, int count, int total, Color color, bool isDark) {
    final double pct = total > 0 ? (count / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text('$count / $total (${(pct * 100).toStringAsFixed(1)}%)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _metricTile(String title, String value, String subtitle, IconData icon, Color color, double width, bool isDark) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                Text(subtitle, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
