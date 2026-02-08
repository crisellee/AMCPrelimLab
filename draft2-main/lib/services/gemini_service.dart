import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class GeminiService {
  // TODO: Replace with your actual API key.
  // For more information, see https://ai.google.dev/tutorials/get_started_dart
  static const String apiKey = '';
  static const String apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static List<Map<String, dynamic>> _formatMessages(List<ChatMessage> messages) {
    return messages.map((msg) {
      List<Map<String, dynamic>> parts = [];
      if (msg.text.isNotEmpty) {
        parts.add({'text': msg.text});
      }
      if (msg.imageData != null) {
        parts.add({
          'inlineData': {
            'mimeType': 'image/jpeg',
            'data': msg.imageData,
          }
        });
      }
      return {
        'role': msg.role,
        'parts': parts,
      };
    }).where((msg) => (msg['parts'] as List).isNotEmpty).toList();
  }

  static Future<String> sendMultiTurnMessage(
    List<ChatMessage> conversationHistory, {
    String? persona,
  }) async {
    if (apiKey == 'YOUR_API_KEY_HERE') {
      return 'Error: Please provide your API key in gemini_service.dart';
    }
    if (conversationHistory.isEmpty) {
      return 'Error: Conversation history cannot be empty.';
    }

    final List<ChatMessage> fullHistory = [
      if (persona != null && persona.isNotEmpty)
        ChatMessage(
          role: 'user',
          text:
              'SYSTEM_INSTRUCTION: You are an AI assistant. Your persona is *strictly* limited to: $persona. Do not answer any questions or engage in any conversation outside of this persona. If a question is outside your scope, you must state that it is outside your scope and cannot answer. You must reply in the same language as the last user input. For example, if the user writes in Tagalog, you must reply in Tagalog.',
          timestamp: DateTime.now(),
        ),
      ...conversationHistory,
    ];

    final body = {
      'contents': _formatMessages(fullHistory),
      'generationConfig': {
        'temperature': 0.7,
        'topK': 1,
        'topP': 1,
        'maxOutputTokens': 2048,
      }
    };

    try {
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['promptFeedback'] != null && data['promptFeedback']['blockReason'] != null) {
          return 'Error: The prompt was blocked. Reason: ${data['promptFeedback']['blockReason']}';
        }

        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final candidate = data['candidates'][0];
          if (candidate['content'] != null &&
              candidate['content']['parts'] != null &&
              candidate['content']['parts'].isNotEmpty &&
              candidate['content']['parts'][0]['text'] != null) {
            return candidate['content']['parts'][0]['text'];
          } else {
            return 'AI returned empty content. Finish Reason: ${candidate['finishReason']}';
          }
        } else {
          return 'AI returned no candidates.';
        }
      } else {
        final errorData = jsonDecode(response.body);
        return 'Error from AI Service: ${errorData['error']?['message'] ?? 'Unknown API error'}';
      }
    } catch (e) {
      return 'Network Error: Could not connect to Gemini service.';
    }
  }
}
