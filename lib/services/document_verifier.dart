import 'dart:convert';
import 'package:crypto/crypto.dart';

class VerificationResult {
  final bool isValid;
  final String contentHash;
  final String? errorMessage;

  const VerificationResult({
    required this.isValid,
    required this.contentHash,
    this.errorMessage,
  });
}

class DocumentVerifier {
  static String calculateContentHash(String content) {
    final bytes = utf8.encode(content);
    return sha256.convert(bytes).toString();
  }

  static VerificationResult verifyUrl(String url) {
    final clean = url.trim();
    if (clean.isEmpty) {
      return const VerificationResult(
        isValid: false,
        contentHash: '',
        errorMessage: 'URL cannot be empty.',
      );
    }

    final uri = Uri.tryParse(clean);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return const VerificationResult(
        isValid: false,
        contentHash: '',
        errorMessage: 'Please enter a valid URL (e.g. https://github.com/username/project).',
      );
    }

    final hash = calculateContentHash(clean);
    return VerificationResult(
      isValid: true,
      contentHash: hash,
    );
  }

  static VerificationResult verifyFile({
    required String fileName,
    required int fileSizeBytes,
    required List<int> fileBytes,
  }) {
    if (fileSizeBytes > 25 * 1024 * 1024) {
      return const VerificationResult(
        isValid: false,
        contentHash: '',
        errorMessage: 'File size exceeds maximum allowed limit of 25MB.',
      );
    }

    final hash = sha256.convert(fileBytes).toString();
    return VerificationResult(
      isValid: true,
      contentHash: hash,
    );
  }
}
