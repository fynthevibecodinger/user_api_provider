import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';
import '../models/user.dart';

/// Service untuk komunikasi HTTP dengan REST API.
///
/// Class ini menangani request GET ke JSONPlaceholder API
/// dengan penanganan error yang terpusat.
class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Menjalankan HTTP GET dan mendekode respons JSON dengan error handling terpusat.
  Future<dynamic> _getJson(String endpoint) async {
    final http.Response response;
    try {
      _logRequest('GET', endpoint);

      response = await _client
          .get(Uri.parse('$_baseUrl$endpoint'))
          .timeout(_timeout);

      _logResponse(response.statusCode);
    } on TimeoutException {
      throw Exception('Request timeout. Periksa koneksi internet Anda.');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }

    if (response.statusCode == 200) {
      try {
        return jsonDecode(response.body);
      } on FormatException {
        throw Exception('Format data tidak valid.');
      }
    } else {
      throw Exception(
        'Gagal memuat data. Status: ${response.statusCode}',
      );
    }
  }

  /// Mengambil daftar semua user.
  ///
  /// Mengembalikan [List<User>] jika berhasil.
  /// Melempar [Exception] dengan pesan ramah pengguna jika gagal.
  Future<List<User>> getUsers() async {
    final data = await _getJson('/users');
    if (data is! List) {
      throw Exception('Format data tidak valid.');
    }
    return data
        .map((json) => User.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil user berdasarkan [id].
  Future<User> getUserById(int id) async {
    final data = await _getJson('/users/$id');
    if (data is! Map<String, dynamic>) {
      throw Exception('Format data tidak valid.');
    }
    return User.fromJson(data);
  }

  /// Mengambil daftar semua post.
  ///
  /// Mengembalikan [List<Post>] jika berhasil.
  /// Melempar [Exception] dengan pesan ramah pengguna jika gagal.
  Future<List<Post>> getPosts() async {
    final data = await _getJson('/posts');
    if (data is! List) {
      throw Exception('Format data tidak valid.');
    }
    return data
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Logging request yang aman.
  void _logRequest(String method, String endpoint) {
    debugPrint('[$method] $endpoint');
  }

  /// Logging response yang aman (hanya status code).
  void _logResponse(int statusCode) {
    debugPrint('Response status: $statusCode');
  }

  /// Menutup client.
  void dispose() {
    _client.close();
  }
}
