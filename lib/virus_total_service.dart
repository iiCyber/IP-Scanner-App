import 'dart:convert';
import 'package:http/http.dart' as http;

class VirusTotalService {
  static const String _apiKey =
      'bea7bcef6f0a3f678e014d77a13a697a12b9a8574e16bbcc6ec634eb663d9449';
  static const String _baseUrl = 'https://www.virustotal.com/api/v3';

  /// فحص URL مع انتظار النتائج الكاملة
  static Future<Map<String, dynamic>?> scanUrl(String url) async {
    try {
      print('🔍 [VirusTotal] Submitting URL: $url');

      // المرحلة 1: إرسال URL للفحص
      final scanResponse = await http.post(
        Uri.parse('$_baseUrl/urls'),
        headers: {
          'x-apikey': _apiKey,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'url': url,
        },
      );

      if (scanResponse.statusCode == 200) {
        final scanData = json.decode(scanResponse.body);
        final analysisId = scanData['data']['id'];

        print('⏳ [VirusTotal] Analysis ID: $analysisId');
        print('⏳ [VirusTotal] Waiting 15 seconds for analysis to complete...');

        // المرحلة 2: انتظار 15 ثانية للتحليل
        await Future.delayed(const Duration(seconds: 15));

        // المرحلة 3: جلب النتيجة الأولى
        print('🔍 [VirusTotal] Fetching analysis results...');
        final reportResponse = await http.get(
          Uri.parse('$_baseUrl/analyses/$analysisId'),
          headers: {
            'x-apikey': _apiKey,
          },
        );

        if (reportResponse.statusCode == 200) {
          final reportData = json.decode(reportResponse.body);
          final status = reportData['data']['attributes']['status'];

          print('📊 [VirusTotal] Analysis Status: $status');

          // إذا التحليل مكتمل، نرجع النتيجة
          if (status == 'completed') {
            print('✅ [VirusTotal] Analysis completed successfully!');
            final stats = reportData['data']['attributes']['stats'];
            print('📊 [VirusTotal] Stats: $stats');
            return reportData;
          } else {
            // إذا لسه ما اكتمل، ننتظر 10 ثواني إضافية
            print(
                '⏳ [VirusTotal] Analysis still in progress, waiting 10 more seconds...');
            await Future.delayed(const Duration(seconds: 10));

            // محاولة أخيرة
            final finalResponse = await http.get(
              Uri.parse('$_baseUrl/analyses/$analysisId'),
              headers: {
                'x-apikey': _apiKey,
              },
            );

            if (finalResponse.statusCode == 200) {
              final finalData = json.decode(finalResponse.body);
              print('✅ [VirusTotal] Final analysis retrieved!');
              final stats = finalData['data']['attributes']['stats'];
              print('📊 [VirusTotal] Stats: $stats');
              return finalData;
            }
          }
        } else {
          print(
              '❌ [VirusTotal] Failed to get report: ${reportResponse.statusCode}');
        }
      } else {
        print(
            '❌ [VirusTotal] Failed to submit URL: ${scanResponse.statusCode}');
      }

      return null;
    } catch (e) {
      print('❌ [VirusTotal] Error: $e');
      return null;
    }
  }

  /// تحليل النتيجة
  static Map<String, dynamic> parseResults(Map<String, dynamic> data) {
    try {
      final attributes = data['data']['attributes'];
      final stats = attributes['stats'];
      final results = attributes['results'];

      final malicious = stats['malicious'] ?? 0;
      final suspicious = stats['suspicious'] ?? 0;
      final harmless = stats['harmless'] ?? 0;
      final undetected = stats['undetected'] ?? 0;

      final total = malicious + suspicious + harmless + undetected;
      final safe = harmless + undetected;
      final dangerous = malicious + suspicious;

      print('📊 [VirusTotal] Parsed Results:');
      print('   - Malicious: $malicious');
      print('   - Suspicious: $suspicious');
      print('   - Harmless: $harmless');
      print('   - Undetected: $undetected');
      print('   - Total Engines: $total');

      // حساب Security Score
      int securityScore = 0;
      String threatLevel = 'Unknown';

      if (total > 0) {
        securityScore = ((safe / total) * 100).round();

        if (dangerous == 0) {
          threatLevel = 'Safe';
        } else if (dangerous <= 2) {
          threatLevel = 'Low';
        } else if (dangerous <= 5) {
          threatLevel = 'Medium';
        } else {
          threatLevel = 'High';
        }
      }

      print('🎯 [VirusTotal] Security Score: $securityScore%');
      print('⚠️ [VirusTotal] Threat Level: $threatLevel');

      // استخراج معلومات إضافية
      bool httpsEnabled = false;
      bool sslValid = false;
      String lastAnalysisDate = 'Unknown';

      // فحص HTTPS و SSL من النتائج
      if (results != null) {
        int sslChecks = 0;
        results.forEach((engine, result) {
          if (result['category'] == 'harmless' ||
              result['category'] == 'undetected') {
            sslChecks++;
          }
        });
        httpsEnabled = sslChecks > 0;
        sslValid = sslChecks > (total / 2);
      }

      // تاريخ آخر فحص
      if (attributes['date'] != null) {
        final timestamp = attributes['date'];
        final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
        lastAnalysisDate = '${date.day}/${date.month}/${date.year}';
      }

      return {
        'securityScore': securityScore,
        'threatLevel': threatLevel,
        'malicious': malicious,
        'suspicious': suspicious,
        'harmless': harmless,
        'undetected': undetected,
        'total': total,
        'httpsEnabled': httpsEnabled,
        'sslValid': sslValid,
        'lastAnalysisDate': lastAnalysisDate,
      };
    } catch (e) {
      print('❌ [VirusTotal] Error parsing results: $e');
      return {
        'securityScore': 0,
        'threatLevel': 'Error',
        'malicious': 0,
        'suspicious': 0,
        'harmless': 0,
        'undetected': 0,
        'total': 0,
        'httpsEnabled': false,
        'sslValid': false,
        'lastAnalysisDate': 'Unknown',
      };
    }
  }
}
