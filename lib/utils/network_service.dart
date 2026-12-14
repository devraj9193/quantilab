import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'app_config.dart';
import 'logged_in_member_local_storage.dart';

class NetworkService {
  static final _prefs = AppConfig().preferences;

  static String? getHeaderToken() {
    if (_prefs != null) {
      final token = _prefs?.getString(
        LoggedInMemberLocalStorage.isToken,
      );

      if (token != null && token.isNotEmpty) {
        return "Bearer $token";
      }
    }

    return null;
  }

  /// =========================================================
  /// GET
  /// =========================================================

  static Future<dynamic> get(
    String url, {
    bool useToken = true,
  }) async {
    try {
      debugPrint("GET TOKEN: ${getHeaderToken()}");
      debugPrint("GET URL: $url");

      final token = getHeaderToken();

      final headers = {
        'Content-Type': 'application/json',
        if (useToken && token != null) 'Authorization': token,
      };

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      debugPrint(
        "GET Response: ${response.body}",
      );

      if (response.statusCode == 200) {
        debugPrint(
          "GET Status: ${response.statusCode}",
        );

        return jsonDecode(response.body);
      } else {
        throw Exception(
          'GET request failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception(
        "GET error: $e",
      );
    }
  }

  /// =========================================================
  /// POST
  /// =========================================================

  static Future<dynamic> post(String url, Map<String, dynamic> body,
      {bool useToken = true}) async {
    try {
      debugPrint("POST TOKEN: ${getHeaderToken()}");

      debugPrint("POST URL: $url");

      debugPrint("POST Body: $body");

      final token = getHeaderToken();

      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (useToken && token != null) 'Authorization': token,
      };

      final client = http.Client();

      final request = http.Request('POST', Uri.parse(url))
        ..headers.addAll(headers)
        ..body = jsonEncode(body);

      final streamedResponse = await client.send(request);

      if (streamedResponse.statusCode == 302 || streamedResponse.isRedirect) {
        throw Exception("Received redirect (302). "
            "Check API URL or server config.");
      }

      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("POST Status: ${response.statusCode}");

      debugPrint("POST Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }

      if (response.statusCode == 422) {
        return jsonDecode(response.body);
      }

      throw Exception('POST request failed: ${response.statusCode}');
    } catch (e) {
      throw Exception("POST error: $e");
    }
  }

  /// =========================================================
  /// POST MULTIPART
  /// =========================================================
  static Future<dynamic> postMultipart(String url, Map<String, String> fields,
      {XFile? file,
      String fileFieldName = 'file',
      bool useToken = true}) async {
    try {
      debugPrint("MULTIPART POST TOKEN: ${getHeaderToken()}");

      debugPrint("MULTIPART POST URL: $url");

      debugPrint("MULTIPART POST Fields: $fields");

      if (file != null) {
        debugPrint("MULTIPART FILE: ${file.name}");
      } else {
        debugPrint("MULTIPART FILE: No file");
      }

      final token = getHeaderToken();

      final request = http.MultipartRequest('POST', Uri.parse(url));

      request.headers.addAll({
        'Accept': 'application/json',
        if (useToken && token != null) 'Authorization': token
      });

      // Add normal fields
      request.fields.addAll(fields);

      // Add optional file
      if (file != null) {
        final bytes = await file.readAsBytes();

        request.files.add(
          http.MultipartFile.fromBytes(fileFieldName, bytes,
              filename: file.name),
        );
      }

      final streamedResponse = await request.send();

      if (streamedResponse.statusCode == 302 || streamedResponse.isRedirect) {
        throw Exception("Received redirect (302). "
            "Check API URL or server config.");
      }

      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("MULTIPART Status: ${response.statusCode}");

      debugPrint("MULTIPART Response: ${response.body}");

      // Success response
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }

      // Validation / business error response
      // Example: 422
      if (response.statusCode == 422) {
        return jsonDecode(response.body);
      }

      // Other server errors
      throw Exception('MULTIPART POST request failed: ${response.statusCode}');
    } catch (e) {
      throw Exception("MULTIPART POST error: $e");
    }
  }
}
