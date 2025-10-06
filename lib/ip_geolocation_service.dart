import 'dart:convert';
import 'package:http/http.dart' as http;

class IpGeolocationService {
  static Future<Map<String, dynamic>?> getLocationData(String target) async {
    try {
      print('🌍 [Geolocation] Checking: $target');

      String? ip = _extractIp(target);
      bool isDirectIp = ip != null;

      if (ip == null) {
        ip = await _resolveUrlToIp(target);
        if (ip == null) return null;
      }

      print('🌍 [Geolocation] Resolved IP: $ip');

      final response = await http.get(
        Uri.parse('http://ip-api.com/json/$ip'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          print(
              '✅ [Geolocation] Country: ${data['country']} (${data['countryCode']})');

          return {
            'ip': ip,
            'isDirectIp': isDirectIp,
            'country': data['country'],
            'countryCode': data['countryCode'],
            'flag': _getFlagEmoji(data['countryCode']),
            'city': data['city'],
            'isp': data['isp'],
          };
        }
      }
    } catch (e) {
      print('❌ [Geolocation] Error: $e');
    }
    return null;
  }

  static Future<String?> _resolveUrlToIp(String url) async {
    try {
      String cleanUrl = url.replaceAll(RegExp(r'https?://'), '');
      cleanUrl = cleanUrl.split('/').first;

      print('🔍 [DNS] Resolving: $cleanUrl');

      // استخدام API خارجي للـ DNS Resolution
      final response = await http.get(
        Uri.parse('https://dns.google/resolve?name=$cleanUrl&type=A'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['Answer'] != null && data['Answer'].isNotEmpty) {
          final ip = data['Answer'][0]['data'];
          print('✅ [DNS] Resolved to: $ip');
          return ip;
        }
      }

      print('❌ [DNS] Resolution failed');
    } catch (e) {
      print('❌ [DNS] Lookup failed: $e');
    }
    return null;
  }

  static String? _extractIp(String target) {
    final ipPattern = RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$');
    if (ipPattern.hasMatch(target)) {
      return target;
    }
    return null;
  }

  static String _getFlagEmoji(String countryCode) {
    if (countryCode.length != 2) return '';

    return String.fromCharCode(countryCode.codeUnitAt(0) + 127397) +
        String.fromCharCode(countryCode.codeUnitAt(1) + 127397);
  }
}
