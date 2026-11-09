import '../../../core/location/rastreamento_service.dart';
import '../domain/cadastro_envio.dart';
import '../domain/entrega.dart';
import '../domain/perfil_entregador.dart';

/// Erro com mensagem pronta para o entregador (vem da API ou da rede).
class EntregadorException implements Exception {
  const EntregadorException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Contrato de acesso aos dados do entregador.
///
/// A implementação real é [EntregadorRepositoryApi] (WEB_API, token do
/// Supabase). `EntregadorRepositoryExemplo` serve só para demonstração.
abstract class EntregadorRepository {
  /// `POST api/app/entregadores/cadastro` (sem login). Devolve o protocolo.
  Future<String> enviarCadastro(CadastroEnvio dados);

  /// `GET api/app/entregadores/cadastro/{protocolo}/situacao` (sem login).
  Future<StatusCadastro> buscarSituacaoCadastro(String protocolo);

  /// `GET api/app/entregadores/me`
  Future<PerfilEntregador> buscarPerfil();

  /// `PUT api/app/entregadores/me/presenca`. Para ficar online é preciso o
  /// [modo] (MERCADO ou IVALID) e a [posicao] atual.
  Future<void> definirDisponibilidade(
    bool online, {
    String? modo,
    PosicaoEntregador? posicao,
  });

  /// `GET api/app/entregas/ofertas`
  Future<List<OfertaEntrega>> buscarOfertas();

  /// `POST api/app/entregas/{id}/aceitar`
  Future<void> aceitarOferta(String ofertaId);

  /// `GET api/app/entregas/atual`. `null` quando não há entrega em curso.
  Future<EntregaEmAndamento?> buscarEntregaAtual();

  /// `POST api/app/entregas/{id}/retirada`
  Future<void> confirmarRetirada(String entregaId);

  /// `POST api/app/entregas/{id}/chegada` — avisa o cliente que o entregador chegou.
  Future<void> registrarChegada(String entregaId);

  /// `POST api/app/entregas/{id}/entrega`
  Future<ResultadoCodigo> concluirEntrega(String entregaId, String codigo);

  /// Ainda não existe na API. `null` = ganhos indisponíveis.
  Future<ResumoGanhos?> buscarGanhos();

  /// `PUT api/app/entregadores/me/presenca` (online, com a posição atual).
  Future<void> enviarLocalizacao(String? entregaId, PosicaoEntregador posicao);
}
