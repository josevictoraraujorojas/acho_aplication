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
  bool _telefoneVinculado = false;
  String? _erro;
  String? _verificacaoId;
  String? _telefone;

  bool get carregando => _carregando;
  bool get confirmado => _confirmado;
  bool get telefoneVinculado => _telefoneVinculado;
  bool get codigoEnviado => _verificacaoId != null;
  String? get erro => _erro;
  String? get telefone => _telefone;

  String? validarTelefone(String numero) {
    final digitos = numero.replaceAll(RegExp(r'\D'), '');
    final nacional = digitos.startsWith('55') && digitos.length == 13
        ? digitos.substring(2)
        : digitos;
    return RegExp(r'^\d{11}$').hasMatch(nacional)
        ? null
        : 'Informe um celular com DDD e 11 dígitos.';
  }

  String normalizarTelefone(String numero) {
    final digitos = numero.replaceAll(RegExp(r'\D'), '');
    final nacional = digitos.startsWith('55') && digitos.length == 13
        ? digitos.substring(2)
        : digitos;
    return '+55$nacional';
  }

  /// Retoma uma conta cujo SMS já foi confirmado, mas não persistido.
  Future<void> verificarSituacao() async {
    final usuario = _autenticacao.usuarioAtual;
    if (usuario == null) {
      _erro = 'Sua sessão terminou. Entre novamente para continuar.';
      notifyListeners();
      return;
    }
    _telefoneVinculado = usuario.telefoneVerificado != null;
    if (_telefoneVinculado) await concluirCadastro();
  }

  Future<void> enviarCodigo(String numero) async {
    if (_carregando) return;
    if (_autenticacao.usuarioAtual?.telefoneVerificado != null) {
      _telefoneVinculado = true;
      await concluirCadastro();
      return;
    }
    final validacao = validarTelefone(numero);
    if (validacao != null) {
      _erro = validacao;
      notifyListeners();
      return;
    }

    _carregando = true;
    _erro = null;
    _telefone = normalizarTelefone(numero);
    _verificacaoId = null;
    notifyListeners();

    try {
      await _autenticacao.solicitarSms(
        telefone: _telefone!,
        codigoEnviado: (id) {
          _verificacaoId = id;
          _carregando = false;
          notifyListeners();
        },
        confirmadoAutomaticamente: () async {
          try {
            _telefoneVinculado = true;
            await _finalizarPerfilConfirmado();
          } catch (falha) {
            _erro =
                'O número foi confirmado, mas não foi possível '
                    'concluir o perfil: ' +
                mensagemErro(falha);
          } finally {
            _carregando = false;
            notifyListeners();
          }
        },
        erro: (falha) {
          _erro = mensagemErro(falha);
          _carregando = false;
          notifyListeners();
        },
      );
    } catch (falha) {
      _erro = mensagemErro(falha);
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> confirmarCodigo(String codigo) async {
    if (_carregando) return;
    if (_autenticacao.usuarioAtual?.telefoneVerificado != null) {
      _telefoneVinculado = true;
      await concluirCadastro();
      return;
    }
    if (_verificacaoId == null) {
      _erro = 'Primeiro, solicite o código de verificação.';
      notifyListeners();
      return;
    }
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await _autenticacao.confirmarSms(_verificacaoId!, codigo.trim());
      _telefoneVinculado = true;
      await _finalizarPerfilConfirmado();
    } catch (falha) {
      if (_autenticacao.usuarioAtual?.telefoneVerificado != null) {
        _telefoneVinculado = true;
      }
      _erro = _telefoneVinculado
          ? 'Telefone confirmado, mas não foi possível concluir '
                    'o perfil: ' +
                mensagemErro(falha)
          : mensagemErro(falha);
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// Retenta salvar o perfil sem enviar outro código SMS.
  Future<void> concluirCadastro() async {
    if (_carregando) return;
    _carregando = true;
    _erro = null;
    notifyListeners();
    try {
      await _finalizarPerfilConfirmado();
    } catch (falha) {
      _erro =
          'Não foi possível salvar seu perfil: ' +
          mensagemErro(falha) +
          ' Tente novamente.';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> _finalizarPerfilConfirmado() async {
    final usuario = _autenticacao.usuarioAtual;
    if (usuario == null) {
      throw StateError('Sua sessão terminou. Entre novamente.');
    }
    _telefoneVinculado = usuario.telefoneVerificado != null;
    if (!usuario.emailVerificado || !_telefoneVinculado) {
      throw StateError('Confirme seu e-mail e telefone primeiro.');
    }
    await _usuarios.concluirCadastro(usuario);
    _confirmado = true;
    _erro = null;
    notifyListeners();
  }
}
