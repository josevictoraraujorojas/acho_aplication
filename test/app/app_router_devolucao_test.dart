import 'package:acho_aplication/app/app_router.dart';
import 'package:acho_aplication/domain/models/publicacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('A rota de solicitação retorna um resultado booleano', () {
    final publicacao = Publicacao(
      id: 'objeto',
      titulo: 'Garrafa',
      descricao: '',
      local: 'Biblioteca',
      tipo: TipoPublicacao.achado,
      criadoEm: DateTime(2026, 12, 7),
      usuarioId: 'publicador',
      nomePublicador: 'Publicador',
    );

    final rota = AppRouter.gerarRota(
      RouteSettings(
        name: AppRouter.solicitarDevolucao,
        arguments: publicacao,
      ),
    );

    expect(rota, isA<MaterialPageRoute<bool>>());
  });
}
