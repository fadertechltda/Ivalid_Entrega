import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Situação da permissão/serviço de localização do aparelho.
enum StatusLocalizacao {
  /// Ainda não consultada.
  desconhecido,

  /// Permissão concedida e GPS ligado.
  disponivel,

  /// Permissão negada (pode ser pedida de novo).
  negada,

  /// Permissão negada para sempre (só pelas configurações do sistema).
  negadaParaSempre,

  /// GPS/serviço de localização desligado no aparelho.
  servicoDesligado,
}

/// Quão frequente é o rastreamento.
enum ModoRastreio {
  /// Online, esperando ofertas: posição menos frequente, para poupar bateria.
  disponivel,

  /// Com entrega em andamento: posição frequente para o cliente acompanhar.
  emEntrega,
}

/// Uma leitura da posição do entregador.
class PosicaoEntregador {
  const PosicaoEntregador({
    required this.latitude,
    required this.longitude,
    required this.quando,
    this.precisaoMetros,
    this.velocidadeMetrosPorSegundo,
    this.direcaoGraus,
  });

  final double latitude;
  final double longitude;
  final DateTime quando;
  final double? precisaoMetros;
  final double? velocidadeMetrosPorSegundo;
  final double? direcaoGraus;

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'precisaoMetros': precisaoMetros,
    'velocidadeMetrosPorSegundo': velocidadeMetrosPorSegundo,
    'direcaoGraus': direcaoGraus,
    'quando': quando.toUtc().toIso8601String(),
  };
}

/// Localização em tempo real do entregador.
///
/// No Android o rastreamento roda como serviço em primeiro plano (com
/// notificação fixa), para continuar com a tela apagada. No iOS usa o modo de
/// navegação em segundo plano. As permissões e chaves de cada plataforma estão
/// em `docs/permissoes-plataformas.md`.
class RastreamentoService {
  StreamSubscription<Position>? _assinatura;
  ModoRastreio? _modo;

  bool get ativo => _assinatura != null;
  ModoRastreio? get modo => _modo;

  /// Confere o GPS e a permissão, pedindo a permissão quando ainda não foi
  /// concedida.
  Future<StatusLocalizacao> garantirPermissao() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return StatusLocalizacao.servicoDesligado;
      }
      var permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.denied) {
        return StatusLocalizacao.negada;
      }
      if (permissao == LocationPermission.deniedForever) {
        return StatusLocalizacao.negadaParaSempre;
      }
      return StatusLocalizacao.disponivel;
    } catch (e) {
      debugPrint('Erro ao conferir a permissão de localização: $e');
      return StatusLocalizacao.negada;
    }
  }

  /// Começa (ou reinicia, se o modo mudou) o rastreamento.
  Future<void> iniciar({
    required ModoRastreio modo,
    required void Function(PosicaoEntregador posicao) aoReceber,
    void Function(Object erro)? aoErro,
  }) async {
    if (_assinatura != null && _modo == modo) return;
    await parar();
    _modo = modo;
    _assinatura =
        Geolocator.getPositionStream(locationSettings: _ajustes(modo)).listen(
          (p) => aoReceber(
            PosicaoEntregador(
              latitude: p.latitude,
              longitude: p.longitude,
              quando: p.timestamp,
              precisaoMetros: p.accuracy,
              velocidadeMetrosPorSegundo: p.speed,
              direcaoGraus: p.heading,
            ),
          ),
          onError: (Object erro) => aoErro?.call(erro),
        );
  }

  Future<void> parar() async {
    await _assinatura?.cancel();
    _assinatura = null;
    _modo = null;
  }

  /// Posição de agora (uma leitura só). `null` se não foi possível obter.
  Future<PosicaoEntregador?> posicaoAtual() async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return PosicaoEntregador(
        latitude: p.latitude,
        longitude: p.longitude,
        quando: p.timestamp,
        precisaoMetros: p.accuracy,
        velocidadeMetrosPorSegundo: p.speed,
        direcaoGraus: p.heading,
      );
    } catch (e) {
      debugPrint('Erro ao ler a posição atual: $e');
      return null;
    }
  }

  Future<bool> abrirConfiguracoesDoApp() => Geolocator.openAppSettings();

  Future<bool> abrirConfiguracoesDeLocalizacao() =>
      Geolocator.openLocationSettings();

  LocationSettings _ajustes(ModoRastreio modo) {
    final emEntrega = modo == ModoRastreio.emEntrega;
    final filtro = emEntrega ? 10 : 100;
    final texto = emEntrega
        ? 'Compartilhando sua localização durante a entrega.'
        : 'Você está online e pode receber entregas.';

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: filtro,
          intervalDuration: Duration(seconds: emEntrega ? 5 : 30),
          foregroundNotificationConfig: ForegroundNotificationConfig(
            notificationTitle: 'Ivalid Entrega',
            notificationText: texto,
            enableWakeLock: true,
            setOngoing: true,
          ),
        );
      case TargetPlatform.iOS:
        return AppleSettings(
          accuracy: LocationAccuracy.high,
          activityType: ActivityType.automotiveNavigation,
          distanceFilter: filtro,
          pauseLocationUpdatesAutomatically: false,
          showBackgroundLocationIndicator: true,
          allowBackgroundLocationUpdates: true,
        );
      default:
        return LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: filtro,
        );
    }
  }
}
