/// Veículo usado nas entregas. Define quais regras e documentos se aplicam.
enum TipoVeiculo { moto, carro, bicicleta }

extension TipoVeiculoInfo on TipoVeiculo {
  String get rotulo => switch (this) {
    TipoVeiculo.moto => 'Moto',
    TipoVeiculo.carro => 'Carro',
    TipoVeiculo.bicicleta => 'Bicicleta',
  };

  /// Valor enviado à API.
  String get codigo => name;

  bool get exigeCnh => this != TipoVeiculo.bicicleta;
  bool get exigePlaca => this != TipoVeiculo.bicicleta;
}
