import 'package:acho_aplication/domain/models/solicitacao_devolucao.dart';
import 'package:flutter_test/flutter_test.dart';

SolicitacaoDevolucao solicitacao(StatusSolicitacaoDevolucao status) =>
    SolicitacaoDevolucao(
      id: 'objeto_0_solicitante',
      publicacaoId: 'objeto',
      publicadorId: 'publicador',
      solicitanteId: 'solicitante',
      tituloPublicacao: 'Garrafa',
      nomeSolicitante: 'Pessoa solicitante',
      mensagem: 'É minha garrafa.',
      cicloDevolucao: 0,
      status: status,
      criadoEm: null,
      atualizadoEm: null,
    );

void main() {
  test('Apenas o publicador responde a uma solicitação pendente', () {
    final item = solicitacao(StatusSolicitacaoDevolucao.pendente);
    expect(item.podeResponder('publicador'), isTrue);
    expect(item.podeResponder('solicitante'), isFalse);
    expect(item.podeResponder('terceiro'), isFalse);
    expect(item.podeConsultarContato('solicitante'), isFalse);
    expect(item.podeCancelar('solicitante'), isTrue);
  });

  test('O contato aprovado fica restrito aos participantes', () {
    final item = solicitacao(StatusSolicitacaoDevolucao.aprovada);
    expect(item.podeConsultarContato('solicitante'), isTrue);
    expect(item.podeConsultarContato('publicador'), isTrue);
    expect(item.podeConsultarContato('terceiro'), isFalse);
    expect(item.podeConfirmarEntrega('publicador'), isTrue);
    expect(item.podeConfirmarEntrega('solicitante'), isFalse);
  });

  test('A entrega encerra as operações e o acesso ao contato', () {
    final item = solicitacao(StatusSolicitacaoDevolucao.entregue);
    expect(item.podeConsultarContato('solicitante'), isFalse);
    expect(item.podeConfirmarEntrega('publicador'), isFalse);
    expect(item.podeResponder('publicador'), isFalse);
    expect(item.podeCancelar('publicador'), isFalse);
  });

  test('Não aceita dados incompletos ou um status desconhecido', () {
    expect(SolicitacaoDevolucao.deDados({}), isNull);
    expect(SolicitacaoDevolucao.deDados({
      'id': 'objeto_0_solicitante',
      'publicacaoId': 'objeto',
      'publicadorId': 'publicador',
      'solicitanteId': 'solicitante',
      'tituloPublicacao': 'Garrafa',
      'nomeSolicitante': 'Pessoa solicitante',
      'mensagem': 'É minha garrafa.',
      'cicloDevolucao': 0,
      'status': 'desconhecido',
    }), isNull);
  });
}
