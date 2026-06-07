import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  User? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;

  /// Retorna o usuário atualmente autenticado (nulo se deslogado)
  User? get currentUser => _currentUser;

  /// Retorna verdadeiro se uma requisição de autenticação está em andamento
  bool get isLoading => _isLoading;

  /// Retorna verdadeiro se a checagem de sessão já finalizou
  bool get isInitialized => _isInitialized;

  /// Retorna verdadeiro se o usuário está logado
  bool get isAuthenticated => _currentUser != null;

  /// Verifica se há uma sessão salva no dispositivo
  Future<void> checkSession() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final userDataStr = prefs.getString('user_data');

      if (token != null && userDataStr != null) {
        _currentUser = User.fromJson(jsonDecode(userDataStr));
        _apiService.setAuthToken(token);
      }
    } catch (e) {
      debugPrint('Erro ao checar sessão: $e');
    } finally {
      _isInitialized = true;
      _setLoading(false);
    }
  }

  /// Tenta realizar o login na API e atualiza o estado
  Future<void> login(String email, String senha) async {
    _setLoading(true);
    try {
      final result = await _apiService.login(email, senha);
      _currentUser = result['user'] as User;
      final token = result['token'] as String;

      // Salva a sessão
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('user_data', jsonEncode(_currentUser!.toJson()));

      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      rethrow; // Repropaga para a tela tratar com SnackBar
    }
  }

  /// Realiza o cadastro de um novo usuário na API
  Future<void> cadastrar(String nome, String email, String senha) async {
    _setLoading(true);
    try {
      await _apiService.cadastrar(nome, email, senha);
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      rethrow; // Repropaga para a tela tratar com SnackBar
    }
  }

  /// Desloga o usuário e limpa o estado
  Future<void> logout() async {
    _currentUser = null;
    _apiService.setAuthToken(null);
    
    // Limpa a sessão
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
