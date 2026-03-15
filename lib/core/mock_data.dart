import '../models/event.dart';

class MockData {
  static List<Event> getMockEvents() {
    return [
      Event(
        id: '1',
        titulo: 'Festival de Verão 2024',
        descricao: 'O maior festival de música do ano',
        categoria: EventCategory.show,
        data: DateTime.now().add(const Duration(days: 7)),
        local: 'Parque do Povo, São Paulo',
        latitude: -23.5505,
        longitude: -46.6333,
        organizadorId: '2',
        numeroCurtidas: 234,
        numeroComentarios: 45,
      ),
      Event(
        id: '2',
        titulo: 'Corrida Noturna 5km',
        descricao: 'Corrida beneficente',
        categoria: EventCategory.corrida,
        data: DateTime.now().add(const Duration(days: 3)),
        local: 'Parque Ibirapuera, São Paulo',
        latitude: -23.5874,
        longitude: -46.6576,
        organizadorId: '2',
        numeroCurtidas: 89,
        numeroComentarios: 12,
      ),
    ];
  }
}
