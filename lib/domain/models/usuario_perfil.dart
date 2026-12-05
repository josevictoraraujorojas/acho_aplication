class UsuarioPerfil {
  const UsuarioPerfil({
    required this.uid,
    required this.nome,
    required this.email,
    this.emailPendente,
    this.telefone,
    this.telefonePendente,
  });

  final String uid;
  final String nome;
  final String? email;
  final String? emailPendente;
  final String? telefone;
  final String? telefonePendente;
}
