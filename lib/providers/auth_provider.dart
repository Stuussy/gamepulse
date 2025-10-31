import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  ApiService get apiService => _apiService;

  // Инициализация - проверка сохраненного токена
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      if (token != null && token.isNotEmpty) {
        _apiService.setToken(token);
        final result = await _apiService.verifyToken();

        if (result['success']) {
          _user = result['user'];
          _errorMessage = null;
        } else {
          await _authService.deleteToken();
          _apiService.setToken(null);
        }
      }
    } catch (e) {
      _errorMessage = 'Ошибка инициализации: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Регистрация
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.register(
        name: name,
        email: email,
        password: password,
      );

      if (result['success']) {
        _user = result['user'];
        final token = result['token'];
        await _authService.saveToken(token);
        await _authService.saveUserId(_user!.id);
        _apiService.setToken(token);
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Ошибка регистрации: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Вход
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.login(
        email: email,
        password: password,
      );

      if (result['success']) {
        _user = result['user'];
        final token = result['token'];
        await _authService.saveToken(token);
        await _authService.saveUserId(_user!.id);
        _apiService.setToken(token);
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Ошибка входа: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Выход
  Future<void> logout() async {
    _user = null;
    await _authService.deleteToken();
    _apiService.setToken(null);
    notifyListeners();
  }

  // Обновить профиль
  Future<void> refreshProfile() async {
    try {
      final result = await _apiService.getProfile();
      if (result['success']) {
        _user = result['user'];
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Ошибка обновления профиля: $e';
      notifyListeners();
    }
  }

  // Обновить характеристики ПК
  Future<bool> updatePcSpecs(PcSpecs specs) async {
    try {
      final result = await _apiService.updatePcSpecs(specs);
      if (result['success']) {
        _user = _user?.copyWith(pcSpecs: result['pcSpecs']);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Ошибка обновления характеристик: $e';
      notifyListeners();
      return false;
    }
  }

  // Добавить в избранное
  Future<bool> addToFavorites(String gameId) async {
    try {
      final result = await _apiService.addToFavorites(gameId);
      if (result['success']) {
        await refreshProfile();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Ошибка добавления в избранное: $e';
      notifyListeners();
      return false;
    }
  }

  // Удалить из избранного
  Future<bool> removeFromFavorites(String gameId) async {
    try {
      final result = await _apiService.removeFromFavorites(gameId);
      if (result['success']) {
        await refreshProfile();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Ошибка удаления из избранного: $e';
      notifyListeners();
      return false;
    }
  }

  // Проверка, в избранном ли игра
  bool isFavorite(String gameId) {
    return _user?.favorites.contains(gameId) ?? false;
  }

  // Очистить ошибку
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
