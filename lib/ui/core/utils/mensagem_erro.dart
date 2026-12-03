import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Tradução de mensagens técnicas sem expor detalhes internos.
String mensagemErro(Object erro) {
  if (erro is FirebaseAuthException) {
    switch (erro.code) {
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'requires-recent-login':
        return 'Por segurança, saia e entre novamente com sua conta '
            'antes de alterar o e-mail.';
      case 'invalid-email':
        return 'Informe um e-mail válido.';
      case 'weak-password':
        return 'Escolha uma senha mais segura.';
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
