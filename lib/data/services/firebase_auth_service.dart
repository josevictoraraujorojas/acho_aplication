import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// SDK de autenticação: nenhum widget acessa o Firebase diretamente.
class FirebaseAuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;
  ConfirmationResult? _confirmacaoWeb;
  Future<void>? _inicializacaoGoogle;

  User? get usuarioAtual => _auth.currentUser;

  Future<UserCredential> cadastrar(String email, String senha) =>
      _auth.createUserWithEmailAndPassword(email: email, password: senha);

  Future<UserCredential> entrar(String email, String senha) =>
      _auth.signInWithEmailAndPassword(email: email, password: senha);

  Future<UserCredential> entrarGoogle() async {
    if (kIsWeb) {
      return _auth.signInWithPopup(GoogleAuthProvider());
    }
    _inicializacaoGoogle ??= GoogleSignIn.instance.initialize();
    await _inicializacaoGoogle;
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw UnsupportedError('A autenticação Google não está disponível.');
    }
    final conta = await GoogleSignIn.instance.authenticate();
    final credencial = GoogleAuthProvider.credential(
      idToken: conta.authentication.idToken,
    );
    return _auth.signInWithCredential(credencial);
  }

  Future<void> atualizarNome(String nome) =>
      _auth.currentUser!.updateDisplayName(nome);

  Future<void> enviarVerificacaoEmail() =>
      _auth.currentUser!.sendEmailVerification();

  /// Envia o link ao novo e-mail; o atual só muda depois da confirmação.
  Future<void> solicitarAlteracaoEmail(String novoEmail) =>
      _auth.currentUser!.verifyBeforeUpdateEmail(novoEmail);

  Future<void> recarregarUsuario() async {
    final usuario = _auth.currentUser;
    if (usuario == null) throw StateError('Nenhum usuário autenticado.');
    await usuario.reload();
    await _auth.currentUser!.getIdToken(true);
  }

  Future<void> enviarRecuperacao(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> redefinirSenha(String codigo, String novaSenha) =>
      _auth.confirmPasswordReset(code: codigo, newPassword: novaSenha);

  Future<void> enviarSms({
    required String telefone,
    required void Function(String) codigoEnviado,
    required Future<void> Function() confirmadoAutomaticamente,
    required void Function(Object) falha,
  }) async {
    final usuario = _auth.currentUser;
    if (usuario == null) throw StateError('Faça login para verificar o telefone.');

    if (kIsWeb) {
      _confirmacaoWeb = await usuario.linkWithPhoneNumber(telefone);
      codigoEnviado('web');
      return;
    }

    await _auth.verifyPhoneNumber(
      phoneNumber: telefone,
      verificationCompleted: (credencial) async {
        try {
          await usuario.linkWithCredential(credencial);
          await usuario.reload();
          await usuario.getIdToken(true);
          await confirmadoAutomaticamente();
        } catch (erro) {
          falha(erro);
        }
      },
      verificationFailed: falha,
      codeSent: (id, _) => codigoEnviado(id),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<void> confirmarSms(String id, String codigo) async {
    if (kIsWeb) {
      final confirmacao = _confirmacaoWeb;
      if (confirmacao == null) throw StateError('Solicite outro código SMS.');
      await confirmacao.confirm(codigo);
      _confirmacaoWeb = null;
    } else {
      final credencial = PhoneAuthProvider.credential(
        verificationId: id,
        smsCode: codigo,
      );
      await _auth.currentUser!.linkWithCredential(credencial);
    }
    await _auth.currentUser!.reload();
    await _auth.currentUser!.getIdToken(true);
  }

  Future<void> reautenticar({String? senha}) async {
    final usuario = _auth.currentUser;
    if (usuario == null) throw StateError('Sua sessão terminou.');
    final uid = usuario.uid;
    if (usuario.providerData.any((p) => p.providerId == 'password')) {
      if (senha == null || senha.isEmpty || usuario.email == null) {
        throw StateError('Informe a senha atual.');
      }
      await usuario.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: usuario.email!, password: senha),
      );
    } else if (usuario.providerData.any((p) => p.providerId == 'google.com')) {
      if (kIsWeb) {
        await usuario.reauthenticateWithPopup(GoogleAuthProvider());
      } else {
        _inicializacaoGoogle ??= GoogleSignIn.instance.initialize();
        await _inicializacaoGoogle;
        if (!GoogleSignIn.instance.supportsAuthenticate()) {
          throw StateError('A autenticação Google não está disponível.');
        }
        final conta = await GoogleSignIn.instance.authenticate();
        final token = conta.authentication.idToken;
        if (token == null) {
          throw StateError('Não foi possível confirmar sua conta Google.');
        }
        await usuario.reauthenticateWithCredential(
          GoogleAuthProvider.credential(idToken: token),
        );
      }
    } else {
      throw StateError('Este método de acesso não permite confirmar a identidade nesta tela.');
    }
    if (_auth.currentUser?.uid != uid) {
      throw StateError('Sua sessão mudou. Entre novamente.');
    }
    await recarregarUsuario();
  }

  Future<void> alterarSenha(String atual, String nova) async {
    final usuario = _auth.currentUser;
    if (usuario == null || usuario.email == null ||
        !usuario.providerData.any((p) => p.providerId == 'password')) {
      throw StateError('Esta conta não possui senha cadastrada.');
    }
    await usuario.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: usuario.email!, password: atual),
    );
    await usuario.updatePassword(nova);
  }

  Future<void> enviarSmsAlteracao({
    required String telefone,
    required void Function(String) codigoEnviado,
    required Future<void> Function(Future<void> Function()) automatico,
    required void Function(Object) falha,
  }) async {
    final usuario = _auth.currentUser;
    if (usuario == null || usuario.phoneNumber == null) {
      throw StateError('Entre com sua conta verificada.');
    }
    if (kIsWeb) {
      throw StateError('Altere seu telefone pelo aplicativo mobile.');
    }
    final uid = usuario.uid;
    await _auth.verifyPhoneNumber(
      phoneNumber: telefone,
      verificationCompleted: (credencial) async {
        await automatico(() => _atualizarTelefone(uid, credencial));
      },
      verificationFailed: falha,
      codeSent: (id, _) => codigoEnviado(id),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<void> confirmarSmsAlteracao(String id, String codigo) async {
    final usuario = _auth.currentUser;
    if (usuario == null) throw StateError('Sua sessão terminou.');
    await _atualizarTelefone(
      usuario.uid,
      PhoneAuthProvider.credential(verificationId: id, smsCode: codigo),
    );
  }

  Future<void> _atualizarTelefone(
    String uid, PhoneAuthCredential credencial,
  ) async {
    final usuario = _auth.currentUser;
    if (usuario == null || usuario.uid != uid) {
      throw StateError('Sua sessão mudou. Entre novamente.');
    }
    await usuario.updatePhoneNumber(credencial);
    await recarregarUsuario();
  }

  Future<void> sair() async {
    await _auth.signOut();
    if (!kIsWeb && _inicializacaoGoogle != null) {
      await GoogleSignIn.instance.signOut();
    }
  }
}
