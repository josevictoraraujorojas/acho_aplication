enum StatusSolicitacaoDevolucao {
  pendente,
  aprovada,
  recusada,
  cancelada,
  entregue,
}

class SolicitacaoDevolucao {
  const SolicitacaoDevolucao({
    required this.id,
    required this.publicacaoId,
    required this.publicadorId,
    required this.solicitanteId,
    required this.tituloPublicacao,
    required this.nomeSolicitante,
    required this.mensagem,
    required this.cicloDevolucao,
    required this.status,
    required this.criadoEm,
    required this.atualizadoEm,
  });

  final String id;
  final String publicacaoId;
  final String publicadorId;
  final String solicitanteId;
  final String tituloPublicacao;
  final String nomeSolicitante;
  final String mensagem;
  final int cicloDevolucao;
  final StatusSolicitacaoDevolucao status;
  final DateTime? criadoEm;
  final DateTime? atualizadoEm;

  bool podeResponder(String usuarioId) =>
      usuarioId == publicadorId &&
      status == StatusSolicitacaoDevolucao.pendente;

  bool podeConsultarContato(String usuarioId) =>
      (usuarioId == publicadorId || usuarioId == solicitanteId) &&
      status == StatusSolicitacaoDevolucao.aprovada;

  bool podeConfirmarEntrega(String usuarioId) =>
      usuarioId == publicadorId &&
      status == StatusSolicitacaoDevolucao.aprovada;

  bool podeCancelar(String usuarioId) =>
      (usuarioId == solicitanteId &&
          status == StatusSolicitacaoDevolucao.pendente) ||
      (usuarioId == publicadorId &&
          status == StatusSolicitacaoDevolucao.aprovada);

  String get rotuloStatus => switch (status) {
    StatusSolicitacaoDevolucao.pendente => 'Aguardando aprovação',
    StatusSolicitacaoDevolucao.aprovada => 'Aprovada',
    StatusSolicitacaoDevolucao.recusada => 'Recusada',
    StatusSolicitacaoDevolucao.cancelada => 'Cancelada',
    StatusSolicitacaoDevolucao.entregue => 'Entregue',
  };

  static SolicitacaoDevolucao? deDados(Map<String, dynamic> dados) {
    final id = dados['id'];
    final publicacaoId = dados['publicacaoId'];
    final publicadorId = dados['publicadorId'];
    final solicitanteId = dados['solicitanteId'];
    final titulo = dados['tituloPublicacao'];
    final nome = dados['nomeSolicitante'];
    final mensagem = dados['mensagem'];
    final ciclo = dados['cicloDevolucao'];
    final status = StatusSolicitacaoDevolucao.values
        .where((valor) => valor.name == dados['status'])
        .firstOrNull;
    if (id is! String ||
        publicacaoId is! String ||
        publicadorId is! String ||
        solicitanteId is! String ||
        publicadorId == solicitanteId ||
        titulo is! String ||
        nome is! String ||
        mensagem is! String ||
        ciclo is! int ||
        status == null) {
      return null;
    }
    return SolicitacaoDevolucao(
      id: id,
      publicacaoId: publicacaoId,
      publicadorId: publicadorId,
      solicitanteId: solicitanteId,
      tituloPublicacao: titulo,
      nomeSolicitante: nome,
      mensagem: mensagem,
      cicloDevolucao: ciclo,
      status: status,
      criadoEm: dados['criadoEm'] is DateTime
          ? dados['criadoEm'] as DateTime
          : null,
      atualizadoEm: dados['atualizadoEm'] is DateTime
          ? dados['atualizadoEm'] as DateTime
          : null,
    );
  }
}
