import 'package:flutter/material.dart';
import '../../../entregador/domain/tipo_veiculo.dart';

extension TipoVeiculoIcone on TipoVeiculo {
  IconData get icone => switch (this) {
    TipoVeiculo.moto => Icons.two_wheeler_rounded,
    TipoVeiculo.carro => Icons.directions_car_rounded,
    TipoVeiculo.bicicleta => Icons.pedal_bike_rounded,
  };
}
