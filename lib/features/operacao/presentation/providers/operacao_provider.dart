import 'dart:async';

import 'package:flutter/foundation.dart';
import '../../../../core/location/rastreamento_service.dart';
import '../../../entregador/data/entregador_repository.dart';
import '../../../entregador/domain/entrega.dart';
import '../../../entregador/domain/perfil_entregador.dart';
import '../../../entregador/domain/prova_de_vida.dart';

/// Os quatro estados de toda lista assíncrona.
enum EstadoTela { carregando, sucesso, erro, vazio }

/// Operação do entregador aprovado: ficar online, ofertas, entrega em
/// andamento e localização em tempo real.
class OperacaoProvider extends ChangeNotifier {
  OperacaoProvider({
    required EntregadorRepository repositorio,
    required ProvaDeVidaService provaDeVida,
    RastreamentoService? rastreamento,
    DateTime Function()? relogio,
  }) : _repositorio = repositorio,
       _provaDeVida = provaDeVida,
       _rastreamento = rastreamento ?? RastreamentoService(),
       _relogio = relogio ?? DateTime.now;

  static const int segundosPorOferta = 30;
  static const Duration _intervaloEmEntrega = Duration(seconds: 5);
  static const Duration _intervaloDisponivel = Duration(seconds: 30);

  /// A API só oferece corrida a quem enviou a posição nos últimos 2 minutos:
  /// o batimento reenvia a posição mesmo com o entregador parado.
  static const Duration _intervaloBatimento = Duration(seconds: 20);
  static const Duration _intervaloConsultaOfertas = Duration(seconds: 5);

  final EntregadorRepository _repositorio;
  final ProvaDeVidaService _provaDeVida;
  final RastreamentoService _rastreamento;
  final DateTime Function() _relogio;
  bool _descartado = false;

  DateTime get agora => _relogio();

  // ─── Perfil e indicadores ───
  PerfilEntregador? perfil;
  ResumoGanhos? ganhos;

  /// Falso quando a API ainda não informa ganhos (a tela explica em vez de zerar).
  bool ganhosDisponiveis = true;
  bool carregandoDados = false;

  // ─── Disponibilidade ───
  bool online = false;
  bool conferenciaFeita = false;
  bool pedindoConferencia = false;
  bool conferindo = false;

  /// MERCADO ou IVALID. Escolhido entre os modos que a API liberou agora.
  String? modoEscolhido;

  /// Mensagem curta para a tela mostrar uma vez (SnackBar).
  String? mensagem;

  // ─── Localização em tempo real ───
  StatusLocalizacao statusLocalizacao = StatusLocalizacao.desconhecido;
  PosicaoEntregador? ultimaPosicao;
  DateTime? _ultimoEnvio;
  Timer? _batimento;

  // ─── Ofertas ───
  EstadoTela estadoOfertas = EstadoTela.vazio;
  List<OfertaEntrega> ofertas = [];
  OfertaEntrega? ofertaAtual;
  int segundosOferta = segundosPorOferta;
  Timer? _contagem;
  Timer? _consultaOfertas;

  // ─── Entrega em andamento ───
  EntregaEmAndamento? entrega;

  bool get localizacaoAtiva => _rastreamento.ativo;

  List<String> get modosDisponiveis => perfil?.modosAtuacao ?? const [];

  // ─── Perfil, ganhos e entrega em curso ───
  Future<void> carregarPerfil() async {
    carregandoDados = true;
    notifyListeners();
    try {
      final carregado = await _repositorio.buscarPerfil();
      perfil = carregado;
      if (!carregado.modosAtuacao.contains(modoEscolhido)) {
        modoEscolhido = carregado.modosAtuacao.isEmpty
            ? null
            : carregado.modosAtuacao.first;
      }
      ganhos = await _repositorio.buscarGanhos();
      ganhosDisponiveis = ganhos != null;
      if (entrega == null) await _retomarEntregaEmCurso();
    } on EntregadorException catch (e) {
      mensagem = e.message;
    } catch (_) {
      mensagem = 'Não foi possível carregar seus dados.';
    }
    carregandoDados = false;
    if (!_descartado) notifyListeners();
  }

  /// Quem fechou o app no meio da corrida volta a ela, com a localização ligada.
  Future<void> _retomarEntregaEmCurso() async {
    final atual = await _repositorio.buscarEntregaAtual();
    if (atual == null || _descartado) return;
    entrega = atual;
    online = true;
    final posicao = await _rastreamento.posicaoAtual();
    try {
      await _repositorio.definirDisponibilidade(
        true,
        modo: modoEscolhido,
        posicao: posicao,
      );
    } catch (e) {
      debugPrint('Não foi possível reativar a presença: $e');
    }
    await _iniciarRastreio(ModoRastreio.emEntrega);
    _iniciarBatimento();
  }

  void escolherModo(String modo) {
    if (online || !modosDisponiveis.contains(modo)) return;
    modoEscolhido = modo;
    notifyListeners();
  }

  // ─── Ficar online ───
  Future<void> alternarOnline() async {
    if (entrega != null) return;
    if (online) {
      await _ficarOffline();
      return;
    }

    if (modoEscolhido == null) {
      mensagem = perfil == null
          ? 'Carregando seus dados. Tente de novo em instantes.'
          : 'Nenhum modo de atuação liberado para você agora.';
      notifyListeners();
      if (perfil == null) unawaited(carregarPerfil());
      return;
    }

    statusLocalizacao = await _rastreamento.garantirPermissao();
    if (_descartado) return;
    if (statusLocalizacao != StatusLocalizacao.disponivel) {
      notifyListeners();
      return;
    }

    if (!conferenciaFeita) {
      pedindoConferencia = true;
      notifyListeners();
      return;
    }
    await _ficarOnline();
  }

  /// Selfie rápida com prova de vida antes de ficar online (uma vez por dia).
  Future<void> confirmarConferencia() async {
    if (conferindo) return;
    conferindo = true;
    notifyListeners();
    try {
      final resultado = await _provaDeVida.executar(
        const [DesafioFacial.piscar],
        aoMudarPasso: (_) {},
        cancelado: () => _descartado,
      );
      if (_descartado) return;
      conferindo = false;
      if (resultado.aprovado) {
        conferenciaFeita = true;
        pedindoConferencia = false;
        notifyListeners();
        await _ficarOnline();
        return;
      }
      mensagem = 'Não foi possível confirmar seu rosto. Tente de novo.';
    } catch (_) {
      conferindo = false;
      mensagem = 'Não foi possível confirmar seu rosto. Tente de novo.';
    }
    if (!_descartado) notifyListeners();
  }

  void cancelarConferencia() {
    pedindoConferencia = false;
    notifyListeners();
  }

  Future<void> _ficarOnline() async {
    try {
      final posicao = await _rastreamento.posicaoAtual();
      if (_descartado) return;
      if (posicao == null) {
        mensagem = 'Não foi possível obter sua localização. Tente de novo.';
        notifyListeners();
        return;
      }
      await _repositorio.definirDisponibilidade(
        true,
        modo: modoEscolhido,
        posicao: posicao,
      );
      if (_descartado) return;
      ultimaPosicao = posicao;
      _ultimoEnvio = agora;
      online = true;
      notifyListeners();
      await _iniciarRastreio(ModoRastreio.disponivel);
      _iniciarBatimento();
      _iniciarConsultaDeOfertas();
      await carregarOfertas();
    } on EntregadorException catch (e) {
      mensagem = e.message;
      notifyListeners();
    } catch (_) {
      mensagem = 'Não foi possível ficar online. Tente novamente.';
      notifyListeners();
    }
  }

  Future<void> _ficarOffline() async {
    try {
      await _repositorio.definirDisponibilidade(false);
    } on EntregadorException catch (e) {
      // A API recusa ficar offline com entrega em andamento: nada muda.
      mensagem = e.message;
      notifyListeners();
      return;
    } catch (e) {
      debugPrint('Erro ao ficar offline: $e');
    }
    await _pararTudo();
    online = false;
    ofertas = [];
    ofertaAtual = null;
    estadoOfertas = EstadoTela.vazio;
    if (!_descartado) notifyListeners();
  }

  Future<void> _pararTudo() async {
    await _rastreamento.parar();
    _contagem?.cancel();
    _consultaOfertas?.cancel();
    _batimento?.cancel();
  }

  // ─── Localização ───
  Future<void> _iniciarRastreio(ModoRastreio modo) => _rastreamento.iniciar(
    modo: modo,
    aoReceber: _aoReceberPosicao,
    aoErro: (e) => debugPrint('Erro de localização: $e'),
  );

  void _aoReceberPosicao(PosicaoEntregador posicao) {
    ultimaPosicao = posicao;
    final intervalo = entrega != null
        ? _intervaloEmEntrega
        : _intervaloDisponivel;
    final ultimo = _ultimoEnvio;
    final agoraLocal = agora;
    if (ultimo == null || agoraLocal.difference(ultimo) >= intervalo) {
      _ultimoEnvio = agoraLocal;
      unawaited(_enviarPosicao(posicao));
    }
    if (!_descartado) notifyListeners();
  }

  /// Reenvia a posição de tempos em tempos, mesmo parado, para a presença não vencer.
  void _iniciarBatimento() {
    _batimento?.cancel();
    _batimento = Timer.periodic(_intervaloBatimento, (_) async {
      if (!online || _descartado) return;
      final posicao = await _rastreamento.posicaoAtual() ?? ultimaPosicao;
      if (posicao == null) return;
      ultimaPosicao = posicao;
      _ultimoEnvio = agora;
      await _enviarPosicao(posicao);
    });
  }

  Future<void> _enviarPosicao(PosicaoEntregador posicao) async {
    try {
      await _repositorio.enviarLocalizacao(entrega?.id, posicao);
    } catch (e) {
      // Falha de rede não derruba a entrega: a próxima leitura tenta de novo.
      debugPrint('Falha ao enviar localização: $e');
    }
  }

  Future<void> abrirConfiguracoesDoApp() =>
      _rastreamento.abrirConfiguracoesDoApp();

  Future<void> abrirConfiguracoesDeLocalizacao() =>
      _rastreamento.abrirConfiguracoesDeLocalizacao();

  // ─── Ofertas ───
  Future<void> carregarOfertas() async {
    estadoOfertas = EstadoTela.carregando;
    notifyListeners();
    try {
      ofertas = await _repositorio.buscarOfertas();
      estadoOfertas = ofertas.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
    } catch (_) {
      estadoOfertas = EstadoTela.erro;
    }
    if (!_descartado) notifyListeners();
  }

  /// A oferta dura 30 segundos: enquanto online, sem entrega e sem oferta
  /// aberta, consulta a API a cada poucos segundos, sem piscar a tela.
  void _iniciarConsultaDeOfertas() {
    _consultaOfertas?.cancel();
    _consultaOfertas = Timer.periodic(_intervaloConsultaOfertas, (_) async {
      if (!online || entrega != null || ofertaAtual != null || _descartado) {
        return;
      }
      try {
        final novas = await _repositorio.buscarOfertas();
        if (_descartado || ofertaAtual != null || entrega != null) return;
        ofertas = novas;
        estadoOfertas = novas.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
        notifyListeners();
      } catch (_) {
        // Mantém a lista atual; a próxima consulta tenta de novo.
      }
    });
  }

  void abrirOferta(OfertaEntrega oferta) {
    ofertaAtual = oferta;
    final ate = oferta.expiraEm;
    segundosOferta = ate == null
        ? segundosPorOferta
        : ate.difference(agora).inSeconds.clamp(1, segundosPorOferta).toInt();
    _contagem?.cancel();
    _contagem = Timer.periodic(const Duration(seconds: 1), (t) {
      segundosOferta--;
      if (segundosOferta <= 0) {
        t.cancel();
        _removerOfertaAtual();
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void recusarOferta() {
    _contagem?.cancel();
    _removerOfertaAtual();
    notifyListeners();
  }

  void _removerOfertaAtual() {
    final id = ofertaAtual?.id;
    ofertas = ofertas.where((o) => o.id != id).toList();
    ofertaAtual = null;
    estadoOfertas = ofertas.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
  }

  /// Aceita a oferta aberta. Devolve `false` se outro entregador pegou antes.
  /// O endereço do cliente e os itens só chegam depois do aceite.
  Future<bool> aceitarOferta() async {
    final oferta = ofertaAtual;
    if (oferta == null) return false;
    _contagem?.cancel();
    try {
      await _repositorio.aceitarOferta(oferta.id);
      final atual = await _repositorio.buscarEntregaAtual();
      if (atual == null) {
        throw const EntregadorException(
          'Não foi possível carregar a entrega. Abra o app de novo.',
        );
      }
      entrega = atual;
      _removerOfertaAtual();
      notifyListeners();
      await _iniciarRastreio(ModoRastreio.emEntrega);
      return true;
    } on EntregadorException catch (e) {
      mensagem = e.message;
    } catch (_) {
      mensagem = 'Não foi possível aceitar a entrega.';
    }
    _removerOfertaAtual();
    notifyListeners();
    return false;
  }

  // ─── Retirada e entrega ───
  void conferirItem(int indice, bool conferido) {
    final atual = entrega;
    if (atual == null) return;
    atual.itensConferidos[indice] = conferido;
    notifyListeners();
  }

  Future<bool> confirmarRetirada() async {
    final atual = entrega;
    if (atual == null || !atual.todosItensConferidos) return false;
    try {
      await _repositorio.confirmarRetirada(atual.id);
      atual.fase = FaseEntrega.aCaminho;
      notifyListeners();
      return true;
    } on EntregadorException catch (e) {
      mensagem = e.message;
    } catch (_) {
      mensagem = 'Não foi possível confirmar a retirada.';
    }
    notifyListeners();
    return false;
  }

  /// Avisa a API (e o cliente) que o entregador chegou ao endereço; só então libera o código.
  Future<void> chegouAoDestino() async {
    final atual = entrega;
    if (atual == null) return;
    try {
      await _repositorio.registrarChegada(atual.id);
      atual.fase = FaseEntrega.noDestino;
    } on EntregadorException catch (e) {
      mensagem = e.message;
    } catch (_) {
      mensagem = 'Não foi possível avisar a chegada. Tente novamente.';
    }
    notifyListeners();
  }

  /// Confere o código de 5 dígitos do cliente. Os erros e o bloqueio de
  /// 5 minutos são controlados pela API.
  Future<ResultadoCodigo?> confirmarEntrega(String codigo) async {
    final atual = entrega;
    if (atual == null) return null;
    try {
      final resultado = await _repositorio.concluirEntrega(atual.id, codigo);
      switch (resultado.tipo) {
        case TipoResultadoCodigo.ok:
          atual.fase = FaseEntrega.concluida;
        case TipoResultadoCodigo.incorreto:
          atual.tentativasRestantes = resultado.tentativasRestantes;
        case TipoResultadoCodigo.bloqueado:
          atual.tentativasRestantes = 0;
          atual.bloqueadoAte = resultado.bloqueadoAte;
      }
      notifyListeners();
      return resultado;
    } on EntregadorException catch (e) {
      mensagem = e.message;
    } catch (_) {
      mensagem = 'Não foi possível conferir o código.';
    }
    notifyListeners();
    return null;
  }

  /// Encerra a corrida e volta a esperar ofertas.
  Future<void> finalizarEntrega() async {
    entrega = null;
    _ultimoEnvio = null;
    notifyListeners();
    if (online) {
      await _iniciarRastreio(ModoRastreio.disponivel);
      _iniciarConsultaDeOfertas();
      await carregarOfertas();
      unawaited(carregarPerfil());
    }
  }

  /// Ao sair da conta: desliga localização e zera o estado do entregador.
  Future<void> encerrarSessao() async {
    if (online && entrega == null) {
      try {
        await _repositorio.definirDisponibilidade(false);
      } catch (_) {}
    }
    await _pararTudo();
    online = false;
    perfil = null;
    ganhos = null;
    entrega = null;
    ofertas = [];
    ofertaAtual = null;
    modoEscolhido = null;
    conferenciaFeita = false;
    if (!_descartado) notifyListeners();
  }

  void limparMensagem() {
    if (mensagem == null) return;
    mensagem = null;
  }

  @override
  void dispose() {
    _descartado = true;
    _contagem?.cancel();
    _consultaOfertas?.cancel();
    _batimento?.cancel();
    unawaited(_rastreamento.parar());
    super.dispose();
  }
}
