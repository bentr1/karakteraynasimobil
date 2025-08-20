import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/constants.dart';

class ApiService {
  final String _baseUrl = baseUrl;
  String? _token;

  Future<void> _loadToken() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    _token = token;
  }

  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _token = null;
  }

  Future<Map<String, String>> _getHeaders() async {
    await _loadToken();
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<T> _handleRequest<T>(Future<T> Function() request) async {
    try {
      return await request().timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw Exception('Sunucuya ulaşılamıyor. Lütfen internet bağlantınızı kontrol edin.');
    } on SocketException {
      throw Exception('İnternet bağlantısı yok gibi görünüyor.');
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    return _handleRequest(() async {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: await _getHeaders(),
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        final String? token = data['access_token'];
        if (token != null) {
          await _saveToken(token);
          return data;
        } else {
          throw Exception('Sunucudan giriş anahtarı alınamadı.');
        }
      } else {
        if (response.statusCode == 401) await _clearToken();
        throw Exception(data['error'] ?? 'Giriş yapılamadı.');
      }
    });
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    return _handleRequest(() async {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 201) {
        final String? token = data['access_token'];
        if (token != null) {
          await _saveToken(token);
          return data;
        } else {
          throw Exception('Kayıt sonrası giriş anahtarı alınamadı.');
        }
      } else {
        String errorMessage = data['message'] ?? 'Kayıt başarısız oldu.';
        if (data['errors'] != null) {
          errorMessage = (data['errors'] as Map<String, dynamic>)
              .values
              .map((e) => (e as List).join('\n'))
              .join('\n');
        }
        throw Exception(errorMessage);
      }
    });
  }
  
  Future<void> logout() async {
    await _handleRequest(() async {
      try {
        await http.post(
          Uri.parse('$_baseUrl/auth/logout'),
          headers: await _getHeaders(),
        );
      } finally {
        await _clearToken();
      }
    });
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    return _handleRequest(() async {
      final response = await http.get(
        Uri.parse('$_baseUrl/auth/me'),
        headers: await _getHeaders(),
      );
      if (response.statusCode == 401) {
        await _clearToken();
        throw Exception('Oturum süresi doldu. Lütfen tekrar giriş yapın.');
      }
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(data['message'] ?? 'Profil bilgisi alınamadı.');
      }
    });
  }

  Future<List<dynamic>> getAnalysisHistory() async {
    return _handleRequest(() async {
      final response = await http.get(
        Uri.parse('$_baseUrl/history'),
        headers: await _getHeaders(),
      );
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Analiz geçmişi yüklenemedi.');
      }
    });
  }
  
  Future<Map<String, dynamic>> purchaseCredits(
      String receipt, String platform, String productId) async {
    return _handleRequest(() async {
      final response = await http.post(
        Uri.parse('$_baseUrl/purchase/verify'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'receipt': receipt,
          'platform': platform,
          'product_id': productId,
        }),
      );
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['error'] ?? 'Satın alma doğrulaması başarısız.');
      }
    });
  }

  Future<Map<String, dynamic>> analyzeImages(XFile image1, XFile image2) async {
    return _handleRequest(() async {
      await _loadToken();
      if (_token == null) {
        throw Exception('Yetkilendirme hatası. Lütfen tekrar giriş yapın.');
      }
      var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/analyze'));
      request.headers['Authorization'] = 'Bearer $_token';
      request.headers['Accept'] = 'application/json';
      request.files.add(await http.MultipartFile.fromPath('front_image', image1.path));
      request.files.add(await http.MultipartFile.fromPath('side_image', image2.path));
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        return data;
      } else {
        if (response.statusCode == 401) await _clearToken();
        throw Exception(data['error'] ?? data['message'] ?? 'Analiz sırasında bir hata oluştu.');
      }
    });
  }
}