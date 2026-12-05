import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/data/services/firestore_usuario_service.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';

class _FirestoreUsuarioTeste extends Fake implements FirestoreUsuarioService {
  Map<String, dynamic>? documento;
  bool atualizouEmailPendente = false;
  bool promoveuEmail = false;

  @override
  Future<Map<String, dynamic>?> buscar(String uid) async => documento;

  @override
  Future<void> criar({
    required String uid,
    required String nome,
    required String? email,
    String? emailPendente,
    String? telefonePendente,
  }) async {
    documento = {
      'uid': uid,
      'nome': nome,
      'email': email,
      'emailPendente': emailPendente,
      'telefone': null,
      'telefonePendente': telefonePendente,
    };
  }

  @override
  Future<void> atualizarEmailPendente(String uid, String novoEmail) async {
    atualizouEmailPendente = true;
    documento!['emailPendente'] = novoEmail;
  }

  @override
  Future<void> atualizarEmailVerificado(String uid, String novoEmail) async {
    promoveuEmail = true;
    documento!['email'] = novoEmail;
    documento!['emailPendente'] = null;
  }
}

void main() {
  const usuarioNaoVerificado = UsuarioAutenticado(
    uid: 'usuario1',
    email: 'incorreto@exemplo.com',
    emailVerificado: false,
  );

  test('Cadastro cria e-mail pendente sem marcar como confirmado', () async {
    final servico = _FirestoreUsuarioTeste();
    final repositorio = UsuarioRepository(servico);

    await repositorio.garantirPerfil(
      usuarioNaoVerificado,
      nome: 'Pessoa teste',
      telefonePendente: '+5564999999999',
    );

    expect(servico.documento!['email'], isNull);
    expect(servico.documento!['emailPendente'], 'incorreto@exemplo.com');
    expect(servico.documento!['telefonePendente'], '+5564999999999');
  });

  test('Corrigir e-mail atualiza apenas o endereço pendente', () async {
    final servico = _FirestoreUsuarioTeste();
    final repositorio = UsuarioRepository(servico);

    await repositorio.salvarEmailPendente(
      usuarioNaoVerificado,
      'corrigido@exemplo.com',
    );

    expect(servico.atualizouEmailPendente, isTrue);
    expect(servico.documento!['email'], isNull);
    expect(servico.documento!['emailPendente'], 'corrigido@exemplo.com');
  });

  test('Após confirmação, promove o e-mail e limpa o pendente', () async {
    final servico = _FirestoreUsuarioTeste();
    final repositorio = UsuarioRepository(servico);
    await repositorio.salvarEmailPendente(
      usuarioNaoVerificado,
      'corrigido@exemplo.com',
    );

    const usuarioVerificado = UsuarioAutenticado(
      uid: 'usuario1',
      email: 'corrigido@exemplo.com',
      emailVerificado: true,
    );
    await repositorio.atualizarEmailVerificado(usuarioVerificado);

    expect(servico.promoveuEmail, isTrue);
    expect(servico.documento!['email'], 'corrigido@exemplo.com');
    expect(servico.documento!['emailPendente'], isNull);
  });

  test('Nunca promove um e-mail ainda não verificado', () async {
    final servico = _FirestoreUsuarioTeste();
    final repositorio = UsuarioRepository(servico);
    await repositorio.garantirPerfil(usuarioNaoVerificado);

    await expectLater(
      repositorio.atualizarEmailVerificado(usuarioNaoVerificado),
      throwsStateError,
    );
    expect(servico.promoveuEmail, isFalse);
    expect(servico.documento!['email'], isNull);
  });
}
