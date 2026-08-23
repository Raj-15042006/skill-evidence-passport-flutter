import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String? baseUrl;
  final String? supabaseUrl;
  final String? supabaseAnonKey;

  ApiService({
    this.baseUrl = 'http://localhost:8000',
    this.supabaseUrl,
    this.supabaseAnonKey,
  });

  Future<Map<String, dynamic>?> checkHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }
}
