/// Dados que podem ser apresentados publicamente na comunidade Achô.
/// Não contém e-mail, telefone nem informações privadas do perfil.
enum TipoPublicacao { achado, perdido }

class Publicacao {
  const Publicacao({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.local,
    required this.tipo,
    required this.criadoEm,
    required this.usuarioId,
    required this.nomePublicador,
    this.imagemUrl,
  });

  final String id;
  final String titulo;
  final String descricao;
  final String local;
  final TipoPublicacao tipo;
  final DateTime criadoEm;
  final String usuarioId;
  final String nomePublicador;
  final String? imagemUrl;

  bool get foiAchado => tipo == TipoPublicacao.achado;
  String get rotuloTipo => foiAchado ? 'Encontrado' : 'Perdido';
}
