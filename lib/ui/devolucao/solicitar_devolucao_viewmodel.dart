import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/devolucoes_repository.dart';
import '../../domain/models/publicacao.dart';
import '../core/utils/mensagem_erro.dart';

class SolicitarDevolucaoViewModel extends ChangeNotifier {
  SolicitarDevolucaoViewModel(this._repositorio, this._autenticacao, this.publicacao);

  final DevolucoesRepository _repositorio;
  final AutenticacaoRepository _autenticacao;
  final Publicacao publicacao;

  String mensagem = '';
  bool confirmou = false;
  bool autorizou = false;
  bool enviando = false;
  String? erro;
  bool _descartado = false;

  String? get telefone => _autenticacao.usuarioAtual?.telefoneVerificado;

  bool get podeEnviar => !enviando && confirmou && autorizou &&
      mensagem.trim().isNotEmpty && mensagem.trim().length <= 1000 &&
      telefone != null && publicacao.foiAchado &&
      publicacao.status == 'ativo' && !publicacao.emDevolucao &&
      publicacao.usuarioId != _autenticacao.usuarioAtual?.uid;

  void alterarMensagem(String valor) {
    mensagem = valor;
    notifyListeners();
  }

  void confirmarPropriedade(bool valor) {
    confirmou = valor;
    notifyListeners();
  }

  void autorizarContato(bool valor) {
    autorizou = valor;
    notifyListeners();
  }

  Future<String?> enviar() async {
    if (!podeEnviar) return null;
    final usuario = _autenticacao.usuarioAtual;
    if (usuario == null || telefone == null) return null;
    enviando = true;
    erro = null;
    notifyListeners();
    try {
      return await _repositorio.solicitar(
        publicacaoId: publicacao.id,
        solicitanteId: usuario.uid,
        mensagem: mensagem,
        telefoneVerificado: telefone!,
        autorizaContato: autorizou,
      );
    } catch (falha) {
      erro = falha is StateError ? falha.message : mensagemErro(falha);
      return null;
    } finally {
      enviando = false;
      if (!_descartado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
