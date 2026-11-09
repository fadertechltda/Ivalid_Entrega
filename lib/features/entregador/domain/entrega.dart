/// Oferta de corrida exibida por até 30 segundos.
///
/// Antes de aceitar, o entregador só vê o mercado e a distância até ele: nome
/// e endereço do cliente e o conteúdo do pedido só aparecem depois do aceite.
class OfertaEntrega {
  const OfertaEntrega({
    required this.id,
    required this.mercado,
    required this.enderecoMercado,
    this.distanciaLojaKm,
    this.expiraEm,
  });

  final String id;
  final String mercado;
  final String enderecoMercado;

  /// Distância em linha reta até o mercado. `null` quando não foi possível calcular.
  final double? distanciaLojaKm;

  /// Quando a oferta deixa de valer (a API é quem decide).
  final DateTime? expiraEm;
}

enum FaseEntrega { retirada, aCaminho, noDestino, concluida }

/// Entrega aceita pelo entregador, do balcão do mercado até o cliente.
///
/// O código de confirmação nunca chega aqui: só o cliente o conhece.
class EntregaEmAndamento {
  EntregaEmAndamento({
    required this.id,
    required this.mercado,
    required this.enderecoMercado,
    required this.enderecoEntrega,
    required this.itens,
    this.fase = FaseEntrega.retirada,
  }) : itensConferidos = List<bool>.filled(itens.length, false);

  final String id;
  final String mercado;
  final String enderecoMercado;

  /// Endereço do cliente, liberado só depois do aceite.
  final String enderecoEntrega;

  /// Produtos para conferir na retirada (nome e quantidade).
  final List<String> itens;
  final List<bool> itensConferidos;
  FaseEntrega fase;
  int tentativasRestantes = 3;

  /// Enquanto estiver no futuro, o código não pode ser digitado.
  DateTime? bloqueadoAte;

  bool get todosItensConferidos => itensConferidos.every((c) => c);

  bool bloqueada(DateTime agora) =>
      bloqueadoAte != null && agora.isBefore(bloqueadoAte!);
}

enum TipoResultadoCodigo { ok, incorreto, bloqueado }

/// Resposta da API ao conferir o código de 5 dígitos do cliente.
class ResultadoCodigo {
  const ResultadoCodigo(
    this.tipo, {
    this.tentativasRestantes = 0,
    this.bloqueadoAte,
  });

  final TipoResultadoCodigo tipo;
  final int tentativasRestantes;
  final DateTime? bloqueadoAte;
}

/// Ganhos da semana (segunda a domingo) e indicadores do dia.
class ResumoGanhos {
  const ResumoGanhos({
    required this.porDia,
    required this.indiceHoje,
    required this.corridas,
    required this.entregasHoje,
    required this.avaliacao,
  });

  final List<double> porDia;
  final int indiceHoje;
  final int corridas;
  final int entregasHoje;
  final double avaliacao;

  double get total => porDia.fold<double>(0, (soma, v) => soma + v);
  double get ganhoHoje => porDia[indiceHoje];
  double get mediaPorCorrida => corridas == 0 ? 0 : total / corridas;
}
