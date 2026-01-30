import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Login
  Future<User> login(String username, String password) async {
    final response = await _apiService.post(
      '/auth/login',
      {
        'username': username,
        'password': password,
      },
      includeAuth: false,
    );

    if (response['success']) {
      final token = response['data']['token'];
      final user = User.fromJson(response['data']['user']);

      // Save token and user data
      await _apiService.setToken(token);
      await _saveUserData(user);

      return user;
    } else {
      throw Exception(response['message'] ?? 'Login failed');
    }
  }

  // Register
  Future<void> register({
    required String username,
    required String password,
    required String name,
    String? npm,
    required String category,
    String? university,
  }) async {
    final response = await _apiService.post(
      '/auth/register',
      {
        'username': username,
        'password': password,
        'name': name,
        'npm': npm,
        'category': category,
        'university': university,
      },
      includeAuth: false,
    );

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Registration failed');
    }
  }

  // Get profile
  Future<User> getProfile() async {
    final response = await _apiService.get('/auth/profile');

    if (response['success']) {
      final user = User.fromJson(response['data']);
      await _saveUserData(user);
      return user;
    } else {
      throw Exception(response['message'] ?? 'Failed to get profile');
    }
  }

  // Logout
  Future<void> logout() async {
    await _apiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _apiService.getToken();
    return token != null;
  }

  // Get current user from local storage
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  // Save user data to local storage
  Future<void> _saveUserData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user.toJson()));
  }

  // Update profile
  Future<User> updateProfile({
    String? name,
    String? npm,
    String? university,
    String? photoPath,
    Uint8List? photoBytes,
    String? photoFilename,
  }) async {
    debugPrint('=== UPDATE PROFILE REQUEST ===');
    debugPrint('Name: $name');
    debugPrint('NPM: $npm');
    debugPrint('University: $university');
    debugPrint('Photo Path: $photoPath');
    
    final uri = Uri.parse('${_apiService.baseUrl}/auth/profile');
    final token = await _apiService.getToken();
    
    debugPrint('API URL: $uri');
    debugPrint('Token exists: ${token != null}');
    
    var request = http.MultipartRequest('PUT', uri);
    request.headers['Authorization'] = 'Bearer $token';
    
    // Add fields
    if (name != null && name.isNotEmpty) {
      request.fields['name'] = name;
      debugPrint('Adding name field: $name');
    }
    if (npm != null && npm.isNotEmpty) {
      request.fields['npm'] = npm;
      debugPrint('Adding npm field: $npm');
    }
    if (university != null && university.isNotEmpty) {
      request.fields['university'] = university;
      debugPrint('Adding university field: $university');
    }
    
    // Add photo if provided (prefer bytes for web)
    if (photoBytes != null) {
      // Client-side validation and extension detection
      try {
        // Size limit 5MB
        if (photoBytes.lengthInBytes > 5 * 1024 * 1024) {
          throw Exception('File terlalu besar. Maksimum 5MB.');
        }

        String? detectExt(Uint8List b) {
          if (b.lengthInBytes >= 2 && b[0] == 0xFF && b[1] == 0xD8) return 'jpg';
          if (b.lengthInBytes >= 4 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) return 'png';
          if (b.lengthInBytes >= 3 && String.fromCharCodes(b.sublist(0, 3)) == 'GIF') return 'gif';
          if (b.lengthInBytes >= 12 && String.fromCharCodes(b.sublist(0, 4)) == 'RIFF' && String.fromCharCodes(b.sublist(8, 12)) == 'WEBP') return 'webp';
          return null;
        }

        final ext = detectExt(photoBytes);
        if (ext == null) {
          throw Exception('File tidak dikenali sebagai gambar. Gunakan JPG, PNG, GIF, atau WEBP.');
        }

        final filenameWithExt = (photoFilename != null && photoFilename.contains('.'))
            ? photoFilename
            : 'photo.$ext';

        // attach bytes as multipart
        final multipart = http.MultipartFile.fromBytes(
          'photo',
          photoBytes,
          filename: filenameWithExt,
        );
        request.files.add(multipart);
        debugPrint('Adding photo bytes: $filenameWithExt');
      } catch (e) {
        debugPrint('Error adding photo bytes: $e');
        rethrow;
      }
    } else if (photoPath != null && photoPath.isNotEmpty) {
      try {
        var photo = await http.MultipartFile.fromPath('photo', photoPath);
        request.files.add(photo);
        debugPrint('Adding photo file: $photoPath');
      } catch (e) {
        debugPrint('Error adding photo: $e');
      }
    }
    
    debugPrint('Request fields: ${request.fields}');
    debugPrint('Request files: ${request.files.length}');
    
    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300 && data['success']) {
        debugPrint('Update successful!');
        final user = User.fromJson(data['data']);
        await _saveUserData(user);
        return user;
      } else {
        debugPrint('Update failed: ${data['message']}');
        throw Exception(data['message'] ?? 'Update profile failed');
      }
    } catch (e) {
      debugPrint('Exception during update: $e');
      rethrow;
    }
  }
}
