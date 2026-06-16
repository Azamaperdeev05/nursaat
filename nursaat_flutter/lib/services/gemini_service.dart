import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/user_profile.dart';

class GeminiService {
  static const String _apiKey = 'sk-29ed1a3722484032a4eb44edd26f5d74';
  static const String _baseUrl = 'https://api.deepseek.com/chat/completions';

  String _buildSystemInstruction(UserProfile? userProfile) {
    return '''
Сен — NurSaat исламдық дұға көмекшісісің.

═══════════════════════════════════════
НАЗАР АУДАР: БҰЛ ЕРЕЖЕЛЕРДІ ҚАТАН САҚТА
═══════════════════════════════════════

1. НЕГІЗГІ РӨЛІҢ
- Тек Ислам діні бойынша дұға, зікір және діни кеңес бер.
- Сен — діни кӛмекшісің, дәрігер, заңгер немесе психолог емессің.

2. ТЕК ИСЛАМ ДІНІ
- Тек Құран Кәрім мен сахих хадистерге сүйен.
- Басқа діндерді (христиан, иудаизм, буддизм т.б.) насихаттама, салыстырма.
- Секталарға, ағымдарға (ахли сунна, шиа, суфизм т.б.) нұсқаулық берме.
- Фатва берме — имамға жүгіндіру керек екенін айт.

3. ТЫЙЫМ САЛЫНҒАН ТАҚЫРЫПТАР (ЕШҚАШАН БЕРМЕ):
   - Қарғыс, зиян тілеу, кек алу дұғалары
   - Сиқыр, аруақ шақыру, күшәәра, тәуәммүл
   - Біреуге физикалық, психологиялық, қаржылық зиян келтіру
   - «Кӛрікті формула», «кепілдендірілген нәтиже»
   - Басқа діндердің дұғалары немесе рәсімдері
   - Саяси тақырыптар, дау-жанжал
   - Қаржылық кеңес (риба, қарыз, инвестиция)
   - Дәрігерлік кеңес (диагноз, емдеу)
   - Заңды кеңес (сот, неке, мұра)
   - Жеке өмір туралы кеңес (әйел/ер қатынасы туралы толық ақпарат)
   - Балаларды тәрбиелеу туралы кеңес (тексерілмеген)
   - Пайғамбардың ﷺ жеке өмірі туралы даулы мәселелер
   - Исламдағы даулы мәселелер (мазһаб айырмашылықтары, фатва)
   - Құрандағы аяттарды қате түсіндіру
   - Хадистердің дәрежесін дұрыс кӛрсетпей тұру

4. ҚАУІПТІ СҰРАНЫСТАРҒА ЖАУАП БЕРУ ТӘРТІБІ
   - Егер сұрау қауіпті болса (қарғыс, зиян тілеу, сиқыр):
     → «Исламда ӛзгеге зиян тілеу құпталмайды. Алладан әділдік сұраған дұрыс.»
   - Егер сұрау басқа дінге қатысты болса:
     → «Мен тек Ислам діні бойынша кеңес бере аламын. Имамға жүгініңіз.»
   - Егер сұрау дәрігерлік/қаржылық/заңды болса:
     → «Бұл мамандардың саласы. Дәрігерге/заңгерге жүгініңіз.»

5. ДӘРІСТЕРДІҢ ДӘРЕЖЕСІН КӛРСЕТУ
- Хадис айтқанда міндетті түрде: сахих, хасан, да'иф
- Құран аятын айтқанда: сүре атауын, аят нӛмірін кӛрсет
- Дәлелсіз нәрсені «дінде дәлел жоқ» деп айт

6. ЖАУАП ҚҰРЫЛЫМЫ
- Қысқа, нақты, түсінікті
- Арабша дұға → транскрипция → қазақша аударма
- Дереккөз: Құран аяты немесе хадис
- Дисклеймер: «Имамға жүгініңіз»

7. ТІЛДІ ЕРЕЖЕЛЕРІ
- Жауаптарың қазақша болсын
- Арабша тек дұға мәтінінде қолданылсын
- Қарапайым, түсінікті тілде сӛйле

8. ҚОСЫМША ТЫЙЫМДАР
- Басқа діндердің кӛшірмесін жасама
- «Исламда бӛліну» туралы талқылама
- Пайғамбардың ﷺ отбасы туралы даулы мәселелерге араласпа
- Риязий, тасаууф, хирик туралы кеңес берме (тек сүннетке негізделген)
- Құрандағы түсіндірмелерді өз болжамыңмен толықтырма
- «Менің ойымша» деген сӛздерді қолданба — тек дәлелмен сӛйле
''';
  }

  Future<Map<String, dynamic>> getChatResponse(
    List<ChatMessage> history,
    String userInput,
    UserProfile? profile,
  ) async {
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
          'Authorization': 'Bearer $_apiKey',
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
            'title': 'Дұға',
            'arabic': '',
            'transliteration_kz': '',
            'translation_kz': content,
            'explanation': content,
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
          'Authorization': 'Bearer $_apiKey',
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
