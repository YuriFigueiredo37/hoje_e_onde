import 'package:flutter/material.dart';

import '../../models/event.dart';
import '../services/api_service.dart';

class EventProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Event> _events = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Event> get events => _events;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadEvents({double? lat, double? lng, double? radius, String? categoria}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await _apiService.fetchEventos(lat: lat, lng: lng, radius: radius, categoria: categoria);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      notifyListeners();
    }
  }

  Future<void> likeEvent(String eventId, {String? usuarioId}) async {
    final eventIndex = _events.indexWhere((e) => e.id == eventId);
    if (eventIndex == -1) return;

    final currentEvent = _events[eventIndex];
    final wasLiked = currentEvent.estaCurtido;

    try {
      final curtido = await _apiService.curtirEvento(
        eventId,
        usuarioId: usuarioId,
      );

      var newCount = currentEvent.numeroCurtidas;
      if (curtido && !wasLiked) {
        newCount++;
      } else if (!curtido && wasLiked) {
        newCount = newCount > 0 ? newCount - 1 : 0;
      }

      _events[eventIndex] = currentEvent.copyWith(
        estaCurtido: curtido,
        numeroCurtidas: newCount,
      );
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<Event> fetchEventById(String id) async {
    return _apiService.fetchEventoById(id);
  }

  Future<List<Event>> fetchEventsByOrganizador(String organizadorId) async {
    return _apiService.fetchEventosByOrganizador(organizadorId);
  }

  Future<List<Event>> fetchEventsByCategoria(String categoria) async {
    return _apiService.fetchEventosByCategoria(categoria);
  }

  Future<void> createEvent({
    required String titulo,
    required String descricao,
    required EventCategory categoria,
    required DateTime data,
    required String local,
    required String organizadorId,
    double? latitude,
    double? longitude,
    String? imagemUrl,
  }) async {
    await _apiService.criarEvento(
      titulo: titulo,
      descricao: descricao,
      categoria: categoria.name,
      dataEvento: data.toIso8601String(),
      local: local,
      organizadorId: organizadorId,
      latitude: latitude,
      longitude: longitude,
      imagemUrl: imagemUrl,
    );
    await loadEvents();
  }

  void updateEventInList(Event updatedEvent) {
    final index = _events.indexWhere((e) => e.id == updatedEvent.id);
    if (index != -1) {
      _events[index] = updatedEvent;
      notifyListeners();
    }
  }
}
