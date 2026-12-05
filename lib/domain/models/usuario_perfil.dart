/// Perfil persistido somente após a confirmação do e-mail e do telefone.
class UsuarioPerfil {
  const UsuarioPerfil({
    required this.uid,
    required this.nome,
    required this.email,
    required this.telefone,
  });

  final String uid;
  final String nome;
  final String email;
  final String telefone;
}
