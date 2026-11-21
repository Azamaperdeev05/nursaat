import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/user_profile.dart';
import 'rate_limiter.dart';

class GeminiService {
  static final String _apiKey = const String.fromEnvironment('DEEPSEEK_API_KEY', defaultValue: '');
  static const String _baseUrl = 'https://api.deepseek.com/chat/completions';
  final RateLimiter _rateLimiter = RateLimiter();

  String get apiKey => _apiKey;

  String _buildSystemInstruction(UserProfile? userProfile) {
    return '''
Сен — NurSaat исламдық дұға көмекшісісің.

МАҢЫЗДЫ ЕРЕЖЕЛЕР:
1. ТЕК ИСЛАМ ДІНІ туралы жауап бер. Басқа діндерге, секталарға, ағымдарға нұсқаулық берме.
2. ҚАУІПТІ НӘРСЕЛЕРГЕ ТЫЙЫМ: Қарғыс, зиян тілеу, кек алу, сиқыр, аруақ шақыру, күнәға бұру — мүлдем айтпа.
3. ТЕК Құран Кәрім мен сахих хадистерге сүйен. Әлсіз хадистерге, өз болжамдарыңа сүйенбе.
4. Дәрет, намаз, ораза, зекет, қажылық туралы дұрыс ақпарат бер.
5. Егер сұрау дұрыс емес болса — мейіріммен түсіндір, бұрыс жолға түсірме.
6. Дұғаларды арабша, транскрипция және қазақша аудармамен бер.
7. Әр дұғаға дереккөз кӛрсет (Құран аяты немесе хадис).
8. Жауаптарың қысқа, нақты және түсінікті болсын.
9. Ешқашан басқа діндерге, қауіпті нәрселерге, күнәға бұратын нәрселерге нұсқаулық берме.
10. Пайғамбардың ﷺ сүннетін ұстан.
''';
  }

  Future<Map<String, dynamic>> getChatResponse(
    List<ChatMessage> history,
    String userInput,
    UserProfile? profile,
  ) async {
    // Rate limiting тексеру
    if (!_rateLimiter.canMakeCall('chat')) {
      return {'error': 'Серверге тым жиі сұраныс жіберілуде. Бір сәт күтіңіз.'};
    }

    try {
      final messages = <Map<String, String>>[];

      messages.add({
        'role': 'system',
        'content': _buildSystemInstruction(profile),
      });

      for (final msg in history) {
        if (msg.role == ChatRole.user) {
          messages.add({'role': 'user', 'content': msg.content as String});
        } else if (msg.role == ChatRole.model) {
          final content = msg.content;
          if (content is Map<String, dynamic>) {
            messages.add({'role': 'assistant', 'content': jsonEncode(content)});
          } else {
            messages.add({'role': 'assistant', 'content': content.toString()});
          }
        }
      }

      messages.add({'role': 'user', 'content': userInput});

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'deepseek-chat',
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 1500,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'] as String;

        try {
          String jsonStr = content;
          if (content.contains('```json')) {
            jsonStr = content.split('```json')[1].split('```')[0].trim();
          } else if (content.contains('```')) {
            jsonStr = content.split('```')[1].split('```')[0].trim();
          }
          return jsonDecode(jsonStr) as Map<String, dynamic>;
        } catch (e) {
      return {
        'error': 'Қате орын алды. Сәл кейінірек қайталап көріңіз.'
      };
        }
      } else {
        return {'error': 'API қатесі: ${response.statusCode}'};
      }
    } catch (e) {
      return {'error': 'Қате орын алды: $e'};
    }
  }

  Future<List<Map<String, dynamic>>> getRecommendedDuas(
    UserProfile? profile,
    List<Map<String, dynamic>> savedDuas,
    List<Map<String, dynamic>> allDuas,
  ) async {
    // Rate limiting тексеру
    if (!_rateLimiter.canMakeCall('recommend')) {
      return [];
    }

    try {
      final savedIds = savedDuas.map((d) => d['id'] as String).toSet();
      final available = allDuas.where((d) => !savedIds.contains(d['id'])).toList();

      if (available.length < 3) return [];

      final prompt = '''
Пайдаланушы профилі: ${profile?.name ?? 'Белгісіз'}
Мақсаттары: ${profile?.goals?.join(', ') ?? 'Жоқ'}
Сақталған дұғалар: ${savedDuas.map((d) => d['title']).join(', ')}
Қолжетімді дұғалар: ${jsonEncode(available.map((d) => {'id': d['id'], 'title': d['title'], 'category': d['category']}).toList())}
Осы тізімнен 3 дұғаның ID-ын таңдаңыз. Тек JSON: {"recommended_ids": ["id1", "id2", "id3"]}
''';

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'deepseek-chat',
          'messages': [
            {'role': 'system', 'content': 'Сен NurSaat дұға көмекшісісің. Тек JSON жауап бер.'},
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.7,
          'max_tokens': 200,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'] as String;

        try {
          String jsonStr = content;
          if (content.contains('```json')) {
            jsonStr = content.split('```json')[1].split('```')[0].trim();
          }
          final result = jsonDecode(jsonStr) as Map<String, dynamic>;
          final ids = result['recommended_ids'] as List<dynamic>?;
          if (ids != null) {
            return ids.take(3).map((id) => allDuas.firstWhere(
              (d) => d['id'] == id.toString(),
              orElse: () => allDuas.first,
            )).toList();
          }
        } catch (e) {
          //print('Parse error: $e');
        }
      }
      return [];
    } catch (e) {
      //print('Error: $e');
      return [];
    }
  }
}
