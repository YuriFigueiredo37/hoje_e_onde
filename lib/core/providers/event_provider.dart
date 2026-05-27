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
      final currentEvent = _events[eventIndex];
      final isCurrentlyLiked = currentEvent.estaCurtido;

      _events[eventIndex] = currentEvent.copyWith(
        estaCurtido: !isCurrentlyLiked,
        numeroCurtidas: isCurrentlyLiked
            ? currentEvent.numeroCurtidas - 1
            : currentEvent.numeroCurtidas + 1,
      );
      notifyListeners();
    }
  }
}
