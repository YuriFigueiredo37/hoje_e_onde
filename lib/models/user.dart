enum UserType { user, organizer }

class User {
  final String id;
  final String nome;
  final String email;
  final UserType tipoUsuario;

  User({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipoUsuario,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final tipoContaStr = json['tipo_conta'] ?? json['tipoUsuario'] ?? 'user';
    return User(
      id: json['id'] as String,
      nome: json['nome'] as String,
      email: json['email'] as String,
      tipoUsuario: tipoContaStr == 'organizer' ? UserType.organizer : UserType.user,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'tipo_conta': tipoUsuario.name,
    };
  }
}
