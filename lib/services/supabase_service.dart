import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/skill_model.dart';
import '../models/evidence_model.dart';
import '../models/audit_model.dart';

class SupabaseService {
  final String supabaseUrl;
  final String supabaseAnonKey;

  SupabaseService({
    this.supabaseUrl = 'https://oagkvgqevnblfvyxoyha.supabase.co',
    this.supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9hZ2t2Z3Fldm5ibGZ2eXhveWhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDAxNzAyOTAsImV4cCI6MjA1NTc0NjI5MH0.z0Vw0Xq0jE6y-e2n1z2n3_example_key_here',
  });

  Map<String, String> get _headers => {
        'apikey': supabaseAnonKey,
        'Authorization': 'Bearer $supabaseAnonKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  /// Fetch all users from Supabase
  Future<List<User>> fetchUsers() async {
    try {
      final url = Uri.parse('$supabaseUrl/rest/v1/users?select=*&order=created_at.asc');
      final res = await http.get(url, headers: _headers).timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((json) {
          return User(
            id: json['id'] ?? '',
            name: json['name'] ?? '',
            email: json['email'] ?? '',
            role: json['role'] ?? 'student',
            avatarUrl: json['avatar_url'] ?? '',
            department: json['department'],
            graduationYear: json['graduation_year'] as int?,
            bio: json['bio'],
            institution: json['institution'],
          );
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  /// Fetch all skills from Supabase
  Future<List<Skill>> fetchSkills() async {
    try {
      final url = Uri.parse('$supabaseUrl/rest/v1/skills?select=*&order=name.asc');
      final res = await http.get(url, headers: _headers).timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((json) {
          List<RubricCriterion> criteria = [];
          if (json['rubric_criteria'] != null) {
            final dynamic rc = json['rubric_criteria'];
            if (rc is List) {
              criteria = rc.map((c) => RubricCriterion.fromJson(c as Map<String, dynamic>)).toList();
            } else if (rc is String) {
              final List parsed = jsonDecode(rc);
              criteria = parsed.map((c) => RubricCriterion.fromJson(c as Map<String, dynamic>)).toList();
            }
          }
          return Skill(
            id: json['id'] ?? '',
            name: json['name'] ?? '',
            category: json['category'] ?? '',
            domain: json['domain'],
            taxonomyVersion: json['taxonomy_version'] ?? 1,
            description: json['description'] ?? '',
            icon: json['icon'] ?? 'code',
            rubricCriteria: criteria,
          );
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  /// Save new Evidence to Supabase
  Future<bool> saveEvidence(Evidence evidence) async {
    try {
      final url = Uri.parse('$supabaseUrl/rest/v1/evidence');
      final payload = {
        'id': evidence.id,
        'user_id': evidence.userId,
        'skill_id': evidence.skillId,
        'type': evidence.type,
        'title': evidence.title,
        'description': evidence.description,
        'file_ref': evidence.fileRef,
        'external_url': evidence.externalUrl,
        'status': evidence.status,
        'submitted_at': evidence.submittedAt.toIso8601String(),
        'updated_at': evidence.updatedAt.toIso8601String(),
        'content_hash': evidence.contentHash,
      };

      final res = await http
          .post(url, headers: _headers, body: jsonEncode(payload))
          .timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// Save verification decision
  Future<bool> saveVerification(VerificationDecision decision) async {
    try {
      final url = Uri.parse('$supabaseUrl/rest/v1/verifications');
      final payload = {
        'id': decision.id,
        'evidence_id': decision.evidenceId,
        'verifier_id': decision.verifierId,
        'verifier_name': decision.verifierName,
        'verifier_avatar': decision.verifierAvatar,
        'decision': decision.decision,
        'proficiency_level': decision.proficiencyLevel,
        'rubric_scores': decision.rubricScores,
        'total_score': decision.totalScore,
        'comments': decision.comments,
        'decided_at': decision.decidedAt.toIso8601String(),
      };

      final res = await http
          .post(url, headers: _headers, body: jsonEncode(payload))
          .timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// Save Audit Log to Supabase
  Future<bool> saveAuditLog(AuditLog log) async {
    try {
      final url = Uri.parse('$supabaseUrl/rest/v1/audit_logs');
      final payload = {
        'id': log.id,
        'actor_id': log.actorId,
        'actor_name': log.actorName,
        'actor_role': log.actorRole,
        'action': log.action,
        'entity_type': log.entityType,
        'entity_id': log.entityId,
        'payload_summary': log.payloadSummary,
        'timestamp': log.timestamp.toIso8601String(),
        'prev_hash': log.prevHash,
        'hash': log.hash,
      };

      final res = await http
          .post(url, headers: _headers, body: jsonEncode(payload))
          .timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
