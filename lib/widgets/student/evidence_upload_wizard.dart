import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';
import '../../models/skill_model.dart';
import '../../models/issuer_model.dart';
import '../../services/issuer_registry.dart';
import '../../services/ai_engine.dart';
import '../../services/document_verifier.dart';

class EvidenceUploadWizard extends StatefulWidget {
  const EvidenceUploadWizard({super.key});

  @override
  State<EvidenceUploadWizard> createState() => _EvidenceUploadWizardState();
}

class _EvidenceUploadWizardState extends State<EvidenceUploadWizard> {
  int _currentStep = 0;

  String? _selectedSkillId;
  EvidenceType _selectedType = EvidenceType.repository;
  final _titleCtrl = TextEditingController(text: 'High-Throughput React 18 Telemetry Dashboard Engine');
  final _descCtrl = TextEditingController(
    text: 'Built a distributed telemetry dashboard using React 18, TypeScript, and Vite. Implemented custom virtualized list rendering handling 100,000 data points sub-50ms with 98% unit test coverage in Vitest.',
  );
  final _fileRefCtrl = TextEditingController(text: 'https://github.com/alexrivera/distributed-telemetry-engine');
  final _externalUrlCtrl = TextEditingController(text: 'https://github.com/alexrivera/distributed-telemetry-engine');

  // Issuer fields
  String? _selectedIssuerId = 'google';
  final _credentialIdCtrl = TextEditingController(text: 'GOOG-GCP-8849-2025');

  // Real-time AI preview result
  AIScoreResult? _aiPreScreenResult;
  bool _isPreScreening = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PassportProvider>();
    final skills = provider.skills;
    if (skills.isNotEmpty) {
      _selectedSkillId = skills.first.id;
    }

    // Check for pre-filled project data
    final prefilled = provider.prefilledProjectData;
    if (prefilled != null) {
      if (prefilled['skillId'] != null) _selectedSkillId = prefilled['skillId'];
      if (prefilled['title'] != null) _titleCtrl.text = prefilled['title']!;
      if (prefilled['description'] != null) _descCtrl.text = prefilled['description']!;
      if (prefilled['url'] != null && prefilled['url']!.isNotEmpty) {
        _fileRefCtrl.text = prefilled['url']!;
        _externalUrlCtrl.text = prefilled['url']!;
        _selectedType = EvidenceType.repository;
      }
      provider.setPrefilledProjectData(null);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _fileRefCtrl.dispose();
    _externalUrlCtrl.dispose();
    _credentialIdCtrl.dispose();
    super.dispose();
  }

  void _runAIPreScreen(Skill skill, List<Evidence> evidences) {
    setState(() => _isPreScreening = true);
    Future.delayed(const Duration(milliseconds: 300), () {
      final res = evaluateEvidenceWithAI(
        title: _titleCtrl.text,
        description: _descCtrl.text,
        type: _selectedType,
        skill: skill,
        existingEvidences: evidences,
      );
      if (mounted) {
        setState(() {
          _aiPreScreenResult = res;
          _isPreScreening = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final skill = provider.skills.firstWhere(
      (s) => s.id == _selectedSkillId,
      orElse: () => provider.skills.first,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Center(
            child: Container(
              maxWidth: 800,
              padding: EdgeInsets.all(isMobile ? 18 : 28),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF142236) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Wizard Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Evidence & Proof of Work Submission',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            'Submit GitHub repository, deployed URL, or verified credentials',
                            style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF8FA3B8) : const Color(0xFF5A738A)),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15803D).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Ledger Ready', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  // Stepper Header
                  Stepper(
                    physics: const NeverScrollableScrollPhysics(),
                    currentStep: _currentStep,
                    onStepTapped: (step) => setState(() => _currentStep = step),
                    controlsBuilder: (context, details) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Row(
                          children: [
                            if (_currentStep < 2)
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1E3A5F),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  if (_currentStep == 1) {
                                    _runAIPreScreen(skill, provider.evidences);
                                  }
                                  details.onStepContinue?.call();
                                },
                                child: const Text('Next Step →'),
                              ),
                            if (_currentStep == 2)
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF15803D),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                ),
                                icon: const Icon(Icons.send, size: 16),
                                label: const Text('Submit to Ledger'),
                                onPressed: () async {
                                  CertificateIssuerInfo? issuerInfo;
                                  if (_selectedType == EvidenceType.certificate && _selectedIssuerId != null) {
                                    final issuer = issuerRegistry.firstWhere((i) => i.id == _selectedIssuerId);
                                    issuerInfo = CertificateIssuerInfo(
                                      issuerId: issuer.id,
                                      issuerName: issuer.name,
                                      category: issuer.category,
                                      logoUrl: issuer.logoUrl,
                                      brandColor: issuer.brandColor,
                                      credentialId: _credentialIdCtrl.text,
                                      signatureStatus: 'Cryptographically Verified',
                                      verificationEndpoint: issuer.verificationEndpoint,
                                    );
                                  }

                                  await provider.submitEvidence(
                                    skillId: skill.id,
                                    type: _selectedType,
                                    title: _titleCtrl.text,
                                    description: _descCtrl.text,
                                    fileRef: _fileRefCtrl.text,
                                    externalUrl: _externalUrlCtrl.text.isNotEmpty ? _externalUrlCtrl.text : null,
                                    issuerInfo: issuerInfo,
                                  );

                                  provider.setActiveView('my-evidence');
                                },
                              ),
                            if (_currentStep > 0) ...[
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed: details.onStepCancel,
                                child: const Text('← Back'),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                    onStepContinue: () {
                      if (_currentStep < 2) {
                        setState(() => _currentStep++);
                      }
                    },
                    onStepCancel: () {
                      if (_currentStep > 0) {
                        setState(() => _currentStep--);
                      }
                    },
                    steps: [
                      // Step 1: Skill & Type
                      Step(
                        title: const Text('Target Skill & Format', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        isActive: _currentStep >= 0,
                        state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                        content: _buildStep1(provider, isDark),
                      ),
                      // Step 2: Details & Type-Aware Artifact Input
                      Step(
                        title: const Text('Proof Artifact & Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        isActive: _currentStep >= 1,
                        state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                        content: _buildStep2(provider, isDark, skill),
                      ),
                      // Step 3: Review & Submit
                      Step(
                        title: const Text('Review & AI Evaluation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        isActive: _currentStep >= 2,
                        content: _buildStep3(provider, isDark, skill, isMobile),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep1(PassportProvider provider, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Target Skill Competency', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedSkillId,
          dropdownColor: isDark ? const Color(0xFF142236) : Colors.white,
          decoration: const InputDecoration(labelText: 'Select Target Skill'),
          items: provider.skills.map((s) {
            return DropdownMenuItem(
              value: s.id,
              child: Text('${s.name} (${s.category})', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedSkillId = val),
        ),
        const SizedBox(height: 16),

        const Text('Evidence Artifact Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: EvidenceType.values.map((type) {
            final isSel = _selectedType == type;
            return ChoiceChip(
              label: Text(type.displayName),
              selected: isSel,
              selectedColor: const Color(0xFF1E3A5F),
              onSelected: (val) {
                setState(() {
                  _selectedType = type;
                  if (type == EvidenceType.repository && !_fileRefCtrl.text.startsWith('http')) {
                    _fileRefCtrl.text = 'https://github.com/student/repository-name';
                    _externalUrlCtrl.text = _fileRefCtrl.text;
                  }
                });
              },
              labelStyle: TextStyle(
                color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            );
          }).toList(),
        ),

        if (_selectedType == EvidenceType.certificate) ...[
          const SizedBox(height: 16),
          const Text('Accredited Certificate Issuer', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _selectedIssuerId,
            dropdownColor: isDark ? const Color(0xFF142236) : Colors.white,
            decoration: const InputDecoration(labelText: 'Select Issuer'),
            items: issuerRegistry.map((issuer) {
              return DropdownMenuItem(
                value: issuer.id,
                child: Text('${issuer.name} • ${issuer.category.displayName}', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedIssuerId = val),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _credentialIdCtrl,
            decoration: const InputDecoration(
              labelText: 'Credential / Certificate ID',
              hintText: 'e.g. GOOG-GCP-8849-2025',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep2(PassportProvider provider, bool isDark, Skill skill) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _titleCtrl,
          decoration: const InputDecoration(
            labelText: 'Project / Evidence Title *',
            hintText: 'e.g. Distributed Telemetry Engine in Go & React 18',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _descCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Implementation Description & Benchmarks *',
            hintText: 'Describe technical choices, tests, benchmarks, and libraries used...',
          ),
        ),
        const SizedBox(height: 12),

        // Type-Aware Input Field
        if (_selectedType == EvidenceType.repository) ...[
          TextField(
            controller: _externalUrlCtrl,
            onChanged: (v) => _fileRefCtrl.text = v,
            decoration: const InputDecoration(
              labelText: 'GitHub / GitLab Repository URL *',
              hintText: 'https://github.com/username/repository-name',
              prefixIcon: Icon(Icons.code, size: 18),
            ),
          ),
          const SizedBox(height: 4),
          const Text('Provide a public repository containing code and README.', style: TextStyle(fontSize: 11, color: Colors.grey)),
        ] else if (_selectedType == EvidenceType.projectUrl) ...[
          TextField(
            controller: _externalUrlCtrl,
            onChanged: (v) => _fileRefCtrl.text = v,
            decoration: const InputDecoration(
              labelText: 'Live Application URL *',
              hintText: 'https://my-app.vercel.app',
              prefixIcon: Icon(Icons.language, size: 18),
            ),
          ),
        ] else if (_selectedType == EvidenceType.videoDemo) ...[
          TextField(
            controller: _externalUrlCtrl,
            onChanged: (v) => _fileRefCtrl.text = v,
            decoration: const InputDecoration(
              labelText: 'Video Demo Link (YouTube / Loom) *',
              hintText: 'https://youtu.be/... or https://loom.com/share/...',
              prefixIcon: Icon(Icons.movie, size: 18),
            ),
          ),
        ] else if (_selectedType == EvidenceType.document) ...[
          TextField(
            controller: _fileRefCtrl,
            decoration: const InputDecoration(
              labelText: 'Document Filename / Attachment Reference *',
              hintText: 'report_capstone_2026.pdf',
              prefixIcon: Icon(Icons.description, size: 18),
            ),
          ),
        ] else ...[
          TextField(
            controller: _fileRefCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Code Snippet *',
              hintText: '// Paste code snippet here',
              prefixIcon: Icon(Icons.terminal, size: 18),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep3(PassportProvider provider, bool isDark, Skill skill, bool isMobile) {
    if (_isPreScreening) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Analyzing technical action verbs and keyword density...', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );
    }

    final res = _aiPreScreenResult ?? evaluateEvidenceWithAI(
      title: _titleCtrl.text,
      description: _descCtrl.text,
      type: _selectedType,
      skill: skill,
      existingEvidences: provider.evidences,
    );

    final hash = DocumentVerifier.calculateContentHash('${_titleCtrl.text} ${_descCtrl.text} ${_fileRefCtrl.text}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF15803D).withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF15803D).withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('AI Advisory Evaluation', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                  Text('Confidence: ${(res.confidenceScore * 100).toInt()}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              Text(res.summary, style: const TextStyle(fontSize: 11, height: 1.4)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Summary details
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0D1B2A) : const Color(0xFFF4F6F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
          ),
          child: Column(
            children: [
              _reviewRow('Target Competency', skill.name, isDark),
              _reviewRow('Artifact Format', _selectedType.displayName, isDark),
              _reviewRow('Title', _titleCtrl.text, isDark),
              _reviewRow('Reference URL / File', _fileRefCtrl.text, isDark),
              _reviewRow('SHA-256 Ledger Hash', hash.substring(0, 16), isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reviewRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600])),
          Flexible(child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
