/// Gestos pedidos na prova de vida. Na versão final a API sorteia a ordem e
/// o app confere cada gesto pela câmera (ML Kit).
enum DesafioFacial { olharCamera, piscar, virarEsquerda, virarDireita, sorrir }

extension DesafioFacialTexto on DesafioFacial {
  String get instrucao => switch (this) {
    DesafioFacial.olharCamera => 'Olhe para a câmera',
    DesafioFacial.piscar => 'Pisque os dois olhos',
    DesafioFacial.virarEsquerda => 'Vire a cabeça para a esquerda',
    DesafioFacial.virarDireita => 'Vire a cabeça para a direita',
    DesafioFacial.sorrir => 'Abra um sorriso',
  };
}

class ResultadoProvaDeVida {
  const ResultadoProvaDeVida({required this.aprovado, this.semelhanca});

  final bool aprovado;

  /// Semelhança com a foto da CNH (0 a 1). Só serve para ordenar a fila de
  /// revisão, nunca aprova nem reprova sozinha.
  final double? semelhanca;
}

/// Executa os desafios de prova de vida.
///
/// A implementação real abre a câmera, confere olhos e ângulo da cabeça no
/// aparelho e devolve o resultado. Por enquanto só existe a de exemplo.
abstract class ProvaDeVidaService {
  Future<ResultadoProvaDeVida> executar(
    List<DesafioFacial> desafios, {
    required void Function(int passo) aoMudarPasso,
    required bool Function() cancelado,
  });
}
