import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/game.dart';
import '../models/upgrade.dart';

class ApiService {
  // Базовый URL API (измените на реальный адрес вашего сервера)
  static const String baseUrl = 'http://localhost:5000/api';

  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  String? getToken() => _token;

  Map<String, String> _getHeaders({bool requiresAuth = false}) {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (requiresAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // ============ AUTH ============

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _getHeaders(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        _token = data['token'];
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'token': data['token'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка регистрации',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _getHeaders(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _token = data['token'];
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'token': data['token'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка входа',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> verifyToken() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/verify'),
        headers: _getHeaders(requiresAuth: true),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': User.fromJson(data['user']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Токен недействителен',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  // ============ USERS ============

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/me'),
        headers: _getHeaders(requiresAuth: true),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': User.fromJson(data['user']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка получения профиля',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> updatePcSpecs(PcSpecs specs) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/pc'),
        headers: _getHeaders(requiresAuth: true),
        body: jsonEncode(specs.toJson()),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'pcSpecs': PcSpecs.fromJson(data['pcSpecs']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка обновления характеристик',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> addToFavorites(String gameId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/favorites'),
        headers: _getHeaders(requiresAuth: true),
        body: jsonEncode({'gameId': gameId}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка добавления в избранное',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> removeFromFavorites(String gameId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/favorites/$gameId'),
        headers: _getHeaders(requiresAuth: true),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка удаления из избранного',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> updateTheme(String theme) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/theme'),
        headers: _getHeaders(requiresAuth: true),
        body: jsonEncode({'theme': theme}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка обновления темы',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  // ============ GAMES ============

  Future<Map<String, dynamic>> getGames({
    String? search,
    String? genre,
    int limit = 50,
    int skip = 0,
  }) async {
    try {
      final queryParams = {
        if (search != null) 'search': search,
        if (genre != null) 'genre': genre,
        'limit': limit.toString(),
        'skip': skip.toString(),
      };

      final uri = Uri.parse('$baseUrl/games').replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: _getHeaders(requiresAuth: _token != null),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final games = (data['games'] as List)
            .map((gameJson) => Game.fromJson(gameJson))
            .toList();

        return {
          'success': true,
          'games': games,
          'total': data['total'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка получения игр',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getGameById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/games/$id'),
        headers: _getHeaders(requiresAuth: _token != null),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'game': Game.fromJson(data['game']),
          'compatibility': data['compatibility'] != null
              ? GameCompatibility.fromJson(data['compatibility'])
              : null,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка получения игры',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getCompatibleGames() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/games/compatible'),
        headers: _getHeaders(requiresAuth: true),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final games = (data['games'] as List)
            .map((gameJson) => Game.fromJson(gameJson))
            .toList();

        return {
          'success': true,
          'games': games,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка получения совместимых игр',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  // ============ UPGRADES ============

  Future<Map<String, dynamic>> getSystemAnalysis() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/upgrades/analysis'),
        headers: _getHeaders(requiresAuth: true),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'analysis': SystemAnalysis.fromJson(data),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка анализа системы',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  // ============ AI RECOMMENDATIONS ============

  Future<Map<String, dynamic>> getAiRecommendations({int limit = 10}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/ai/recommendations?limit=$limit'),
        headers: _getHeaders(requiresAuth: true),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final recommendations = (data['recommendations'] as List)
            .map((rec) => {
                  'game': Game.fromJson(rec['game']),
                  'score': rec['score'],
                  'reason': rec['reason'],
                })
            .toList();

        return {
          'success': true,
          'recommendations': recommendations,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка получения рекомендаций',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getRandomRecommendation() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/ai/random'),
        headers: _getHeaders(requiresAuth: true),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'game': Game.fromJson(data['game']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка получения рекомендации',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> likeGame(String gameId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/ai/like'),
        headers: _getHeaders(requiresAuth: true),
        body: jsonEncode({'gameId': gameId}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка лайка',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }

  Future<Map<String, dynamic>> dislikeGame(String gameId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/ai/dislike'),
        headers: _getHeaders(requiresAuth: true),
        body: jsonEncode({'gameId': gameId}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Ошибка дизлайка',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу: $e',
      };
    }
  }
}
