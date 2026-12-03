/// Dados de autenticação disponibilizados à camada de apresentação.
/// Não expõe tipos do SDK Firebase.
class UsuarioAutenticado {
  const UsuarioAutenticado({
    required this.uid,
    required this.email,
    required this.emailVerificado,
    this.nome,
    this.telefoneVerificado,
  });

  final String uid;
  final String email;
  final bool emailVerificado;
  final String? nome;
  final String? telefoneVerificado;
}
