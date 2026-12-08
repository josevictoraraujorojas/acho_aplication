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
    this.imagemCaminho,
    this.data,
    this.devolvidoEm,
    this.status = 'ativo',
    this.solicitacaoAprovadaId,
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
  final String? imagemCaminho;
  final DateTime? data;
  final DateTime? devolvidoEm;
  final String status;
  final String? solicitacaoAprovadaId;

  bool get emDevolucao => solicitacaoAprovadaId != null;

  bool get foiAchado => tipo == TipoPublicacao.achado;
  String get rotuloTipo => foiAchado ? 'Encontrado' : 'Perdido';
}
