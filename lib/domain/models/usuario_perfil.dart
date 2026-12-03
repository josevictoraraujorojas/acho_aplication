class UsuarioPerfil {
  const UsuarioPerfil({
    required this.uid,
    required this.nome,
    required this.email,
    this.telefone,
    this.telefonePendente,
  });

  final String uid;
  final String nome;
  final String email;
  final String? telefone;
  final String? telefonePendente;
}
