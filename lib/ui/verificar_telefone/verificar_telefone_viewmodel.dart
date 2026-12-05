import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../core/utils/mensagem_erro.dart';

class VerificarTelefoneViewModel extends ChangeNotifier {
  VerificarTelefoneViewModel(this._autenticacao, this._usuarios);
  final AutenticacaoRepository _autenticacao;
  final UsuarioRepository _usuarios;

  bool _carregando = false;
  bool _confirmado = false;
  String? _erro;
  String? _verificacaoId;
  String? _telefone;

  bool get carregando => _carregando;
  bool get confirmado => _confirmado;
  bool get codigoEnviado => _verificacaoId != null;
  String? get erro => _erro;
  String? get telefone => _telefone;

  /// Retoma a gravação do e-mail corrigido quando o usuário chega à
  /// etapa de telefone. O endereço já foi verificado no Authentication;
  /// portanto, não é necessário cadastrar ou confirmar o e-mail novamente.
  Future<String?> obterTelefonePendente() async {
    final usuario = _autenticacao.usuarioAtual;
    if (usuario == null) return null;
    _erro = null;

    if (usuario.emailVerificado) {
      try {
        await _usuarios.atualizarEmailVerificado(usuario);
      } catch (falha) {
        _erro = 'Não foi possível sincronizar o perfil: '
            '${mensagemErro(falha)}';
        notifyListeners();
      }
    }

    try {
      final perfil = await _usuarios.buscar(usuario.uid);
      return perfil?.telefonePendente;
    } catch (falha) {
      _erro = 'Não foi possível consultar o perfil: '
          '${mensagemErro(falha)}';
      notifyListeners();
      return null;
    }
  }

  Future<void> enviarCodigo(String telefone) async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    _telefone = telefone;
    _verificacaoId = null;
    notifyListeners();
    try {
      await _autenticacao.solicitarSms(
        telefone: telefone,
        codigoEnviado: (id) {
          _verificacaoId = id;
          _carregando = false;
          notifyListeners();
        },
        confirmadoAutomaticamente: () async {
          await _persistirTelefone();
          _carregando = false;
          notifyListeners();
        },
        erro: (e) {
          _erro = mensagemErro(e);
          _carregando = false;
          notifyListeners();
        },
      );
    } catch (e) {
      _erro = mensagemErro(e);
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> confirmarCodigo(String codigo) async {
    if (_carregando) return;
    if (_verificacaoId == null) {
      _erro = 'Solicite o envio do código primeiro.';
      notifyListeners();
      return;
    }
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await _autenticacao.confirmarSms(_verificacaoId!, codigo.trim());
      await _persistirTelefone();
    } catch (e) {
      _erro = mensagemErro(e);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> _persistirTelefone() async {
    final usuario = _autenticacao.usuarioAtual;
    if (usuario == null) throw StateError('Faça login novamente.');
    await _usuarios.garantirPerfil(usuario);
    await _usuarios.salvarTelefoneVerificado(usuario);
    _confirmado = true;
    notifyListeners();
  }
}
