/// Resultado de uma regra de negócio mostrada ao entregador.
enum EstadoItem {
  /// Regra cumprida.
  ok,

  /// Regra descumprida que impede de continuar.
  bloqueia,

  /// Regra descumprida que segue para a revisão humana (com comprovante).
  revisao,

  /// Campo ainda vazio: ainda não dá para avaliar.
  aguardando,
}

class ItemVerificacao {
  const ItemVerificacao(this.texto, this.estado);

  final String texto;
  final EstadoItem estado;

  bool get ok => estado == EstadoItem.ok;
}

extension ListaDeVerificacao on List<ItemVerificacao> {
  /// Verdadeiro enquanto algo bloqueia ou falta preencher.
  bool get impedeAvancar => any(
    (i) => i.estado == EstadoItem.bloqueia || i.estado == EstadoItem.aguardando,
  );

  /// Itens que o revisor vai conferir com comprovante.
  int get pendenciasParaRevisao =>
      where((i) => i.estado == EstadoItem.revisao).length;
}
