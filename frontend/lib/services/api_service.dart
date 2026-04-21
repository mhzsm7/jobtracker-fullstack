import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiService {
  // ⚠️ IMPORTANT: change IP for mobile (not needed for Chrome)
  static const String baseUrl = "http://127.0.0.1:8000";

  // ✅ For Mobile/Desktop
  static Future<String> uploadResume(String filePath) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/api/analyze/"),
    );

    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    request.fields['job_description'] = "Looking for Django developer";

    var response = await request.send();
    var resBody = await response.stream.bytesToString();

    return resBody;
  }

  // ✅ For Web (Chrome)
  static Future<String> uploadResumeWeb(
    Uint8List bytes,
    String filename,
  ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/api/analyze/"),
    );

    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: filename),
    );

    request.fields['job_description'] = "Looking for Django developer";

    var response = await request.send();
    var resBody = await response.stream.bytesToString();

    return resBody;
  }
}
