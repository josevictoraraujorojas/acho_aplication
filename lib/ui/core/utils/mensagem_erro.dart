import 'package:firebase_auth/firebase_auth.dart';

/// Erros indicativos de que uma sessão anterior não pode mais acessar o Auth.
/// Uma troca de e-mail confirmada pode invalidar a sessão antiga.
bool sessaoPrecisaSerRenovada(Object erro) =>
    erro is FirebaseAuthException &&
    (erro.code == 'user-token-expired' ||
        erro.code == 'invalid-user-token' ||
        erro.code == 'user-signed-out');

/// Tradução de mensagens técnicas sem expor detalhes internos.
String mensagemErro(Object erro) {
  if (erro is FirebaseAuthException) {
    switch (erro.code) {
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'requires-recent-login':
        return 'Por segurança, entre novamente na sua conta antes '
            'de alterar os dados da conta.';
      case 'user-token-expired':
      case 'invalid-user-token':
      case 'user-signed-out':
        return 'Sua sessão precisa ser renovada. Entre novamente com '
            'seu e-mail atualizado e a senha da conta.';
      case 'invalid-email':
        return 'Informe um e-mail válido.';
      case 'weak-password':
        return 'Escolha uma senha mais segura.';
      case 'user-mismatch':
        return 'Confirme a identidade usando a mesma conta do Achô.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente novamente mais tarde.';
      case 'network-request-failed':
        return 'Verifique sua conexão e tente novamente.';
      case 'invalid-verification-code':
        return 'O código SMS informado está incorreto.';
      case 'session-expired':
      case 'code-expired':
        return 'O código expirou. Solicite um novo.';
      case 'credential-already-in-use':
        return 'Este telefone já está vinculado a outra conta.';
      case 'provider-already-linked':
        return 'Este telefone já está vinculado à sua conta.';
      case 'operation-not-allowed':
        return 'Ative este método de acesso no Firebase Console.';
    }
  }
  if (erro is FirebaseException && erro.code == 'permission-denied') {
    return 'Acesso não autorizado. Verifique as regras do Firebase.';
  }
  return 'Não foi possível concluir a operação. Tente novamente.';
}
