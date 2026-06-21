import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/project.dart';

class AiDataSource {
  static const _openAiKeyKey = 'openai_api_key';
  static const _openAiEndpointKey = 'openai_endpoint';
  static const _openAiModelKey = 'openai_model';

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_openAiKeyKey);
  }

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openAiKeyKey, key);
  }

  Future<String?> getEndpoint() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_openAiEndpointKey);
  }

  Future<void> setEndpoint(String endpoint) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openAiEndpointKey, endpoint);
  }

  Future<String?> getModel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_openAiModelKey) ?? 'gpt-4';
  }

  Future<void> setModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openAiModelKey, model);
  }

  Future<ExtractedProjectInfo> extractProjectInfo(
    String content, {
    String? apiKey,
    String? endpoint,
    String? model,
  }) async {
    final key = apiKey ?? await getApiKey();
    final url = endpoint ?? await getEndpoint() ?? 'https://api.openai.com/v1/chat/completions';
    final selectedModel = model ?? await getModel();

    if (key == null || key.isEmpty) {
      throw Exception('OpenAI API key not configured');
    }

    final prompt = '''
Analyze the following content and extract project information. Return a JSON object with these fields:
- name: Project name (or "Unknown Project" if not clear)
- description: Brief description of the project (or empty string)
- stakeholders: Array of people names mentioned (or empty array)
- startDate: ISO date string if a start date is mentioned (or null)
- endDate: ISO date string if an end date or deadline is mentioned (or null)
- confidence: A number between 0 and 1 indicating how confident you are about this extraction

Content to analyze:
$content

Return ONLY the JSON object, no other text.
''';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $key',
      },
      body: json.encode({
        'model': selectedModel,
        'messages': [
          {
            'role': 'system',
            'content': 'You are a helpful assistant that extracts project information from text.',
          },
          {
            'role': 'user',
            'content': prompt,
          },
        ],
        'temperature': 0.3,
        'max_tokens': 500,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final content = data['choices']?[0]?['message']?['content'] as String? ?? '';

      // Parse the JSON response
      try {
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
        if (jsonMatch != null) {
          final jsonStr = jsonMatch.group(0)!;
          final jsonData = json.decode(jsonStr) as Map<String, dynamic>;

          return ExtractedProjectInfo(
            name: jsonData['name'] as String? ?? 'Unknown Project',
            description: jsonData['description'] as String? ?? '',
            stakeholders: (jsonData['stakeholders'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            startDate: jsonData['startDate'] != null
                ? DateTime.tryParse(jsonData['startDate'] as String)
                : null,
            endDate: jsonData['endDate'] != null
                ? DateTime.tryParse(jsonData['endDate'] as String)
                : null,
            confidence: (jsonData['confidence'] as num?)?.toDouble() ?? 0.0,
          );
        }
      } catch (e) {
        // Fall through to default
      }
    }

    // Return default if extraction fails
    return ExtractedProjectInfo(
      name: 'Unknown Project',
      confidence: 0.0,
    );
  }
}
