import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/event.dart';
import '../../models/user.dart';

class ApiService {
  // OBSERVAÇÃO DE REDE:
  // * Emulador Android: http://10.0.2.2:3000
  // * iOS Simulator, Desktop e Web: http://localhost:3000
  // * Celular físico: IP do PC na mesma rede Wi-Fi (ex: http://192.168.1.50:3000)
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  String? _authToken;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  Future<Map<String, dynamic>> login(String email, String senha) async {
    final url = Uri.parse('$baseUrl/api/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'senha': senha,
        }),
      );

      final decodedData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (decodedData['usuario'] != null && decodedData['token'] != null) {
          final user = User.fromJson(decodedData['usuario'] as Map<String, dynamic>);
          final token = decodedData['token'] as String;
          setAuthToken(token);
          return {'user': user, 'token': token};
        } else {
          throw Exception('Dados do usuário ou token ausentes na resposta da API.');
        }
      } else {
        final errorMessage = decodedData['erro'] ?? 'Erro ao realizar login.';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  Future<void> cadastrar(String nome, String email, String senha) async {
    final url = Uri.parse('$baseUrl/api/auth/cadastrar');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nome': nome,
          'email': email,
          'senha': senha,
        }),
      );

      final decodedData = jsonDecode(response.body);

      if (response.statusCode != 201) {
        final errorMessage = decodedData['erro'] ?? 'Erro ao cadastrar usuário.';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  Future<List<Event>> fetchEventos({double? lat, double? lng, double? radius, String? categoria}) async {
    var urlString = '$baseUrl/api/eventos?';
    final queryParams = <String>[];
    
    if (lat != null && lng != null) {
      queryParams.add('lat=$lat');
      queryParams.add('lng=$lng');
      if (radius != null) {
        queryParams.add('radius=$radius');
      }
    }
    if (categoria != null) {
      queryParams.add('categoria=$categoria');
    }
    
    urlString += queryParams.join('&');
    final url = Uri.parse(urlString);

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode != 200) {
        final decodedData = jsonDecode(response.body);
        final errorMessage = decodedData['erro'] ?? 'Erro ao buscar eventos.';
        throw Exception(errorMessage);
      }

      final decodedData = jsonDecode(response.body);
      if (decodedData is! List) {
        throw Exception('Formato inesperado na resposta de eventos.');
      }

      return decodedData
          .map((item) => Event.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  Future<Event> fetchEventoById(String id) async {
    final url = Uri.parse('$baseUrl/api/eventos/$id');

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 404) {
        throw Exception('Evento não encontrado.');
      }

      if (response.statusCode != 200) {
        final decodedData = jsonDecode(response.body);
        final errorMessage = decodedData['erro'] ?? 'Erro ao buscar evento.';
        throw Exception(errorMessage);
      }

      return Event.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  Future<List<Event>> fetchEventosByCategoria(String categoria) async {
    final url = Uri.parse('$baseUrl/api/eventos/categoria/$categoria');

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode != 200) {
        final decodedData = jsonDecode(response.body);
        final errorMessage = decodedData['erro'] ?? 'Erro ao buscar eventos.';
        throw Exception(errorMessage);
      }

      final decodedData = jsonDecode(response.body);
      if (decodedData is! List) {
        throw Exception('Formato inesperado na resposta de eventos.');
      }

      return decodedData
          .map((item) => Event.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  Future<List<Event>> fetchEventosByOrganizador(String organizadorId) async {
    final url = Uri.parse('$baseUrl/api/eventos/organizador/$organizadorId');

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode != 200) {
        final decodedData = jsonDecode(response.body);
        final errorMessage = decodedData['erro'] ?? 'Erro ao buscar eventos.';
        throw Exception(errorMessage);
      }

      final decodedData = jsonDecode(response.body);
      if (decodedData is! List) {
        throw Exception('Formato inesperado na resposta de eventos.');
      }

      return decodedData
          .map((item) => Event.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  Future<String> criarEvento({
    required String titulo,
    required String descricao,
    required String categoria,
    required String dataEvento,
    required String local,
    required String organizadorId,
    double? latitude,
    double? longitude,
    String? imagemUrl,
  }) async {
    final url = Uri.parse('$baseUrl/api/eventos');

    try {
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          'titulo': titulo,
          'descricao': descricao,
          'categoria': categoria,
          'data_evento': dataEvento,
          'local': local,
          'organizador_id': organizadorId,
          'latitude': latitude ?? 0,
          'longitude': longitude ?? 0,
          if (imagemUrl != null) 'imagem_url': imagemUrl,
        }),
      );

      final decodedData = jsonDecode(response.body);

      if (response.statusCode != 201) {
        final errorMessage = decodedData['erro'] ?? 'Erro ao cadastrar evento.';
        throw Exception(errorMessage);
      }

      return decodedData['id'].toString();
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  Future<bool> curtirEvento(String eventoId, {String? usuarioId}) async {
    final url = Uri.parse('$baseUrl/api/eventos/$eventoId/curtir');

    try {
      final body = <String, dynamic>{};
      if (usuarioId != null) {
        body['usuario_id'] = usuarioId;
      }

      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode(body),
      );

      final decodedData = jsonDecode(response.body);

      if (response.statusCode != 200) {
        final errorMessage = decodedData['erro'] ?? 'Erro ao curtir evento.';
        throw Exception(errorMessage);
      }

      return decodedData['curtido'] == true;
    } catch (e) {
      if (e is FormatException) {
        throw Exception(
          'Erro ao processar resposta do servidor. Verifique se o backend está online.',
        );
      }
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }
}
