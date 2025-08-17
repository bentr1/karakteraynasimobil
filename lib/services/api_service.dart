import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  final String _baseUrl = 'https://api.nazlihw.com/api';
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
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_token',
    };
  }

  Future<String?> getToken() async {
    await _loadToken();
    return _token;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final String? token = data['access_token'];
      if (token != null) {
        await _saveToken(token);
        return data;
      } else {
        throw Exception('Sunucudan giriş anahtarı alınamadı.');
      }
    } else {
      throw Exception(data['error'] ?? 'Giriş yapılamadı.');
    }
  }
  
  Future<Map<String, dynamic>> register(
      {required String username, required String email, required String password, required String passwordConfirmation}) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      }),
    );
    final data = jsonDecode(response.body);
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
        errorMessage = (data['errors'] as Map<String, dynamic>).values.map((e) => e[0]).join('\n');
      }
      throw Exception(errorMessage);
    }
  }

  Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/auth/logout'),
        headers: await _getHeaders(),
      );
    } finally {
      await _clearToken();
    }
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/auth/me'),
      headers: await _getHeaders(),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Profil bilgisi alınamadı.');
    }
  }
  
  Future<List<dynamic>> getAnalysisHistory() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/history'),
      headers: await _getHeaders(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Analiz geçmişi yüklenemedi.');
    }
  }

  Future<bool> addCreditByAd() async {
    final response = await http.post(
      Uri.parse('$_baseUrl/user/add-credit'),
      headers: await _getHeaders(),
    );
    return response.statusCode == 200;
  }
  
  Future<Map<String, dynamic>> purchaseCredits(String receipt, String platform, String productId) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/purchase/verify'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'receipt': receipt,
        'platform': platform,
        'product_id': productId,
      }),
    );
    
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['error'] ?? 'Satın alma doğrulaması başarısız.');
    }
  }

  Future<Map<String, dynamic>> analyzeImages(XFile photo1, XFile photo2) async {
    await _loadToken();
    if (_token == null) throw Exception('Yetkilendirme hatası. Lütfen tekrar giriş yapın.');
    
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/analyze'));
    request.headers['Authorization'] = 'Bearer $_token';
    request.headers['Accept'] = 'application/json';

    // ✅ DÜZELTME: Sunucunun beklediği anahtar kelimeler ('photo1', 'photo2') kullanıldı.
    request.files.add(await http.MultipartFile.fromPath('photo1', photo1.path));
    request.files.add(await http.MultipartFile.fromPath('photo2', photo2.path));
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Analiz sırasında bir hata oluştu.');
    }
  }
}
