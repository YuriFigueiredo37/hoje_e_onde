enum EventCategory {
  show,
  corrida,
  encontro,
  tecnologia,
  esporte,
  gastronomia,
  festa,
  grupoInteresse,
}

class Event {
  final String id;
  final String titulo;
  final String descricao;
  final EventCategory categoria;
  final DateTime data;
  final String local;
  final double latitude;
  final double longitude;
  final String organizadorId;
  final int numeroCurtidas;
  final int numeroComentarios;
  final String? imagemUrl;

  Event({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    required this.data,
    required this.local,
    required this.latitude,
    required this.longitude,
    required this.organizadorId,
    this.numeroCurtidas = 0,
    this.numeroComentarios = 0,
    this.imagemUrl,
  });
}
