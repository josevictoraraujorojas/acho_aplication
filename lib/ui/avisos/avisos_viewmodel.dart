import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/devolucoes_repository.dart';
import '../../domain/models/solicitacao_devolucao.dart';
import '../core/utils/mensagem_erro.dart';

class AvisosViewModel extends ChangeNotifier {
  AvisosViewModel(this._repositorio, this._autenticacao, {this.recebidos = true});

  final DevolucoesRepository _repositorio;
  final AutenticacaoRepository _autenticacao;
  StreamSubscription<List<SolicitacaoDevolucao>>? _recebidasSub;
  StreamSubscription<List<SolicitacaoDevolucao>>? _enviadasSub;
  List<SolicitacaoDevolucao> _recebidas = [];
  List<SolicitacaoDevolucao> _enviadas = [];
  bool recebidos;
  bool _carregandoRecebidas = true;
  bool _carregandoEnviadas = true;
  bool processando = false;
  String? erro;
  bool _descartado = false;

  String get usuarioId => _autenticacao.usuarioAtual?.uid ?? '';
  String? get telefone => _autenticacao.usuarioAtual?.telefoneVerificado;
  List<SolicitacaoDevolucao> get solicitacoes => recebidos ? _recebidas : _enviadas;
  bool get carregando => recebidos ? _carregandoRecebidas : _carregandoEnviadas;

  void selecionar(bool valor) {
    recebidos = valor;
    notifyListeners();
  }

  void iniciar() {
    if (_recebidasSub != null || _enviadasSub != null) return;
    if (usuarioId.isEmpty) {
      _falha(StateError('Entre na sua conta.'));
      return;
    }
    _recebidasSub = _repositorio.observarRecebidas(usuarioId).listen((itens) {
      _recebidas = itens;
      _carregandoRecebidas = false;
      _notificar();
    }, onError: _falha);
    _enviadasSub = _repositorio.observarEnviadas(usuarioId).listen((itens) {
      _enviadas = itens;
      _carregandoEnviadas = false;
      _notificar();
    }, onError: _falha);
  }

  Future<bool> aprovar(SolicitacaoDevolucao item, bool autorizou) =>
      _executar(() => _repositorio.aprovar(
        solicitacao: item,
        usuarioId: usuarioId,
        telefoneVerificado: telefone ?? '',
        autorizaContato: autorizou,
      ));

  Future<bool> recusar(SolicitacaoDevolucao item) =>
      _executar(() => _repositorio.recusar(item, usuarioId));

  Future<bool> cancelar(SolicitacaoDevolucao item) =>
      _executar(() => _repositorio.cancelar(item, usuarioId));

  Future<bool> _executar(Future<void> Function() acao) async {
    if (processando) return false;
    processando = true;
    erro = null;
    _notificar();
    try {
      await acao();
      return true;
    } catch (falha) {
      _falha(falha);
      return false;
    } finally {
      processando = false;
      _notificar();
    }
  }

  void _falha(Object falha) {
    erro = falha is StateError ? falha.message : mensagemErro(falha);
    _carregandoRecebidas = false;
    _carregandoEnviadas = false;
    _notificar();
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    _recebidasSub?.cancel();
    _enviadasSub?.cancel();
    super.dispose();
  }
}
