import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../core/utils/mensagem_erro.dart';

class AlterarTelefoneViewModel extends ChangeNotifier {
  AlterarTelefoneViewModel(this._auth, this._usuarios, this.telefone)
      : _uid = _auth.usuarioAtual?.uid;
  final AutenticacaoRepository _auth;
  final UsuarioRepository _usuarios;
  final String telefone;
  final String? _uid;
  bool enviando = false;
  bool confirmando = false;
  bool concluido = false;
  bool _descartado = false;
  int _tentativa = 0;
  String? _id;
  String? erro;
  bool get codigoEnviado => _id != null;
  bool get ocupado => enviando || confirmando;
  bool get telefoneAtualizado => _uid != null &&
      _auth.usuarioAtual?.uid == _uid &&
      _auth.usuarioAtual?.telefoneVerificado == telefone;

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  bool _valida(int tentativa) => !_descartado && tentativa == _tentativa &&
      _uid != null && _auth.usuarioAtual?.uid == _uid;

  Future<void> enviar() async {
    if (ocupado || concluido || telefoneAtualizado) return;
    final tentativa = ++_tentativa;
    if (!_valida(tentativa)) return;
    enviando = true;
    erro = null;
    _id = null;
    _avisar();
    try {
      await _auth.solicitarSmsAlteracao(
        telefone: telefone,
        codigoEnviado: (id) {
          if (!_valida(tentativa) || confirmando || concluido) return;
          _id = id;
          enviando = false;
          _avisar();
        },
        automatico: (aplicar) async {
          if (!_valida(tentativa) || confirmando || concluido) return;
          await _confirmar(aplicar);
        },
        erro: (falha) {
          if (!_valida(tentativa) || confirmando || concluido) return;
          erro = mensagemErro(falha);
          enviando = false;
          _avisar();
        },
      );
    } catch (falha) {
      if (_valida(tentativa) && !confirmando && !concluido) {
        erro = falha is StateError ? falha.message : mensagemErro(falha);
        enviando = false;
        _avisar();
      }
    }
  }

  Future<void> confirmar(String codigo) async {
    if (ocupado || concluido || !_valida(_tentativa)) return;
    if (telefoneAtualizado) {
      await _confirmar(() async {});
      return;
    }
    final id = _id;
    if (id == null || !RegExp(r'^\d{6}$').hasMatch(codigo)) {
      erro = 'Informe os seis dígitos enviados por SMS.';
      _avisar();
      return;
    }
    await _confirmar(() => _auth.confirmarSmsAlteracao(id, codigo));
  }

  Future<void> _confirmar(Future<void> Function() aplicar) async {
    confirmando = true;
    enviando = false;
    erro = null;
    _avisar();
    try {
      await aplicar();
      await _auth.recarregarUsuario();
      final usuario = _auth.usuarioAtual;
      if (usuario == null || usuario.uid != _uid ||
          usuario.telefoneVerificado != telefone) {
        throw StateError('O novo telefone ainda não foi confirmado.');
      }
      await _usuarios.concluirCadastro(usuario);
      concluido = true;
    } catch (falha) {
      erro = telefoneAtualizado
          ? 'Telefone confirmado. Tente sincronizar o perfil novamente.'
          : (falha is StateError ? falha.message : mensagemErro(falha));
    } finally {
      confirmando = false;
      _avisar();
    }
  }
}
