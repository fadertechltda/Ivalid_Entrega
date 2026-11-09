import 'package:flutter/foundation.dart';
import '../../../core/location/rastreamento_service.dart';
import '../domain/cadastro_envio.dart';
import '../domain/entrega.dart';
import '../domain/perfil_entregador.dart';
import 'entregador_repository.dart';

/// Dados de exemplo para rodar o app antes de a API de entregadores existir.
///
/// O código de entrega correto é [codigoCorreto]. Três erros bloqueiam por
/// 5 minutos, a mesma regra da retirada no app do cliente (na versão final
/// quem controla isso é a API).
class EntregadorRepositoryExemplo implements EntregadorRepository {
  static const String codigoCorreto = '48213';
  static const int _maxTentativas = 3;
  static const Duration _bloqueio = Duration(minutes: 5);

  int _erros = 0;
  DateTime? _bloqueadoAte;

  Future<void> _atraso([int ms = 600]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  @override
  Future<String> enviarCadastro(CadastroEnvio dados) async {
    await _atraso(900);
    // Não imprime os dados: CPF e CNH não vão para o log nem em demonstração.
    debugPrint('[exemplo] cadastro enviado');
    return 'exemplo-protocolo';
  }

  @override
  Future<StatusCadastro> buscarSituacaoCadastro(String protocolo) async {
    await _atraso(300);
    return StatusCadastro.emAnalise;
  }

  @override
  Future<PerfilEntregador> buscarPerfil() async {
    await _atraso(300);
    return const PerfilEntregador(
      nome: 'Rafael Souza Lima',
      email: 'rafael@exemplo.com',
      modosAtuacao: [ModoAtuacao.ivalid],
      parceiroAprovado: true,
    );
  }

  @override
  Future<void> definirDisponibilidade(
    bool online, {
    String? modo,
    PosicaoEntregador? posicao,
  }) => _atraso(300);

  @override
  Future<List<OfertaEntrega>> buscarOfertas() async {
    await _atraso(700);
    return [
      OfertaEntrega(
        id: 'of-1042',
        mercado: 'Mercado Bom Preço',
        enderecoMercado: 'Av. Central, 1200 · Setor Central',
        distanciaLojaKm: 1.2,
        expiraEm: DateTime.now().add(const Duration(seconds: 30)),
      ),
    ];
  }

  @override
  Future<void> aceitarOferta(String ofertaId) => _atraso(400);

  @override
  Future<EntregaEmAndamento?> buscarEntregaAtual() async {
    await _atraso(300);
    return EntregaEmAndamento(
      id: 'of-1042',
      mercado: 'Mercado Bom Preço',
      enderecoMercado: 'Av. Central, 1200 · Setor Central',
      enderecoEntrega: 'Rua 12, Qd 5, Lt 8 · Setor Bueno',
      itens: const [
        'Iogurte natural 170 g (2 un.)',
        'Pão de forma integral',
        'Queijo mussarela fatiado',
      ],
    );
  }

  @override
  Future<void> confirmarRetirada(String entregaId) => _atraso(400);

  @override
  Future<void> registrarChegada(String entregaId) => _atraso(300);

  @override
  Future<ResultadoCodigo> concluirEntrega(
    String entregaId,
    String codigo,
  ) async {
    await _atraso(500);
    final agora = DateTime.now();
    final ate = _bloqueadoAte;
    if (ate != null && agora.isBefore(ate)) {
      return ResultadoCodigo(TipoResultadoCodigo.bloqueado, bloqueadoAte: ate);
    }
    if (codigo == codigoCorreto) {
      _erros = 0;
      _bloqueadoAte = null;
      return const ResultadoCodigo(TipoResultadoCodigo.ok);
    }
    _erros++;
    if (_erros >= _maxTentativas) {
      _erros = 0;
      _bloqueadoAte = agora.add(_bloqueio);
      return ResultadoCodigo(
        TipoResultadoCodigo.bloqueado,
        bloqueadoAte: _bloqueadoAte,
      );
    }
    return ResultadoCodigo(
      TipoResultadoCodigo.incorreto,
      tentativasRestantes: _maxTentativas - _erros,
    );
  }

  @override
  Future<ResumoGanhos?> buscarGanhos() async {
    await _atraso(400);
    return const ResumoGanhos(
      porDia: [38, 62, 45, 71, 86.4, 0, 0],
      indiceHoje: 4,
      corridas: 19,
      entregasHoje: 5,
      avaliacao: 4.9,
    );
  }

  @override
  Future<void> enviarLocalizacao(
    String? entregaId,
    PosicaoEntregador posicao,
  ) async {
    debugPrint(
      '[exemplo] localização ${entregaId ?? 'online'}: '
      '${posicao.latitude.toStringAsFixed(5)}, '
      '${posicao.longitude.toStringAsFixed(5)}',
    );
  }
}
