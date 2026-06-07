enum EventCategory {
  musica,
  esporte,
  tecnologia,
  gastronomia,
  cultura,
  networking,
  treinos,
}

extension EventCategoryExtension on EventCategory {
  String get label {
    switch (this) {
      case EventCategory.musica:
        return 'Música';
      case EventCategory.esporte:
        return 'Esporte';
      case EventCategory.tecnologia:
        return 'Tecnologia';
      case EventCategory.gastronomia:
        return 'Gastronomia';
      case EventCategory.cultura:
        return 'Cultura';
      case EventCategory.networking:
        return 'Networking';
      case EventCategory.treinos:
        return 'Treinos';
    }
  }

  String get icon {
    switch (this) {
      case EventCategory.musica: return '🎵';
      case EventCategory.esporte: return '🏃';
      case EventCategory.tecnologia: return '💻';
      case EventCategory.gastronomia: return '🍔';
      case EventCategory.cultura: return '🎭';
      case EventCategory.networking: return '🤝';
      case EventCategory.treinos: return '🏋️';
    }
  }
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
  final bool estaCurtido;
  final double? distancia;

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
    this.estaCurtido = false,
    this.distancia,
  });

  Event copyWith({
    String? id,
    String? titulo,
    String? descricao,
    EventCategory? categoria,
    DateTime? data,
    String? local,
    double? latitude,
    double? longitude,
    String? organizadorId,
    int? numeroCurtidas,
    int? numeroComentarios,
    String? imagemUrl,
    bool? estaCurtido,
    double? distancia,
  }) {
    return Event(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      categoria: categoria ?? this.categoria,
      data: data ?? this.data,
      local: local ?? this.local,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      organizadorId: organizadorId ?? this.organizadorId,
      numeroCurtidas: numeroCurtidas ?? this.numeroCurtidas,
      numeroComentarios: numeroComentarios ?? this.numeroComentarios,
      imagemUrl: imagemUrl ?? this.imagemUrl,
      estaCurtido: estaCurtido ?? this.estaCurtido,
      distancia: distancia ?? this.distancia,
    );
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'].toString(),
      titulo: (json['titulo'] ?? json['titulo_evento'] ?? '').toString(),
      descricao: (json['descricao'] ?? '').toString(),
      categoria: _categoryFromString((json['categoria'] ?? '').toString()),
      data: _parseDateTime(json['data_evento'] ?? json['data']),
      local: (json['local'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      organizadorId: (json['organizador_id'] ?? json['organizadorId'] ?? '').toString(),
      numeroCurtidas: _parseInt(json['numero_curtidas'] ?? json['numeroCurtidas']),
      numeroComentarios: _parseInt(json['numero_comentarios'] ?? json['numeroComentarios']),
      imagemUrl: (json['imagem_url'] ?? json['imagemUrl'])?.toString(),
      estaCurtido: _parseBool(json['esta_curtido'] ?? json['estaCurtido']),
      distancia: (json['distancia'] as num?)?.toDouble(),
    );
  }

  static DateTime _parseDateTime(dynamic rawData) {
    if (rawData is DateTime) return rawData;
    if (rawData is String && rawData.isNotEmpty) {
      try {
        return DateTime.parse(rawData);
      } catch (_) {
        return DateTime.parse(rawData.replaceFirst(' ', 'T'));
      }
    }
    return DateTime.now();
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }
    return false;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'categoria': categoria.name,
      'data_evento': data.toIso8601String(),
      'local': local,
      'latitude': latitude,
      'longitude': longitude,
      'organizador_id': organizadorId,
      'numero_curtidas': numeroCurtidas,
      'numero_comentarios': numeroComentarios,
      'imagem_url': imagemUrl,
      'esta_curtido': estaCurtido,
      if (distancia != null) 'distancia': distancia,
    };
  }

  static EventCategory _categoryFromString(String category) {
    return EventCategory.values.firstWhere(
      (e) => e.name == category || e.name.toLowerCase() == category.toLowerCase(),
      orElse: () => EventCategory.musica,
    );
  }
}
