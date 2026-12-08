import '../../domain/models/solicitacao_devolucao.dart';
import '../services/firestore_devolucoes_service.dart';

class DevolucoesRepository {
  DevolucoesRepository(this._servico);
  final FirestoreDevolucoesService _servico;

  Future<String> solicitar({
    required String publicacaoId,
    required String solicitanteId,
    required String mensagem,
    required String telefoneVerificado,
    required bool autorizaContato,
  }) {
    final texto = mensagem.trim();
    if (texto.isEmpty || texto.length > 1000) {
      throw StateError('Informe uma descrição de até 1000 caracteres.');
    }
    if (!autorizaContato || telefoneVerificado.trim().isEmpty) {
      throw StateError('Autorize o compartilhamento do telefone confirmado.');
    }
    return _servico.solicitar(
      publicacaoId: publicacaoId,
      solicitanteId: solicitanteId,
      mensagem: texto,
      telefoneVerificado: telefoneVerificado,
    );
  }

  Stream<List<SolicitacaoDevolucao>> observarRecebidas(String usuarioId) =>
      _servico.observarRecebidas(usuarioId).map(_converterLista);

  Stream<List<SolicitacaoDevolucao>> observarEnviadas(String usuarioId) =>
      _servico.observarEnviadas(usuarioId).map(_converterLista);

  Stream<SolicitacaoDevolucao?> observarPorId(String id) =>
      _servico.observarPorId(id).map(
        (dados) => dados == null ? null : SolicitacaoDevolucao.deDados(dados),
      );

  Future<void> aprovar({
    required SolicitacaoDevolucao solicitacao,
    required String usuarioId,
    required String telefoneVerificado,
    required bool autorizaContato,
  }) {
    if (!solicitacao.podeResponder(usuarioId)) {
      throw StateError('Você não pode aprovar esta solicitação.');
    }
    if (!autorizaContato || telefoneVerificado.trim().isEmpty) {
      throw StateError('Autorize o compartilhamento do telefone confirmado.');
    }
    return _servico.aprovar(
      id: solicitacao.id,
      publicadorId: usuarioId,
      telefone: telefoneVerificado,
    );
  }

  Future<void> recusar(SolicitacaoDevolucao solicitacao, String usuarioId) {
    if (!solicitacao.podeResponder(usuarioId)) {
      throw StateError('Você não pode recusar esta solicitação.');
    }
    return _servico.recusar(solicitacao.id);
  }

  Future<void> cancelar(SolicitacaoDevolucao solicitacao, String usuarioId) {
    if (!solicitacao.podeCancelar(usuarioId)) {
      throw StateError('Você não pode cancelar esta solicitação.');
    }
    return solicitacao.status == StatusSolicitacaoDevolucao.pendente
        ? _servico.cancelarPendente(solicitacao.id)
        : _servico.cancelarAprovada(solicitacao.id, usuarioId);
  }

  Future<String?> buscarContato(
    SolicitacaoDevolucao solicitacao,
    String usuarioId,
  ) {
    if (!solicitacao.podeConsultarContato(usuarioId)) {
      throw StateError('O contato só está disponível após aprovação.');
    }
    return _servico.buscarContato(
      solicitacao.id,
      publicador: usuarioId == solicitacao.publicadorId,
    );
  }

  Future<void> confirmarEntrega(
    SolicitacaoDevolucao solicitacao,
    String usuarioId,
  ) {
    if (!solicitacao.podeConfirmarEntrega(usuarioId)) {
      throw StateError('Você não pode confirmar esta entrega.');
    }
    return _servico.confirmarEntrega(solicitacao.id, usuarioId);
  }

  List<SolicitacaoDevolucao> _converterLista(
    List<Map<String, dynamic>> documentos,
  ) {
    final itens = documentos
        .map(SolicitacaoDevolucao.deDados)
        .whereType<SolicitacaoDevolucao>()
        .toList();
    itens.sort((a, b) => (b.criadoEm ?? DateTime(1970))
        .compareTo(a.criadoEm ?? DateTime(1970)));
    return itens;
  }
}
