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
}
