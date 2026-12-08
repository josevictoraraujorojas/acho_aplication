import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/devolucoes_repository.dart';
import '../../domain/models/solicitacao_devolucao.dart';
import '../core/utils/mensagem_erro.dart';

class ConfirmarDevolucaoViewModel extends ChangeNotifier {
  ConfirmarDevolucaoViewModel(this._repositorio, this._autenticacao, this._id);

  final DevolucoesRepository _repositorio;
  final AutenticacaoRepository _autenticacao;
  final String _id;
  StreamSubscription<SolicitacaoDevolucao?>? _inscricao;
  SolicitacaoDevolucao? solicitacao;
  bool carregando = true;
  bool confirmou = false;
  bool processando = false;
  String? erro;
  bool _descartado = false;

  String get usuarioId => _autenticacao.usuarioAtual?.uid ?? '';
  bool get entregaPermitida =>
      solicitacao?.podeConfirmarEntrega(usuarioId) ?? false;
  bool get podeConfirmar => confirmou && entregaPermitida && !processando;

  void iniciar() {
    if (_inscricao != null) return;
    _inscricao = _repositorio.observarPorId(_id).listen(
      (item) {
        solicitacao = item;
        carregando = false;
        _notificar();
      },
      onError: (Object falha) {
        solicitacao = null;
        erro = mensagemErro(falha);
        carregando = false;
        _notificar();
      },
    );
  }

  void confirmarRecebimento(bool valor) {
    confirmou = valor;
    _notificar();
  }

  Future<SolicitacaoDevolucao?> confirmarEntrega() async {
    final item = solicitacao;
    if (!podeConfirmar || item == null) return null;
    processando = true;
    erro = null;
    _notificar();
    try {
      await _repositorio.confirmarEntrega(item, usuarioId);
      return item;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      return null;
    } finally {
      processando = false;
      _notificar();
    }
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    _inscricao?.cancel();
    super.dispose();
  }
}
