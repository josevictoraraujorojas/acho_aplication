import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../core/utils/mensagem_erro.dart';

/// Estado e ações da etapa de confirmação do e-mail.
/// Nenhum acesso ao SDK Firebase é realizado pela View.
class VerificarEmailViewModel extends ChangeNotifier {
  VerificarEmailViewModel(this._autenticacao, this._usuarios);

  final AutenticacaoRepository _autenticacao;
  final UsuarioRepository _usuarios;

  bool _carregando = false;
  bool _verificado = false;
  String? _erro;
  String? _aviso;
  String? _emailPendente;
  bool _requerNovoLogin = false;

  bool get requerNovoLogin => _requerNovoLogin;
  bool get carregando => _carregando;
  bool get verificado => _verificado;
  String? get erro => _erro;
  String? get aviso => _aviso;
  String? get emailPendente => _emailPendente;
  String get email => _autenticacao.usuarioAtual?.email ?? '';

  String? validarNovoEmail(String? valor) {
    final novoEmail = (valor ?? '').trim();
    if (novoEmail.isEmpty) return 'Informe o novo e-mail.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(novoEmail)) {
      return 'Informe um e-mail válido.';
    }
    if (novoEmail.toLowerCase() == email.trim().toLowerCase()) {
      return 'Informe um e-mail diferente do atual.';
    }
    return null;
  }

  /// Solicita a troca sem alterar o endereço atual até que o usuário
  /// confirme o link recebido no NOVO endereço.
  Future<bool> alterarEmail(String novoEmail) async {
    if (_carregando) return false;
    final validacao = validarNovoEmail(novoEmail);
    if (validacao != null) {
      _erro = validacao;
      notifyListeners();
      return false;
    }

    _carregando = true;
    _erro = null;
    _aviso = null;
    _requerNovoLogin = false;
    notifyListeners();

    try {
      final endereco = novoEmail.trim();
      await _autenticacao.solicitarAlteracaoEmail(endereco);
      _emailPendente = endereco;
      return true;
    } catch (falha) {
      _requerNovoLogin = sessaoPrecisaSerRenovada(falha);
      _erro = mensagemErro(falha);
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> conferir() async {
    if (_carregando) return false;
    _carregando = true;
    _erro = null;
    _aviso = null;
    notifyListeners();

    try {
      _verificado = await _autenticacao.conferirEmail();
      if (!_verificado) {
        _erro = _emailPendente != null
            ? 'Se você já confirmou o link do novo e-mail, entre novamente '
                'com esse endereço e sua senha para atualizar a sessão.'
            : 'O e-mail ainda não foi confirmado. Abra o link recebido '
                'e tente novamente.';
        return false;
      }

      // Após o link, a mudança do e-mail já ocorreu no Authentication.
      // A atualização do Firestore é secundária: falhas não revogam a
      // confirmação que já aconteceu no Firebase Authentication.
      final UsuarioAutenticado? usuario = _autenticacao.usuarioAtual;
      if (usuario != null) {
        try {
          await _usuarios.atualizarEmailVerificado(usuario);
        } catch (_) {
          _aviso = 'E-mail confirmado, mas não foi possível sincronizar '
              'o perfil agora. Tente novamente mais tarde.';
        }
      }
      _emailPendente = null;
      return true;
    } catch (falha) {
      _requerNovoLogin = sessaoPrecisaSerRenovada(falha);
      _erro = mensagemErro(falha);
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Se há um novo endereço aguardando confirmação, reenvia para ele.
  /// Caso contrário, reenvia a verificação para o endereço cadastrado.
  Future<bool> reenviar() async {
    if (_carregando) return false;
    if (_requerNovoLogin) {
      _erro = 'Entre novamente para continuar com o e-mail atualizado.';
      notifyListeners();
      return false;
    }
    _carregando = true;
    _erro = null;
    _aviso = null;
    notifyListeners();

    try {
      if (_emailPendente != null) {
        await _autenticacao.solicitarAlteracaoEmail(_emailPendente!);
      } else {
        await _autenticacao.enviarVerificacaoEmail();
      }
      return true;
    } catch (falha) {
      _requerNovoLogin = sessaoPrecisaSerRenovada(falha);
      _erro = mensagemErro(falha);
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Encerra a sessão antiga. A View navega para o login e informa
  /// o endereço digitado, sem guardar nem transportar a senha.
  Future<void> prepararNovoLogin() => _autenticacao.sair();

  Future<void> sair() => _autenticacao.sair();
}
