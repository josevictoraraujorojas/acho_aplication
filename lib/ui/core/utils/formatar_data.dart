/// Formata a data para os cartões, seguindo o padrão visual do Figma.
String formatarDataPublicacao(DateTime data, {DateTime? referencia}) {
  final agora = (referencia ?? DateTime.now()).toLocal();
  final instante = data.toLocal();
  final diaAtual = DateTime(agora.year, agora.month, agora.day);
  final diaPublicacao = DateTime(instante.year, instante.month, instante.day);
  final dias = diaAtual.difference(diaPublicacao).inDays;
  final hora = '${instante.hour.toString().padLeft(2, '0')}h'
      '${instante.minute.toString().padLeft(2, '0')}';
  if (dias == 0) return 'Hoje · $hora';
  if (dias == 1) return 'Ontem · $hora';
  const meses = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];
  return '${instante.day} ${meses[instante.month - 1]} · $hora';
}
