import 'package:flutter/foundation.dart';

import '../../data/repositories/autenticacao_repository.dart';
import '../../data/repositories/usuario_repository.dart';
import '../../domain/models/usuario_autenticado.dart';
import '../core/utils/mensagem_erro.dart';

class CadastroViewModel extends ChangeNotifier {
  CadastroViewModel({
    required AutenticacaoRepository autenticacaoRepository,
    required UsuarioRepository usuarioRepository,
  })  : _autenticacao = autenticacaoRepository,
        _usuarios = usuarioRepository;

  final AutenticacaoRepository _autenticacao;
  final UsuarioRepository _usuarios;
  bool _aceitouTermos = false;
  bool _carregando = false;
  String? _erro;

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

  String? validarTelefone(String? valor) {
    final digitos = (valor ?? '').replaceAll(RegExp(r'\D'), '');
    if (digitos.isEmpty) return 'Informe seu telefone.';
    if (digitos.length != 11) return 'Informe DDD e celular com 11 dígitos.';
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
    required String telefone,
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

    UsuarioAutenticado? criado;
    try {
      criado = await _autenticacao.cadastrar(
        nome: nome, email: email, senha: senha,
      );
      await _usuarios.garantirPerfil(
        criado,
        nome: nome,
        telefonePendente: '+55${telefone.replaceAll(RegExp(r'\D'), '')}',
      );
      await _autenticacao.enviarVerificacaoEmail();
      return criado;
    } catch (e) {
      _erro = criado == null
          ? mensagemErro(e)
          : 'A conta foi criada, mas a configuração não foi concluída. '
              'Entre com e-mail e senha para continuar.';
      return null;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }
}
