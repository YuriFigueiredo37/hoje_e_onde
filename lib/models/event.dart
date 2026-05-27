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
  final bool estaCurtido;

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
    );
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    final rawData = json['data_evento'] ?? json['data'];
    final parsedData = rawData is String ? DateTime.parse(rawData) : (rawData as DateTime? ?? DateTime.now());

    return Event(
      id: json['id'] as String,
      titulo: (json['titulo'] ?? json['titulo_evento'] ?? '') as String,
      descricao: (json['descricao'] ?? '') as String,
      categoria: _categoryFromString((json['categoria'] ?? '') as String),
      data: parsedData,
      local: (json['local'] ?? '') as String,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      organizadorId: (json['organizador_id'] ?? json['organizadorId'] ?? '') as String,
      numeroCurtidas: (json['numero_curtidas'] ?? json['numeroCurtidas'] ?? 0) as int,
      numeroComentarios: (json['numero_comentarios'] ?? json['numeroComentarios'] ?? 0) as int,
      imagemUrl: (json['imagem_url'] ?? json['imagemUrl']) as String?,
      estaCurtido: (json['esta_curtido'] ?? json['estaCurtido'] ?? false) as bool,
    );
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
    };
  }

  static EventCategory _categoryFromString(String category) {
    return EventCategory.values.firstWhere(
      (e) => e.name == category || e.name.toLowerCase() == category.toLowerCase(),
      orElse: () => EventCategory.show,
    );
  }
}
