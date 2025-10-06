import 'dart:convert';
import 'package:http/http.dart' as http;

class GoogleSafeBrowsingService {
  static const String _apiKey = 'AIzaSyBvu-KeLHTIMVd-csYrKkCaw-XnZWOyOLQ';
  static const String _baseUrl =
      'https://safebrowsing.googleapis.com/v4/threatMatches:find';

  /// فحص URL باستخدام Google Safe Browsing API
  static Future<Map<String, dynamic>> checkUrl(String url) async {
    try {
      final requestBody = {
        "client": {
          "clientId": "cybersecurity-scanner",
          "clientVersion": "1.0.0"
        },
        "threatInfo": {
          "threatTypes": [
            "MALWARE",
            "SOCIAL_ENGINEERING",
            "UNWANTED_SOFTWARE",
            "POTENTIALLY_HARMFUL_APPLICATION"
          ],
          "platformTypes": ["ANY_PLATFORM"],
          "threatEntryTypes": ["URL"],
          "threatEntries": [
            {"url": url}
          ]
        }
      };

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // إذا فيه تهديدات
        if (data.containsKey('matches') && data['matches'] != null) {
          final matches = data['matches'] as List;

          return {
            'safe': false,
            'threatCount': matches.length,
            'threats': matches.map((match) {
              return {
                'threatType': match['threatType'],
                'platformType': match['platformType'],
                'threatEntryType': match['threatEntryType'],
              };
            }).toList(),
            'status': 'THREAT_DETECTED',
          };
        } else {
          // الموقع آمن
          return {
            'safe': true,
            'threatCount': 0,
            'threats': [],
            'status': 'SAFE',
          };
        }
      } else {
        return {
          'safe': null,
          'error': 'API Error: ${response.statusCode}',
          'status': 'ERROR',
        };
      }
    } catch (e) {
      return {
        'safe': null,
        'error': 'Exception: $e',
        'status': 'ERROR',
      };
    }
  }

  /// تحليل نوع التهديد
  static String getThreatDescription(String threatType) {
    switch (threatType) {
      case 'MALWARE':
        return 'Contains malicious software';
      case 'SOCIAL_ENGINEERING':
        return 'Phishing or deceptive content';
      case 'UNWANTED_SOFTWARE':
        return 'Unwanted or harmful software';
      case 'POTENTIALLY_HARMFUL_APPLICATION':
        return 'Potentially harmful application';
      default:
        return 'Unknown threat';
    }
  }
}
