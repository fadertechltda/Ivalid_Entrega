import '../../entregador/domain/tipo_veiculo.dart';

/// Exigências para entregar com um tipo de veículo.
class RegrasVeiculo {
  const RegrasVeiculo({
    required this.idadeMinima,
    this.categoriasCnh = const [],
    this.anosHabilitacao = 0,
    this.cilindradaMinima,
    this.idadeMaximaVeiculo,
  });

  final int idadeMinima;

  /// Categorias da CNH aceitas. Vazio quando o veículo não exige CNH.
  final List<String> categoriasCnh;

  /// Tempo mínimo de habilitação, em anos.
  final int anosHabilitacao;
  final int? cilindradaMinima;
  final int? idadeMaximaVeiculo;
}

/// Regras de entrega por tipo de veículo.
///
/// Moto segue a base federal do motofrete (Lei 12.009/2009: 21 anos, categoria
/// A há 2 anos). Cilindrada mínima e idade máxima da moto são exigências
/// municipais (os números abaixo são os de São Paulo, usados como exemplo).
/// Na versão final estes valores vêm da API (tabela `regras_entrega`, por
/// cidade) e não ficam no código. Confirmar com o Detran-GO e a prefeitura.
class RegrasEntrega {
  RegrasEntrega._();

  static const RegrasVeiculo _moto = RegrasVeiculo(
    idadeMinima: 21,
    categoriasCnh: ['A', 'AB'],
    anosHabilitacao: 2,
    cilindradaMinima: 120,
    idadeMaximaVeiculo: 8,
  );

  static const RegrasVeiculo _carro = RegrasVeiculo(
    idadeMinima: 18,
    categoriasCnh: ['B', 'AB'],
  );

  static const RegrasVeiculo _bicicleta = RegrasVeiculo(idadeMinima: 18);

  static RegrasVeiculo para(TipoVeiculo tipo) => switch (tipo) {
    TipoVeiculo.moto => _moto,
    TipoVeiculo.carro => _carro,
    TipoVeiculo.bicicleta => _bicicleta,
  };
}
