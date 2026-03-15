import 'package:flutter/material.dart';
import '../../models/event.dart';
import '../mock_data.dart'; // Verifique se o caminho está correto

class EventProvider extends ChangeNotifier {
  List<Event> _events = [];

  EventProvider() {
    _loadMockEvents();
  }

  List<Event> get events => _events;

  void _loadMockEvents() {
    _events = MockData.getMockEvents();
    notifyListeners();
  }

  void likeEvent(String eventId) {
    final eventIndex = _events.indexWhere((e) => e.id == eventId);
    if (eventIndex != -1) {
      final updatedEvent = Event(
        id: _events[eventIndex].id,
        titulo: _events[eventIndex].titulo,
        descricao: _events[eventIndex].descricao,
        categoria: _events[eventIndex].categoria,
        data: _events[eventIndex].data,
        local: _events[eventIndex].local,
        latitude: _events[eventIndex].latitude,
        longitude: _events[eventIndex].longitude,
        organizadorId: _events[eventIndex].organizadorId,
        numeroCurtidas: _events[eventIndex].numeroCurtidas + 1,
        numeroComentarios: _events[eventIndex].numeroComentarios,
      );
      _events[eventIndex] = updatedEvent;
      notifyListeners();
    }
  }
}
