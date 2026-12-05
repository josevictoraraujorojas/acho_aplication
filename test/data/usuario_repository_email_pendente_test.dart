import 'package:flutter_test/flutter_test.dart';

import 'package:acho_aplication/data/repositories/usuario_repository.dart';
import 'package:acho_aplication/data/services/firestore_usuario_service.dart';
import 'package:acho_aplication/domain/models/usuario_autenticado.dart';

class _FirestoreUsuarioTeste extends Fake implements FirestoreUsuarioService {
  Map<String, dynamic>? documento;
  int criacoes = 0;
  int atualizacoes = 0;

  @override
  Future<Map<String, dynamic>?> buscar(String uid) async => documento;

  @override
  Future<void> criarPerfilConfirmado({
    required String uid,
    required String nome,
    required String email,
    required String telefone,
  }) async {
    criacoes++;
    documento = {
      'uid': uid,
      'nome': nome,
      'email': email,
      'telefone': telefone,
    };
  }

  @override
  Future<void> atualizarPerfilConfirmado({
    required String uid,
    required String nome,
    required String email,
    required String telefone,
  }) async {
    atualizacoes++;
    documento = {
      'uid': uid,
      'nome': nome,
      'email': email,
      'telefone': telefone,
    };
  }
}

void main() {
  const incompleto = UsuarioAutenticado(
    uid: 'usuario1',
    email: 'email@exemplo.com',
    emailVerificado: false,
  );
  const completo = UsuarioAutenticado(
    uid: 'usuario1',
    nome: 'Pessoa teste',
    email: 'email@exemplo.com',
    emailVerificado: true,
    telefoneVerificado: '+5564999999999',
  );

  test('Não cria Firestore antes de verificar email e telefone', () async {
    final servico = _FirestoreUsuarioTeste();
    final repositorio = UsuarioRepository(servico);

    await expectLater(repositorio.concluirCadastro(incompleto), throwsStateError);
    expect(servico.criacoes, 0);
    expect(servico.atualizacoes, 0);
  });

  test('Cria perfil com ambos os contatos verificados', () async {
    final servico = _FirestoreUsuarioTeste();
    final repositorio = UsuarioRepository(servico);

    await repositorio.concluirCadastro(completo);
    expect(servico.criacoes, 1);
    expect(servico.documento!['nome'], 'Pessoa teste');
    expect(servico.documento!['email'], 'email@exemplo.com');
    expect(servico.documento!['telefone'], '+5564999999999');
  });

  test('Repetir conclusão não recria perfil existente', () async {
    final servico = _FirestoreUsuarioTeste();
    final repositorio = UsuarioRepository(servico);

    await repositorio.concluirCadastro(completo);
    await repositorio.concluirCadastro(completo);

    expect(servico.criacoes, 1);
    expect(servico.atualizacoes, 0);
  });

  test('Perfil legado incompleto é convertido após as confirmações', () async {
    final servico = _FirestoreUsuarioTeste()
      ..documento = {
        'uid': 'usuario1',
        'nome': 'Pessoa teste',
        'email': null,
        'emailPendente': 'email@exemplo.com',
        'telefone': null,
        'telefonePendente': '+5564999999999',
        'criadoEm': 'preservado',
      };
    final repositorio = UsuarioRepository(servico);

    await repositorio.concluirCadastro(completo);

    expect(servico.atualizacoes, 1);
    expect(servico.documento!['email'], 'email@exemplo.com');
    expect(servico.documento!['telefone'], '+5564999999999');
    expect(servico.documento!.containsKey('emailPendente'), isFalse);
  });
}
