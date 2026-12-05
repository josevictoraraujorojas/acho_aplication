import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../core/utils/mensagem_erro.dart';

class CadastroViewModel extends ChangeNotifier {
  CadastroViewModel({
    required AutenticacaoRepository autenticacaoRepository,
  }) : _autenticacao = autenticacaoRepository;

  final AutenticacaoRepository _autenticacao;
  bool _aceitouTermos = false;
  bool _carregando = false;
  String? _erro;
  String? _aviso;

  String? get aviso => _aviso;
  bool get aceitouTermos => _aceitouTermos;
  bool get carregando => _carregando;
  String? get erro => _erro;

  void definirAceiteTermos(bool valor) {
    if (_aceitouTermos == valor) return;
    _aceitouTermos = valor;
    notifyListeners();
  }

  String? validarNome(String? valor) =>
      valor == null || valor.trim().isEmpty ? 'Informe seu nome completo.' : null;

  String? validarEmail(String? valor) {
    final email = valor?.trim() ?? '';
    if (email.isEmpty) return 'Informe seu e-mail.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  String? validarSenha(String? valor) {
    if (valor == null || valor.isEmpty) return 'Informe uma senha.';
    if (valor.length < 8) return 'Use pelo menos 8 caracteres.';
    return null;
  }

  String? validarConfirmacaoSenha(String? valor, String senha) {
    if (valor == null || valor.isEmpty) return 'Confirme sua senha.';
    if (valor != senha) return 'As senhas não coincidem.';
    return null;
  }

  Future<UsuarioAutenticado?> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    if (_carregando) return null;
    if (!_aceitouTermos) {
      _erro = 'Aceite os termos de uso para continuar.';
      notifyListeners();
      return null;
    }

    _carregando = true;
    _erro = null;
    notifyListeners();

    _aviso = null;
    late final UsuarioAutenticado criado;
    try {
      try {
        criado = await _autenticacao.cadastrar(
          nome: nome,
          email: email,
          senha: senha,
        );
      } catch (e) {
        _erro = mensagemErro(e);
        return null;
      }

      // A verificação é a primeira operação após a criação da conta.
      // O Firestore não deve impedir o envio do link.
      try {
        await _autenticacao.enviarVerificacaoEmail();
      } catch (e) {
        _aviso = 'A conta foi criada, mas não conseguimos enviar o e-mail '
            'de verificação: ${mensagemErro(e)} Use "Reenviar link" nesta tela.';
      }

      // O nome é salvo no Firebase Authentication para poder criar
      // o perfil definitivo somente após a confirmação do SMS.
      try {
        await _autenticacao.atualizarNome(nome);
      } catch (_) {
        _aviso ??= 'Sua conta foi criada, mas não foi possível salvar '
            'seu nome agora. Você poderá completá-lo no perfil.';
      }

      return criado;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
