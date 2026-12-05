import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../core/utils/mensagem_erro.dart';

/// Confirmação de e-mail como parte do cadastro, sem redirecionar ao login.
class VerificarEmailViewModel extends ChangeNotifier {
  VerificarEmailViewModel(this._autenticacao, this._usuarios) {
    _uidDoCadastro = _autenticacao.usuarioAtual?.uid;
  }

  final AutenticacaoRepository _autenticacao;
  final UsuarioRepository _usuarios;

  String? _uidDoCadastro;
  String? _emailPendente;
  String? _erro;
  String? _aviso;
  bool _carregando = false;
  bool _verificado = false;
  bool _requerNovoLogin = false;

  bool get carregando => _carregando;
  bool get verificado => _verificado;
  bool get requerNovoLogin => _requerNovoLogin;
  String? get erro => _erro;
  String? get aviso => _aviso;
  String? get emailPendente => _emailPendente;
  String get email => _autenticacao.usuarioAtual?.email ?? '';

  /// Recupera o endereço pendente do perfil para manter a correção
  /// mesmo que o app seja reiniciado.
  Future<void> carregarEmailPendente() async {
    final usuario = _autenticacao.usuarioAtual;
    if (usuario == null || _emailPendente != null) return;
    try {
      final perfil = await _usuarios.buscar(usuario.uid);
      final pendente = perfil?.emailPendente;

      // Se há uma correção ainda diferente do e-mail no Authentication,
      // preserva-a mesmo quando o e-mail antigo já estava verificado.
      if (pendente != null && pendente.isNotEmpty &&
          pendente.toLowerCase() != usuario.email.toLowerCase()) {
        _emailPendente = pendente;
        notifyListeners();
        return;
      }

      // Caso o Auth tenha confirmado o mesmo endereço pendente,
      // promove esse e-mail no Firestore e remove a pendência.
      if (usuario.emailVerificado &&
          (perfil == null || perfil.email != usuario.email ||
              perfil.emailPendente != null)) {
        await _usuarios.atualizarEmailVerificado(usuario);
      }
    } catch (_) {
      // A indisponibilidade do Firestore não bloqueia a verificação do Auth.
    }
  }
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
      return 'Informe o endereço para o qual foi enviado o link.';
    }
    return null;
  }

  String? validarSenhaParaConfirmacao(String? valor) =>
      valor == null || valor.isEmpty ? 'Digite a senha do cadastro.' : null;

  Future<bool> alterarEmail(String novoEmail) async {
    if (_carregando) return false;
    final erroValidacao = validarNovoEmail(novoEmail);
    if (erroValidacao != null) {
      _erro = erroValidacao;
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
      try {
        final usuario = _autenticacao.usuarioAtual;
        if (usuario != null) {
          await _usuarios.salvarEmailPendente(usuario, endereco);
        }
      } catch (_) {
        _aviso = 'O link foi enviado, mas o endereço pendente não pôde '
            'ser salvo no Firestore. A verificação continua disponível.';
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

  /// Verificação padrão, quando não houve alteração de e-mail.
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
        _erro = 'O link do novo e-mail ainda não foi confirmado. '
            'Confirme o endereço solicitado antes de continuar.';
        return false;
      }
      if (!_verificado) {
        _erro = _emailPendente != null
            ? 'Confirme o link recebido no novo e-mail e atualize sua sessão '
                'nesta própria tela.'
            : 'O e-mail ainda não foi confirmado. Abra o link recebido.';
        return false;
      }

      await _sincronizarPerfil();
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

  /// Uma troca confirmada pode invalidar a sessão antiga. Faz uma nova
  /// autenticação na MESMA tela de cadastro e valida o UID original.
  /// Não cria nova conta, nem guarda a senha após a operação.
  Future<bool> concluirCadastroComEmailCorrigido({
    required String emailCorrigido,
    required String senha,
  }) async {
    if (_carregando) return false;
    final erroEndereco = validarEmailParaConfirmacao(emailCorrigido);
    final erroSenha = validarSenhaParaConfirmacao(senha);
    if (erroEndereco != null || erroSenha != null) {
      _erro = erroEndereco ?? erroSenha;
      notifyListeners();
      return false;
    }

    _carregando = true;
    _erro = null;
    _aviso = null;
    notifyListeners();

    try {
      final usuario = await _autenticacao.entrar(emailCorrigido.trim(), senha);
      if (_uidDoCadastro != null && usuario.uid != _uidDoCadastro) {
        await _autenticacao.sair();
        _erro = 'Esse endereço pertence a outra conta. '
            'Utilize o e-mail corrigido do seu cadastro.';
        return false;
      }

      _uidDoCadastro ??= usuario.uid;
      _verificado = await _autenticacao.conferirEmail();
      if (_verificado &&
          _autenticacao.usuarioAtual?.email.toLowerCase() !=
              emailCorrigido.trim().toLowerCase()) {
        _verificado = false;
        _erro = 'O Firebase ainda não confirmou este endereço na conta.';
        return false;
      }
      if (!_verificado) {
        _erro = 'O novo e-mail ainda não foi confirmado. '
            'Abra o link e tente novamente.';
        return false;
      }

      await _sincronizarPerfil();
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

  Future<void> _sincronizarPerfil() async {
    final UsuarioAutenticado? usuario = _autenticacao.usuarioAtual;
    if (usuario == null) return;
    try {
      await _usuarios.atualizarEmailVerificado(usuario);
    } catch (falha) {
      // A confirmação do Authentication permanece válida.
      // Exibimos a causa compreensível sem expor dados privados.
      _aviso = 'E-mail confirmado, mas não foi possível sincronizar '
          'o perfil no Firestore: ${mensagemErro(falha)} '
          'A sincronização será tentada novamente na próxima etapa.';
    }
  }

  Future<bool> reenviar() async {
    if (_carregando) return false;
    if (_requerNovoLogin) {
      _erro = 'Atualize sua sessão com a senha do cadastro antes de reenviar.';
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

}
