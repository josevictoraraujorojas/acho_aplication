import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/devolucoes_repository.dart';
import '../../domain/models/solicitacao_devolucao.dart';
import '../core/utils/mensagem_erro.dart';

class ContatoDevolucaoViewModel extends ChangeNotifier {
  ContatoDevolucaoViewModel(this._repositorio, this._autenticacao, this._id);

  final DevolucoesRepository _repositorio;
  final AutenticacaoRepository _autenticacao;
  final String _id;
  StreamSubscription<SolicitacaoDevolucao?>? _inscricao;
  SolicitacaoDevolucao? solicitacao;
  String? telefone;
  String? erro;
  bool carregando = true;
  bool _descartado = false;
  int _versao = 0;

  String get usuarioId => _autenticacao.usuarioAtual?.uid ?? '';
  bool get podeConfirmar =>
      solicitacao?.podeConfirmarEntrega(usuarioId) ?? false;
  bool get aprovado =>
      solicitacao?.podeConsultarContato(usuarioId) ?? false;
  bool get publicador => solicitacao?.publicadorId == usuarioId;

  void iniciar() {
    if (_inscricao != null) return;
    _inscricao = _repositorio.observarPorId(_id).listen(
      _atualizar,
      onError: (Object falha) {
        _versao++;
        telefone = null;
        solicitacao = null;
        erro = mensagemErro(falha);
        carregando = false;
        _notificar();
      },
    );
  }

  Future<void> _atualizar(SolicitacaoDevolucao? item) async {
    final versao = ++_versao;
    solicitacao = item;
    telefone = null;
    erro = null;
    carregando = false;
    if (item == null || !item.podeConsultarContato(usuarioId)) {
      _notificar();
      return;
    }

    carregando = true;
    _notificar();
    try {
      final contato = await _repositorio.buscarContato(item, usuarioId);
      if (_descartado || versao != _versao) return;
      telefone = contato;
      if (contato == null) erro = 'Contato indisponível.';
    } catch (falha) {
      if (_descartado || versao != _versao) return;
      erro = falha is StateError ? falha.message : mensagemErro(falha);
    } finally {
      if (!_descartado && versao == _versao) {
        carregando = false;
        _notificar();
      }
    }
  }

  Future<void> atualizarContato() => _atualizar(solicitacao);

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
