import '../domain/prova_de_vida.dart';

/// Simula a prova de vida: cada gesto leva 1,5 s e o resultado é sempre
/// aprovado. A versão real usa a câmera e o ML Kit.
class ProvaDeVidaServiceExemplo implements ProvaDeVidaService {
  @override
  Future<ResultadoProvaDeVida> executar(
    List<DesafioFacial> desafios, {
    required void Function(int passo) aoMudarPasso,
    required bool Function() cancelado,
  }) async {
    for (var i = 0; i < desafios.length; i++) {
      if (cancelado()) return const ResultadoProvaDeVida(aprovado: false);
      aoMudarPasso(i);
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    }
    if (cancelado()) return const ResultadoProvaDeVida(aprovado: false);
    return const ResultadoProvaDeVida(aprovado: true, semelhanca: 0.87);
  }
}
