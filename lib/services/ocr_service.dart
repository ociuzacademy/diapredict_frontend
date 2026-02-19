import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class OCRService {
  final String _baseUrl = ApiConfig.baseUrl;

  Future<Map<String, dynamic>?> uploadBloodReport(File imageFile) async {
    final prefs = await SharedPreferences.getInstance();
    final authToken = prefs.getString('access_token');
    
    // Using ApiConfig.baseUrl + ocrReport for consistency
    // Note: The user provided http://127.0.0.1:8000/api/user/ocr/report/
    // but the app is configured to use a Dev Tunnel via ApiConfig.
    final url = Uri.parse('$_baseUrl${ApiConfig.ocrReport}');

    try {
      var request = http.MultipartRequest('POST', url);
      
      // Add Authentication Header
      if (authToken != null) {
        request.headers.addAll({
          'Authorization': 'Bearer $authToken',
          'ngrok-skip-browser-warning': 'true',
          'X-Tunnel-Skip-Anti-Phishing-Page': '1',
        });
      }

      // Add the image file
      request.files.add(await http.MultipartFile.fromPath(
        'report_image', 
        imageFile.path,
        contentType: MediaType('image', 'jpeg'), // Adjust based on file type
      ));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        print('OCR API RESPONSE: ${response.body}'); // CRITICAL DEBUG LOG
        print('Extracted Values: ${result['data']['values']}');
        return result['data'];
      } else {
        print('Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception during OCR: $e');
      return null;
    }
  }
}
