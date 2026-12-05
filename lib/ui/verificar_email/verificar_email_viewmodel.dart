import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../core/utils/mensagem_erro.dart';

/// Primeira etapa do cadastro: o Firestore ainda não possui perfil.
/// Toda confirmação depende do Firebase Authentication.
class VerificarEmailViewModel extends ChangeNotifier {
  VerificarEmailViewModel(this._autenticacao) {
    _uidDoCadastro = _autenticacao.usuarioAtual?.uid;
  }

  final AutenticacaoRepository _autenticacao;
  String? _uidDoCadastro;
  String? _emailPendente;
  bool _carregando = false;
  bool _verificado = false;
  bool _requerNovoLogin = false;
  String? _erro;
  String? _aviso;

  bool get carregando => _carregando;
  bool get verificado => _verificado;
  bool get requerNovoLogin => _requerNovoLogin;
  String? get erro => _erro;
  String? get aviso => _aviso;
  String? get emailPendente => _emailPendente;
  String get email => _autenticacao.usuarioAtual?.email ?? '';
  bool get telefoneVerificado =>
      _autenticacao.usuarioAtual?.telefoneVerificado != null;

  String? validarNovoEmail(String? valor) {
    final endereco = (valor ?? '').trim();
    if (endereco.isEmpty) return 'Informe o novo e-mail.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(endereco)) {
      return 'Informe um e-mail válido.';
    }
    if (endereco.toLowerCase() == email.trim().toLowerCase()) {
      return 'Informe um e-mail diferente do atual.';
    }
    return null;
  }

  String? validarEmailParaConfirmacao(String? valor) {
    final endereco = (valor ?? '').trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(endereco)) {
      return 'Informe um e-mail válido.';
    }
    if (_emailPendente != null &&
        endereco.toLowerCase() != _emailPendente!.toLowerCase()) {
      return 'Informe o endereço para o qual enviamos o link.';
    }
    return null;
  }

  String? validarSenhaParaConfirmacao(String? valor) =>
      valor == null || valor.isEmpty
          ? 'Digite a senha criada no cadastro.'
          : null;

  /// Envia o link ao novo endereço sem escrever no Firestore.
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

  /// Confere a verificação do Auth; não cria o documento de usuário.
  Future<bool> conferir() async {
    if (_carregando) return false;
    _carregando = true;
    _erro = null;
    _aviso = null;
    notifyListeners();
    try {
      _verificado = await _autenticacao.conferirEmail();
      if (_verificado && _emailPendente != null &&
          _autenticacao.usuarioAtual?.email.toLowerCase() !=
              _emailPendente!.toLowerCase()) {
        _verificado = false;
        _erro = 'O novo endereço ainda não foi confirmado. '
            'Abra o link enviado para esse e-mail.';
        return false;
      }
      if (!_verificado) {
        _erro = 'O e-mail ainda não foi confirmado. '
            'Abra o link recebido e tente novamente.';
        return false;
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

  /// Renovação da sessão na mesma tela apenas quando o Auth exigir.
  /// Verifica o UID original; não cria outra conta nem grava no Firestore.
  Future<bool> concluirCadastroComEmailCorrigido({
    required String emailCorrigido,
    required String senha,
  }) async {
    if (_carregando) return false;
    final endereco = emailCorrigido.trim();
    final validacao = validarEmailParaConfirmacao(endereco) ??
        validarSenhaParaConfirmacao(senha);
    if (validacao != null) {
      _erro = validacao;
      notifyListeners();
      return false;
    }

    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      final usuario = await _autenticacao.entrar(endereco, senha);
      if (_uidDoCadastro != null && usuario.uid != _uidDoCadastro) {
        await _autenticacao.sair();
        _erro = 'O e-mail informado pertence a outra conta.';
        return false;
      }
      _uidDoCadastro ??= usuario.uid;
      _verificado = await _autenticacao.conferirEmail();
      if (!_verificado ||
          _autenticacao.usuarioAtual?.email.toLowerCase() !=
              endereco.toLowerCase()) {
        _verificado = false;
        _erro = 'Confirme o link enviado ao endereço corrigido.';
        return false;
      }
      _emailPendente = null;
      _requerNovoLogin = false;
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

  Future<bool> reenviar() async {
    if (_carregando) return false;
    if (_requerNovoLogin) {
      _erro = 'Atualize a sessão com a senha do cadastro para continuar.';
      notifyListeners();
      return false;
    }
    _carregando = true;
    _erro = null;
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
}
