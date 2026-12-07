import 'package:flutter/foundation.dart';
import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/publicacoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

class MeusAnunciosViewModel extends ChangeNotifier {
  MeusAnunciosViewModel(this._repositorio, this._autenticacao);
  final PublicacoesRepository _repositorio;
  final AutenticacaoRepository _autenticacao;
  List<Publicacao> anuncios = [];
  bool carregando = false;
  bool processando = false;
  String? aviso;
  String? erro;
  String filtro = 'todos';

  List<Publicacao> get filtrados => anuncios.where((item) =>
    filtro == 'todos' || (filtro == 'ativos' && item.status == 'ativo')
    || (filtro == 'devolvidos' && item.status == 'devolvido')).toList();

  void filtrar(String valor) { filtro = valor; notifyListeners(); }

  Future<void> carregar() async {
    if (carregando || processando) return;
    carregando = true; erro = null; notifyListeners();
    try {
      final uid = _autenticacao.usuarioAtual?.uid;
      if (uid == null) throw StateError('Entre na sua conta.');
      anuncios = await _repositorio.listarDoUsuario(uid);
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
    } finally { carregando = false; notifyListeners(); }
  }

  Future<bool> alterarStatus(Publicacao item, String status) async {
    if (processando) return false;
    processando = true;
    erro = null;
    aviso = null;
    notifyListeners();
    try {
      final uid = _autenticacao.usuarioAtual?.uid;
      if (uid == null) throw StateError('Entre na sua conta.');
      await _repositorio.atualizarStatus(item, uid, status);
      anuncios = await _repositorio.listarDoUsuario(uid);
      return true;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      notifyListeners();
      return false;
    } finally {
      processando = false;
      notifyListeners();
    }
  }

  Future<bool> excluir(Publicacao item) async {
    if (processando) return false;
    processando = true;
    erro = null;
    aviso = null;
    notifyListeners();
    try {
      final uid = _autenticacao.usuarioAtual?.uid;
      if (uid == null) throw StateError('Entre na sua conta.');
      aviso = await _repositorio.excluir(item, uid);
      anuncios = await _repositorio.listarDoUsuario(uid);
      return true;
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      return false;
    } finally {
      processando = false;
      notifyListeners();
    }
  }
}
