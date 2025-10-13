import 'dart:convert';
import 'package:http/http.dart' as http;

class LMStudioService {
  static const String baseUrl = 'http://localhost:1234/v1';

  // Stream response word by word
  Stream<String> sendMessageStream(List<Map<String, String>> messages) async* {
    try {
      final request = http.Request(
        'POST',
        Uri.parse('$baseUrl/chat/completions'),
      );
      
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        'model': 'qwen2.5-0.5b-instruct',
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': -1,
        'stream': true,
      });

      final client = http.Client();
      final response = await client.send(request);

      if (response.statusCode == 200) {
        await for (var chunk in response.stream.transform(utf8.decoder)) {
          final lines = chunk.split('\n');
          for (var line in lines) {
            if (line.startsWith('data: ')) {
              final data = line.substring(6);
              if (data.trim() == '[DONE]') continue;
              
              try {
                final json = jsonDecode(data);
                final content = json['choices'][0]['delta']['content'];
                if (content != null) {
                  yield content as String;
                }
              } catch (e) {
                // Skip malformed JSON
              }
            }
          }
        }
      } else {
        throw Exception('Failed to get response: ${response.statusCode}');
      }
      
      client.close();
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Generate a title for the chat based on first message
  Future<String> generateChatTitle(String firstMessage) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'qwen2.5-0.5b-instruct',
          'messages': [
            {
              'role': 'system',
              'content': 'Generate a short, concise title (3-5 words) for a chat that starts with the following message. Only respond with the title, nothing else.'
            },
            {
              'role': 'user',
              'content': firstMessage,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 20,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String title = data['choices'][0]['message']['content'].trim();
        // Remove quotes if present
        title = title.replaceAll('"', '').replaceAll("'", '');
        return title;
      } else {
        return 'New Chat';
      }
    } catch (e) {
      return 'New Chat';
    }
  }
}