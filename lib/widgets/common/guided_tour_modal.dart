import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';

class GuidedTourModal extends StatefulWidget {
  const GuidedTourModal({super.key});

  @override
  State<GuidedTourModal> createState() => _GuidedTourModalState();
}

class _GuidedTourModalState extends State<GuidedTourModal> {
  int _step = 0;

  final List<Map<String, dynamic>> _tourSteps = [
    {
      'title': 'Welcome to Skill Evidence Passport',
      'icon': Icons.verified_user,
      'color': Color(0xFF6366F1),
      'desc': 'A next-generation platform for students, faculty verifiers, recruiters, and administrators. Backed by NLP AI evaluation, weighted rubrics, and cryptographic audit ledgers.',
    },
    {
      'title': '1. Student Persona: Upload & Pre-Screen Evidence',
      'icon': Icons.school,
      'color': Color(0xFF6366F1),
      'desc': 'Submit code repositories, technical PDFs, certificates, and live deployments. The real-time AI NLP engine evaluates keyword density and technical action verbs instantly.',
    },
    {
      'title': '2. Faculty Verifier: Rubric-Based Assessment',
      'icon': Icons.fact_check,
      'color': Color(0xFF10B981),
      'desc': 'Faculty reviewers assess submissions in a split-pane review workspace with rubric sliders and AI advisory recommendations with full override justification logging.',
    },
    {
      'title': '3. Recruiter: Skill Match & Radar Benchmark',
      'icon': Icons.business_center,
      'color': Color(0xFF0EA5E9),
      'desc': 'Discover top talent, compare candidate multi-axis radar charts against job benchmark roles, and export verified shortlists.',
    },
    {
      'title': '4. Administrator: Cryptographic Ledger & Telemetry',
      'icon': Icons.admin_panel_settings,
      'color': Color(0xFFF59E0B),
      'desc': 'Inspect SHA-256 hash-chain audit ledgers, test 1-click cryptographic integrity verification, and monitor real-time system throughput and latency.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final cur = _tourSteps[_step];
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = min(screenWidth * 0.92, 520.0);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: dialogWidth,
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (cur['color'] as Color).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(cur['icon'] as IconData, size: 32, color: cur['color'] as Color),
            ),
            const SizedBox(height: 14),
            Text(
              cur['title'] as String,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              cur['desc'] as String,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_tourSteps.length, (i) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _step == i ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _step == i ? const Color(0xFF6366F1) : const Color(0xFF475569),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_step > 0)
                  TextButton(
                    onPressed: () => setState(() => _step--),
                    child: const Text('Previous'),
                  )
                else
                  const SizedBox(width: 60),
                ElevatedButton(
                  onPressed: () {
                    if (_step < _tourSteps.length - 1) {
                      setState(() => _step++);
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(_step < _tourSteps.length - 1 ? 'Next' : 'Get Started'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
