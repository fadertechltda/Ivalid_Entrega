import '../../../core/api/api_client.dart';
import '../../../core/location/rastreamento_service.dart';
import '../domain/cadastro_envio.dart';
import '../domain/entrega.dart';
import '../domain/perfil_entregador.dart';
import 'entregador_repository.dart';

/// Acesso real à WEB_API. Só usa rotas `api/app/*`, protegidas pelo token do
/// Supabase do entregador: o app nunca envia o id dele (a API lê do token) e
/// nunca conhece a chave interna do painel.
class EntregadorRepositoryApi implements EntregadorRepository {
  EntregadorRepositoryApi({ApiClient? api, DateTime Function()? relogio})
    : _api = api ?? ApiClient(),
      _relogio = relogio ?? DateTime.now;

  static const Duration _bloqueioCodigo = Duration(minutes: 5);

  final ApiClient _api;
  final DateTime Function() _relogio;

  /// Modo em que o entregador está online, reaproveitado a cada envio de posição.
  String? _modo;

  /// Converte falhas da API na exceção que as telas já tratam.
  Future<T> _chamar<T>(Future<T> Function() acao) async {
    try {
      return await acao();
    } on ApiException catch (e) {
      throw EntregadorException(e.message);
    }
  }

  static Map<String, dynamic> _mapa(dynamic corpo) =>
      corpo is Map<String, dynamic> ? corpo : const <String, dynamic>{};

  // ─── Cadastro (sem login) ───

  @override
  Future<String> enviarCadastro(CadastroEnvio dados) => _chamar(() async {
    final corpo = _mapa(
      await _api.post('api/app/entregadores/cadastro', body: dados.toJson()),
    );
    final protocolo = corpo['protocolo'];
    if (protocolo is! String || protocolo.isEmpty) {
      throw const EntregadorException(
        'Não foi possível confirmar o envio. Tente novamente.',
      );
    }
    return protocolo;
  });

  @override
  Future<StatusCadastro> buscarSituacaoCadastro(String protocolo) =>
      _chamar(() async {
        final corpo = _mapa(
          await _api.get(
            'api/app/entregadores/cadastro/${Uri.encodeComponent(protocolo)}/situacao',
          ),
        );
        return StatusCadastroApi.doApi(corpo['parceiroStatus'] as String?);
      });

  // ─── Perfil e presença ───

  @override
  Future<PerfilEntregador> buscarPerfil() => _chamar(() async {
    final corpo = await _api.get('api/app/entregadores/me');
    return PerfilEntregador.fromJson(_mapa(corpo));
  });

  @override
  Future<void> definirDisponibilidade(
    bool online, {
    String? modo,
    PosicaoEntregador? posicao,
  }) => _chamar(() async {
    if (online && (modo == null || posicao == null)) {
      throw const EntregadorException(
        'Escolha como atuar e ative a localização para ficar online.',
      );
    }
    await _api.put(
      'api/app/entregadores/me/presenca',
      body: online ? _presenca(modo!, posicao!) : {'online': false},
    );
    _modo = online ? modo : null;
  });

  @override
  Future<void> enviarLocalizacao(String? entregaId, PosicaoEntregador posicao) {
    final modo = _modo;
    if (modo == null) return Future<void>.value();
    return _chamar(
      () => _api.put(
        'api/app/entregadores/me/presenca',
        body: _presenca(modo, posicao),
      ),
    );
  }

  static Map<String, dynamic> _presenca(String modo, PosicaoEntregador p) => {
    'online': true,
    'modo': modo,
    'latitude': p.latitude,
    'longitude': p.longitude,
    'precisaoMetros': p.precisaoMetros,
  };

  // ─── Ofertas e entrega ───

  @override
  Future<List<OfertaEntrega>> buscarOfertas() => _chamar(() async {
    final corpo = await _api.get('api/app/entregas/ofertas');
    if (corpo is! List) return const <OfertaEntrega>[];
    return [
      for (final item in corpo.whereType<Map<String, dynamic>>())
        if (item['entregaId'] is String)
          OfertaEntrega(
            id: item['entregaId'] as String,
            mercado: (item['supermercadoNome'] as String?) ?? 'Mercado',
            enderecoMercado: (item['enderecoLoja'] as String?) ?? '',
            distanciaLojaKm: (item['distanciaKm'] as num?)?.toDouble(),
            expiraEm: _data(item['expiraEm']),
          ),
    ];
  });

  @override
  Future<void> aceitarOferta(String ofertaId) => _chamar(
    () => _api.post('api/app/entregas/${Uri.encodeComponent(ofertaId)}/aceitar'),
  );

  @override
  Future<EntregaEmAndamento?> buscarEntregaAtual() => _chamar(() async {
    final corpo = await _api.get('api/app/entregas/atual');
    final mapa = _mapa(corpo);
    final id = mapa['entregaId'];
    if (id is! String) return null;

    final itens = mapa['itens'];
    return EntregaEmAndamento(
      id: id,
      mercado: (mapa['supermercadoNome'] as String?) ?? 'Mercado',
      enderecoMercado: (mapa['enderecoLoja'] as String?) ?? '',
      enderecoEntrega: (mapa['enderecoEntrega'] as String?) ?? '',
      itens: [
        if (itens is List)
          for (final item in itens.whereType<Map<String, dynamic>>())
            _descricaoItem(item),
      ],
      fase: switch (mapa['status']) {
        'RETIRADA' when mapa['chegou'] == true => FaseEntrega.noDestino,
        'RETIRADA' => FaseEntrega.aCaminho,
        _ => FaseEntrega.retirada,
      },
    );
  });

  static String _descricaoItem(Map<String, dynamic> item) {
    final nome = (item['nome'] as String?) ?? 'Produto';
    final quantidade = (item['quantidade'] as num?)?.toInt() ?? 1;
    return quantidade > 1 ? '$nome ($quantidade un.)' : nome;
  }

  @override
  Future<void> confirmarRetirada(String entregaId) => _chamar(
    () => _api.post('api/app/entregas/${Uri.encodeComponent(entregaId)}/retirada'),
  );

  @override
  Future<void> registrarChegada(String entregaId) => _chamar(
    () => _api.post('api/app/entregas/${Uri.encodeComponent(entregaId)}/chegada'),
  );

  @override
  Future<ResultadoCodigo> concluirEntrega(String entregaId, String codigo) async {
    try {
      await _api.post(
        'api/app/entregas/${Uri.encodeComponent(entregaId)}/entrega',
        body: {'codigo': codigo},
      );
      return const ResultadoCodigo(TipoResultadoCodigo.ok);
    } on ApiException catch (e) {
      // 429: 3 erros seguidos, a API bloqueia por 5 minutos.
      if (e.statusCode == 429) {
        return ResultadoCodigo(
          TipoResultadoCodigo.bloqueado,
          bloqueadoAte: _relogio().add(_bloqueioCodigo),
        );
      }
      // 400 "Código incorreto. Restam N tentativa(s)." — só aqui lemos a mensagem.
      final restantes = RegExp(r'Restam (\d+)').firstMatch(e.message);
      if (e.statusCode == 400 && restantes != null) {
        return ResultadoCodigo(
          TipoResultadoCodigo.incorreto,
          tentativasRestantes: int.parse(restantes.group(1)!),
        );
      }
      throw EntregadorException(e.message);
    }
  }

  @override
  Future<ResumoGanhos?> buscarGanhos() async => null;

  static DateTime? _data(dynamic valor) =>
      valor is String ? DateTime.tryParse(valor)?.toLocal() : null;
}
